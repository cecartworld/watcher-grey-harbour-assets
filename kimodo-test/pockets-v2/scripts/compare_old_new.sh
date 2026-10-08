#!/bin/bash
# Side-by-side: OLD kimodo-test hands_in_pockets (no coat pockets, hands stop on the hips) | NEW pockets_J full | NEW pockets_J hip close-up
set -eu
K=/workspace/watcher-grey-harbour/kimodo-test; P=$K/pockets-v2
FONT="/usr/share/fonts/truetype/sand-box/google/Inter/Inter-VariableFont_opsz,wght.ttf"
lab(){ echo "drawtext=fontfile='$FONT':text='$1':x=10:y=h-30:fontsize=18:fontcolor=white:box=1:boxcolor=black@0.55:boxborderw=6"; }
mk(){ old=$1; new=$2; close=$3; out=$4; tnew=$5
  n=$(ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=nb_read_frames -of csv=p=0 $new)
  ffmpeg -v error -y -i $old -i $new -i $close -filter_complex    "[0:v]scale=360:480,setsar=1,tpad=stop_mode=clone:stop=-1,$(lab 'OLD - no pockets (hands stop at hips)')[a];[1:v]scale=360:480,setsar=1,$(lab "$tnew")[b];[2:v]scale=480:480,setsar=1,$(lab 'NEW - hip close-up')[c];[a][b][c]hstack=3,trim=end_frame=$n[o]"    -map "[o]" -r 24 -c:v libx264 -crf 22 -pix_fmt yuv420p $out && echo "wrote $out ($n frames)"
}
mk $K/previews/clips/hands_in_pockets.mp4 $P/previews/clips/pockets_J_full.mp4 $P/previews/clips/pockets_J_close.mp4 $P/comparison/sbs_old_vs_new_pockets_J.mp4 'NEW - coat pockets + hand IK'
mk $K/previews/clips/hands_in_pockets.mp4 $P/previews/clips/walk_pockets_A_full.mp4 $P/previews/clips/walk_pockets_A_close.mp4 $P/comparison/sbs_old_vs_new_walk_pockets_A.mp4 'NEW - slow walk, hands in pockets'
