"""Trim old tool results in chat history into short stubs that keep ids, names and errors."""
import json, re

_ERR = re.compile(r"\b(error|errors|failed|failure|exception|traceback|fatal|not found|denied|timed? ?out)\b", re.I)


def summarize(content, max_chars: int = 120) -> str:
    text = content if isinstance(content, str) else json.dumps(content, default=str)
    lines = [l.strip() for l in text.splitlines() if l.strip()]
    err = next((l for l in lines if _ERR.search(l)), None)
    if err:
        return "ERROR: " + err[:max_chars]
    first = lines[0] if lines else "(empty)"
    return ("ok: " + first)[:max_chars] + (f" (+{len(text)} chars pruned)" if len(text) > max_chars else "")


def trim_history(messages: list, keep_last_n: int = 2, max_chars: int = 120) -> list:
    """Keep the newest keep_last_n tool results in full; stub older ones. Returns a new list."""
    tool_idx = [i for i, m in enumerate(messages) if m.get("role") == "tool"]
    old = set(tool_idx[:-keep_last_n] if keep_last_n > 0 else tool_idx)
    out = []
    for i, m in enumerate(messages):
        if i in old:
            stub = {k: m[k] for k in ("role", "tool_call_id", "name") if k in m}
            stub["content"] = "[pruned] " + summarize(m.get("content", ""), max_chars)
            out.append(stub)
        else:
            out.append(m)
    return out
