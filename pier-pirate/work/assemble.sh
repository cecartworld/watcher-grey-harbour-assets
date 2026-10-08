#!/bin/bash
set -e
cd /workspace/watcher-grey-harbour/pier-pirate
S3=${S3:-clips/shot3-ots.mp4}
OUT=${OUT:-watcher-pier-pirate.mp4}
AMB=2dB PC=26400 work/mix.sh
ffmpeg -v error -y -i clips/shot1-wide.mp4 -i clips/shot2-lowangle.mp4 -i $S3 -i clips/shot4-key-closeup.mp4 -i audio/mix-final.wav -filter_complex "
[0]trim=0:8,setpts=PTS-STARTPTS,scale=1920:1080:flags=lanczos,setsar=1,fps=24[v0];
[1]trim=0:8,setpts=PTS-STARTPTS,scale=1920:1080:flags=lanczos,setsar=1,fps=24[v1];
[2]trim=0:8,setpts=PTS-STARTPTS,scale=1920:1080:flags=lanczos,setsar=1,fps=24[v2];
[3]trim=0:8,setpts=PTS-STARTPTS,scale=1920:1080:flags=lanczos,setsar=1,fps=24[v3];
[v0][v1][v2][v3]concat=n=4:v=1:a=0,eq=saturation=0.85,colorbalance=bs=0.03:bm=0.02,vignette=PI/5,noise=alls=3:allf=t,fade=t=in:st=0:d=0.8,fade=t=out:st=30.6:d=1.4,format=yuv420p[v]" \
 -map "[v]" -map 4:a -c:v libx264 -preset slow -crf 21 -profile:v high -c:a aac -b:a 192k -ar 48000 -movflags +faststart -t 32 $OUT
ffprobe -v error -show_entries format=duration:stream=codec_name,width,height -of compact $OUT
