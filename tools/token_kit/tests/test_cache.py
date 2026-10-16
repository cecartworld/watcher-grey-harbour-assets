import os, time
from multiprocessing import Pool
from cache import ToolCache

def test_hit_returns_data_and_handle(tmp_path):
    c = ToolCache(str(tmp_path / "c.db")); calls = []
    fn = lambda a: calls.append(1) or {"v": a["x"] * 2}
    assert c.call("t", {"x": 2}, fn) == {"v": 4}
    assert c.call("t", {"x": 2}, fn) == {"v": 4} and len(calls) == 1
    p = c.call("t", {"x": 2}, fn, pointer=True)
    assert p["cached"] and c.get(p["handle"]) == {"v": 4}

def test_dep_change_invalidates(tmp_path):
    c = ToolCache(str(tmp_path / "c.db")); f = tmp_path / "s.blend"; f.write_text("a")
    n = []
    fn = lambda a: n.append(1) or len(n)
    c.call("r", {}, fn, deps=[str(f)]); c.call("r", {}, fn, deps=[str(f)])
    assert len(n) == 1
    f.write_text("bb"); os.utime(f, ns=(time.time_ns() + 10**9,) * 2)
    assert c.call("r", {}, fn, deps=[str(f)]) == 2

def test_ttl_and_clear(tmp_path):
    c = ToolCache(str(tmp_path / "c.db"), ttl=0.05); n = []
    fn = lambda a: n.append(1) or 1
    c.call("t", {}, fn); time.sleep(0.1); c.call("t", {}, fn)
    assert len(n) == 2
    assert c.clear() == 1

def _worker(args):
    db, i = args
    return ToolCache(db).call("t", {"i": i % 5}, lambda a: a["i"])

def test_multiprocess(tmp_path):
    db = str(tmp_path / "c.db"); ToolCache(db)
    with Pool(4) as p:
        assert p.map(_worker, [(db, i) for i in range(40)]) == [i % 5 for i in range(40)]
