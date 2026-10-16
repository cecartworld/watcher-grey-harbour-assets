"""SQLite tool-result cache. Multi-process safe (WAL + timeout, one connection per call)."""
import hashlib, json, os, sqlite3, time
from typing import Any, Callable, Dict, Iterable, Optional

PREFIX = "ref://cache/"


class ToolCache:
    def __init__(self, db_path: str = "mcp_tool_cache.db", ttl: Optional[float] = None):
        self.db_path, self.ttl = db_path, ttl
        with self._conn() as c:
            c.execute("PRAGMA journal_mode=WAL")
            c.execute("CREATE TABLE IF NOT EXISTS tool_cache (cache_key TEXT PRIMARY KEY,"
                      " full_result TEXT, created REAL)")

    def _conn(self):
        return _Conn(self.db_path)

    @staticmethod
    def _dep_sig(paths: Iterable[str]) -> list:
        sig = []
        for p in sorted(paths or []):
            try:
                st = os.stat(p)
                sig.append([p, st.st_mtime_ns, st.st_size])
            except FileNotFoundError:
                sig.append([p, None, None])
        return sig

    def key(self, tool: str, args: Dict[str, Any], deps: Iterable[str] = ()) -> str:
        payload = json.dumps([tool, args, self._dep_sig(deps)], sort_keys=True, default=str)
        return hashlib.sha256(payload.encode()).hexdigest()

    def _fresh(self, created: float, ttl: Optional[float]) -> bool:
        ttl = self.ttl if ttl is None else ttl
        return ttl is None or time.time() - created < ttl

    def get(self, handle: str, ttl: Optional[float] = None) -> Any:
        """Resolve a ref://cache/<key> handle (or raw key) to data. KeyError if missing/expired."""
        k = handle[len(PREFIX):] if handle.startswith(PREFIX) else handle
        with self._conn() as c:
            row = c.execute("SELECT full_result, created FROM tool_cache WHERE cache_key=?", (k,)).fetchone()
        if not row or not self._fresh(row[1], ttl):
            raise KeyError(handle)
        return json.loads(row[0])

    def call(self, tool: str, args: Dict[str, Any], fn: Callable[[Dict[str, Any]], Any],
             deps: Iterable[str] = (), ttl: Optional[float] = None, pointer: bool = False) -> Any:
        """Run fn(args) or reuse cache. pointer=True returns a small dict with a handle; data via get()."""
        k = self.key(tool, args, deps)
        handle = PREFIX + k
        try:
            data, hit = self.get(handle, ttl), True
        except KeyError:
            data, hit = fn(args), False
            with self._conn() as c:
                c.execute("INSERT OR REPLACE INTO tool_cache VALUES (?,?,?)",
                          (k, json.dumps(data, default=str), time.time()))
        if pointer:
            return {"status": "success", "cached": hit, "handle": handle}
        return data

    def purge_expired(self, ttl: Optional[float] = None) -> int:
        ttl = self.ttl if ttl is None else ttl
        if ttl is None:
            return 0
        with self._conn() as c:
            return c.execute("DELETE FROM tool_cache WHERE created < ?", (time.time() - ttl,)).rowcount

    def clear(self) -> int:
        with self._conn() as c:
            return c.execute("DELETE FROM tool_cache").rowcount


class _Conn:
    def __init__(self, path):
        self.path = path

    def __enter__(self):
        self.c = sqlite3.connect(self.path, timeout=30)
        self.c.execute("PRAGMA busy_timeout=30000")
        return self.c

    def __exit__(self, et, *_):
        if et is None:
            self.c.commit()
        self.c.close()
