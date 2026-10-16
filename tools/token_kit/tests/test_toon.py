import pytest
from toon import encode, decode

def test_roundtrip_and_rounding():
    items = [{"name": "Pier\t2\nmarket\\x", "x": 1.23456, "y": -0.00001, "z": 3,
              "rx": 0, "ry": 90.5, "rz": 0, "sx": 1, "sy": 2, "sz": 1}]
    s = encode(items, decimals=2)
    assert "1.23" in s and s.count("\n") == 1
    d = decode(s)[0]
    assert d["name"] == items[0]["name"] and d["x"] == 1.23 and d["y"] == 0.0 and d["sy"] == 2

def test_defaults():
    d = decode(encode([{"name": "buoy", "x": 0, "y": 0, "z": 0, "scale": 2}]))[0]
    assert d["rx"] == 0 and d["sx"] == d["sz"] == 2

@pytest.mark.parametrize("bad", ["a\t1\t2", "a\t1\t2\t3\t4\t5\t6\t7\t8\tnope", "a\\q\t1\t1\t1\t1\t1\t1\t1\t1\t1"])
def test_malformed(bad):
    with pytest.raises(ValueError):
        decode(bad)
