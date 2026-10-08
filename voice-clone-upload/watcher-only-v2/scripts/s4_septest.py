# Before/after comparison of separation chains on 8 test clips (5 heaviest-background + 2 median + reference)
import json, os, sys
from common import *
import sep, torchaudio
TEST = ["ep371-xCSesFyc8PU","ep291-PiS0fzlQUeQ","ep044-vtztj-nQ0GA","ep419-8i_kQtrSZaE","ep262-wTX2E07Yju4","ep305-vKoNYY20Zss","ep028-uQRiecHnV8o","ep439-Ii0GPplYMSE"]
D = WORK + "/septest"; os.makedirs(D, exist_ok=True)
stage = sys.argv[1] if __name__ == "__main__" else None
if stage in ("Kim_Vocal_2.onnx", "UVR-MDX-NET-Voc_FT.onnx"):
    sep.mdx_separate([f"{SRC}/{b}.wav" for b in TEST], stage, f"{D}/{stage.split('.')[0]}")
elif stage == "df":
    for chain in ["htdemucs", "Kim_Vocal_2", "UVR-MDX-NET-Voc_FT"]:
        os.makedirs(f"{D}/{chain}+df", exist_ok=True)
        for b in TEST:
            p = f"{VOC}/{b}.wav" if chain == "htdemucs" else f"{D}/{chain}/{b}.wav"
            y, sr = sf.read(p, dtype="float32", always_2d=True); y = y.mean(1)
            for lim in (12, 20):
                o = sep.df_enhance(y, sr, lim)
                sf.write(f"{D}/{chain}+df/{b}_lim{lim}.wav", o, 48000)
