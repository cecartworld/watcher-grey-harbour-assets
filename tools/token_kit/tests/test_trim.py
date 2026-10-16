from trim import trim_history

def test_trim():
    msgs = [{"role": "user", "content": "go"},
            {"role": "tool", "tool_call_id": "a", "name": "render", "content": "Starting\nRender failed: missing texture"},
            {"role": "tool", "tool_call_id": "b", "name": "export", "content": "Exported 12 meshes " + "x" * 500},
            {"role": "tool", "tool_call_id": "c", "name": "ls", "content": "keep me"},
            {"role": "tool", "tool_call_id": "d", "name": "ls", "content": "keep me too"}]
    out = trim_history(msgs, keep_last_n=2)
    assert out[1]["tool_call_id"] == "a" and out[1]["name"] == "render"
    assert "ERROR" in out[1]["content"] and "missing texture" in out[1]["content"]
    assert out[2]["content"].startswith("[pruned] ok: Exported") and len(out[2]["content"]) < 200
    assert out[3:] == msgs[3:] and out[0] == msgs[0]
    assert msgs[1]["content"].startswith("Starting")  # input untouched

def test_keep_zero():
    out = trim_history([{"role": "tool", "tool_call_id": "a", "content": "ok"}], keep_last_n=0)
    assert out[0]["content"].startswith("[pruned]")
