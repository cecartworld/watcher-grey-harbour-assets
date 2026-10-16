"""LLMLingua-2 prose compressor (CPU). Skips code/JSON/manifests; no-op if llmlingua missing.
Install (optional): pip install llmlingua   (model downloads from Hugging Face on first use)."""
import json, re

MODEL = "microsoft/llmlingua-2-bert-base-multilingual-cased-meetingbank"
_CODE_RE = re.compile(r"^\s*(def |class |import |from \S+ import|#include|func |extends |var |const |"
                      r"[{}\[\]]\s*$|<\?xml|<\w+[^>]*>)", re.M)
_compressor = None


def looks_technical(text: str) -> bool:
    s = text.strip()
    if not s:
        return True
    if s[0] in "{[":
        try:
            json.loads(s); return True
        except ValueError:
            pass
    if "```" in s or len(_CODE_RE.findall(s)) >= 2:
        return True
    lines = [l for l in s.splitlines() if l.strip()]
    if lines:
        struct = sum(1 for l in lines if "\t" in l or re.match(r"^\s*[\w.\-/]+\s*[:=]\s*\S", l)
                     or re.search(r"[\w\-]+/[\w\-./]+\.\w{2,5}\b", l))
        if struct / len(lines) > 0.4:
            return True
    sym = sum(1 for ch in s if ch in "{}[]()<>;=\\|_/#\t")
    return sym / len(s) > 0.08


def _get():
    global _compressor
    if _compressor is None:
        try:
            from llmlingua import PromptCompressor
        except ImportError:
            return None
        _compressor = PromptCompressor(model_name=MODEL, use_llmlingua2=True, device_map="cpu")
    return _compressor


def compress(text: str, rate: float = 0.5, min_words: int = 50) -> str:
    """Return compressed prose, or the original text if short, technical, or llmlingua unavailable."""
    if len(text.split()) < min_words or looks_technical(text):
        return text
    c = _get()
    if c is None:
        return text
    try:
        return c.compress_prompt(text, rate=rate, force_tokens=["\n", "?", "."])["compressed_prompt"]
    except Exception:
        return text
