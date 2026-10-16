import compress
PROSE = ("The Revenant walks along the pier at dusk and hears the fishermen talking about "
         "the lighthouse keeper who lost his key somewhere near the whale. ") * 4

def test_detects_technical():
    assert compress.looks_technical('{"a": 1, "b": [1, 2]}')
    assert compress.looks_technical("import os\ndef f():\n    return 1\n")
    assert compress.looks_technical("name: crate\npath: assets/crate.glb\nscale: 1.0\n")
    assert compress.looks_technical("crate\t1\t2\t3\nbuoy\t4\t5\t6")
    assert not compress.looks_technical(PROSE)

def test_skips_and_fallback(monkeypatch):
    code = "def f():\n    return 1\n" * 30
    assert compress.compress(code) == code
    assert compress.compress("short text") == "short text"
    monkeypatch.setattr(compress, "_get", lambda: None)
    assert compress.compress(PROSE) == PROSE

def test_uses_compressor(monkeypatch):
    class Fake:
        def compress_prompt(self, t, **k): return {"compressed_prompt": "short"}
    monkeypatch.setattr(compress, "_get", lambda: Fake())
    assert compress.compress(PROSE) == "short"
