# token_kit: small token savers for the Grey Harbour pipeline

These are plain Python modules with no required dependencies. Run the tests with `python3 -m pytest -q tests` from this folder.

## cache.py: skip repeat tool runs
```python
from cache import ToolCache
c = ToolCache("mcp_tool_cache.db", ttl=3600)        # ttl in seconds, or None for no expiry
data = c.call("render", {"scene": "pier"}, run_fn, deps=["game/pier.blend"])
ptr  = c.call("render", {...}, run_fn, pointer=True) # small {"handle": "ref://cache/..."}
data = c.get(ptr["handle"])                          # turn the pointer back into the data
c.purge_expired(); c.clear()
```
If a file listed in `deps` changes (mtime or size), the cache runs the tool again. It's safe for several processes at once because it uses WAL mode, a 30 s busy timeout and a fresh connection for each call.

## compress.py: shrink long prose notes only
`compress(text, rate=0.5)` leaves the text unchanged if it's short (under 50 words) or looks like code, JSON or a manifest, or if llmlingua isn't installed. It runs on CPU.
To turn it on: `pip install llmlingua`. The model (`microsoft/llmlingua-2-bert-base-multilingual-cased-meetingbank`, about 700 MB) downloads from Hugging Face the first time it runs. Never use it on code or manifests.

## trim.py: shrink old tool results in a chat history
`trim_history(messages, keep_last_n=2)` keeps the newest N tool results in full. Older ones become stubs that keep `tool_call_id` and `name` along with a one-line real summary. Errors are kept as `ERROR: <line>`.

## toon.py: compact scene transforms
```python
from toon import encode, decode
s = encode([{"name": "crate", "x": 1, "y": 2, "z": 0, "ry": 90, "sx": 1, "sy": 1, "sz": 2}], decimals=3)
items = decode(s)
```
Each object becomes one tab-separated line: `name x y z rx ry rz sx sy sz`. Missing rotation defaults to 0, and missing scale defaults to 1 or to `scale`. Tabs, newlines and backslashes in names are escaped. A malformed line raises `ValueError` instead of being skipped.
