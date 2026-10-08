#!/bin/bash
# usage: fx.sh <in.wav> <out_dir> ; makes salvoltar-brass-{mild,medium,heavy}.mp3 (192k, loudnorm I=-16 TP=-1.5)
IN=$1; OUT=$2; mkdir -p "$OUT"; T=$(mktemp -d)
ffmpeg -loglevel error -y -i "$IN" -af "aresample=48000,adelay=150:all=1,apad=pad_dur=0.6" -ac 1 -c:a pcm_f32le $T/dry.wav
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $T/dry.wav)
declare -A V DN AM
# band-pass ~300 Hz-3.5 kHz grille, honky mid, saturation/crush, short metallic comb, crackle (sparse velvet noise)
V[mild]="highpass=f=300:poles=2,lowpass=f=3500:poles=2,equalizer=f=1400:t=q:w=1.2:g=4,volume=4dB,asoftclip=type=tanh:oversample=4,aecho=0.85:0.5:5:0.22"; DN[mild]=0.0015; AM[mild]=0.010
V[medium]="highpass=f=330:poles=2,highpass=f=330:poles=2,lowpass=f=3300:poles=2,lowpass=f=3300:poles=2,equalizer=f=1600:t=q:w=1.0:g=6,volume=8dB,asoftclip=type=atan:oversample=4,acrusher=bits=10:mix=0.35:mode=log,aecho=0.85:0.6:4|9:0.3|0.2"; DN[medium]=0.004; AM[medium]=0.020
V[heavy]="highpass=f=380:poles=2,highpass=f=380:poles=2,lowpass=f=3000:poles=2,lowpass=f=3000:poles=2,equalizer=f=1800:t=q:w=0.8:g=8,volume=13dB,asoftclip=type=hard:param=0.8:oversample=4,acrusher=bits=8:samples=2:mix=0.5:mode=log,aecho=0.8:0.7:3|7|12:0.35|0.28|0.18,vibrato=f=7:d=0.04"; DN[heavy]=0.008; AM[heavy]=0.040
for k in mild medium heavy; do
  CH=${V[$k]}; DEN=${DN[$k]}; AMP=${AM[$k]}
  ffmpeg -loglevel error -y -i $T/dry.wav -f lavfi -i "anoisesrc=d=$D:c=velvet:density=$DEN:a=$AMP:r=48000,highpass=f=1500,lowpass=f=6000" \
    -filter_complex "[0:a]$CH[v];[1:a]volume=1[n];[v][n]amix=inputs=2:duration=first:normalize=0,highpass=f=120,lowpass=f=6500" -c:a pcm_f32le $T/$k.wav
  J=$(ffmpeg -hide_banner -nostats -i $T/$k.wav -af loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p')
  mi=$(echo "$J" | python3 -c "import sys,json;d=json.load(sys.stdin);print(f\"measured_I={d['input_i']}:measured_TP={d['input_tp']}:measured_LRA={d['input_lra']}:measured_thresh={d['input_thresh']}:offset={d['target_offset']}\")")
  ffmpeg -loglevel error -y -i $T/$k.wav -af "loudnorm=I=-16:TP=-1.5:LRA=11:$mi:linear=true,aresample=44100" -c:a libmp3lame -b:a 192k "$OUT/salvoltar-brass-$k.mp3"
  echo "$k: $(ffmpeg -hide_banner -nostats -i "$OUT/salvoltar-brass-$k.mp3" -af ebur128=peak=true -f null - 2>&1 | grep -E '^\s+(I:|Peak:)' | tr -s ' ' | tr '\n' ' ')"
done
rm -rf $T
