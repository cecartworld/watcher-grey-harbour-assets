"""Dense tab-separated codec for scene transforms: name x y z rx ry rz sx sy sz."""
FIELDS = ("name", "x", "y", "z", "rx", "ry", "rz", "sx", "sy", "sz")
HEADER = "#TOON-2 " + "\t".join(FIELDS)
_ESC = {"\\": "\\\\", "\t": "\\t", "\n": "\\n", "\r": "\\r"}
_UNESC = {"\\": "\\", "t": "\t", "n": "\n", "r": "\r"}


def _esc(s: str) -> str:
    return "".join(_ESC.get(c, c) for c in s)


def _unesc(s: str) -> str:
    out, i = [], 0
    while i < len(s):
        if s[i] == "\\":
            if i + 1 >= len(s) or s[i + 1] not in _UNESC:
                raise ValueError(f"bad escape in name: {s!r}")
            out.append(_UNESC[s[i + 1]]); i += 2
        else:
            out.append(s[i]); i += 1
    return "".join(out)


def _num(v, d):
    r = round(float(v), d)
    if r == 0:
        r = 0.0
    return f"{r:.{d}f}".rstrip("0").rstrip(".") if d > 0 else str(int(r))


def encode(items: list, decimals: int = 3) -> str:
    """Missing rx/ry/rz default 0, missing sx/sy/sz default 1 (or 'scale' if given)."""
    lines = [HEADER]
    for it in items:
        s = it.get("scale", 1)
        defaults = {"rx": 0, "ry": 0, "rz": 0, "sx": s, "sy": s, "sz": s}
        vals = [_num(it[f] if f in it else defaults[f], decimals) for f in FIELDS[1:]]
        lines.append("\t".join([_esc(str(it["name"]))] + vals))
    return "\n".join(lines)


def decode(text: str) -> list:
    out = []
    for n, line in enumerate(text.split("\n"), 1):
        if not line.strip() or line.startswith("#"):
            continue
        parts = line.rstrip("\r").split("\t")
        if len(parts) != len(FIELDS):
            raise ValueError(f"line {n}: expected {len(FIELDS)} fields, got {len(parts)}")
        try:
            nums = [float(p) for p in parts[1:]]
        except ValueError as e:
            raise ValueError(f"line {n}: bad number ({e})") from None
        out.append(dict(zip(FIELDS, [_unesc(parts[0])] + nums)))
    return out
