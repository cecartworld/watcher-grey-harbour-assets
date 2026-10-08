# separation helpers: MDX (audio-separator) and DeepFilterNet3
import os, sys, glob, shutil
from common import *
MODELS = "/workspace/tools/tts-commercial/models/audio-separator"

def mdx_separate(files, model, outdir, denoise=True):
    from audio_separator.separator import Separator
    os.makedirs(outdir, exist_ok=True)
    s = Separator(model_file_dir=MODELS, output_dir=outdir, output_single_stem="Vocals", output_format="WAV",
                  sample_rate=44100, log_level=30,
                  mdx_params={"hop_length": 1024, "segment_size": 256, "overlap": 0.25, "batch_size": 1, "enable_denoise": denoise})
    s.load_model(model_filename=model)
    res = {}
    for f in files:
        b = os.path.basename(f)[:-4]; target = f"{outdir}/{b}.wav"
        if os.path.exists(target): res[b] = target; continue
        outs = s.separate(f, {"Vocals": b + "__voc"})
        p = os.path.join(outdir, os.path.basename(outs[0]))
        os.replace(p, target); res[b] = target
    return res

_df = None
def df_enhance(y, sr, atten_lim_db=18.0):
    """DeepFilterNet3 on mono float32 y at sr; returns 48 kHz mono."""
    global _df
    import torchaudio
    from df.enhance import init_df, enhance
    if _df is None:
        _df = init_df(log_level="ERROR")
    model, st, _ = _df
    x = torch.from_numpy(np.asarray(y, np.float32))[None]
    if sr != 48000: x = torchaudio.functional.resample(x, sr, 48000)
    with torch.no_grad():
        o = enhance(model, st, x, atten_lim_db=atten_lim_db)
    return o.squeeze(0).numpy()
