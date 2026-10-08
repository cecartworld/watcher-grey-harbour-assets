#!/bin/bash
# Side-by-side MP4s: Kimodo (retargeted Watcher, Workbench preview) | UniMate rep_0 | rep_1 | rep_2 (mixamo slot),
# all 360x480 @ 24 fps; shorter UniMate clips hold their last frame. Same camera/preview setup for both.
set -u
K=/workspace/watcher-grey-harbour/kimodo-test
U1=/workspace/watcher-grey-harbour/unimate-plan/results/previews/mixamo     # session 1 (pier walk)
U2=/workspace/watcher-grey-harbour/unimate-plan/results_v2/previews/mixamo  # session 2 (v2 prompts)
pair(){ kim=$1; udir=$2; upfx=$3
  k=$K/previews/clips/$kim.mp4; out=$K/comparison/sbs_${kim}.mp4
  u=($(ls $udir/${upfx}-rep_*.mp4 | sort))
  n=$(ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=nb_read_frames -of csv=p=0 $k)
  ffmpeg -v error -y -i $k -i ${u[0]} -i ${u[1]} -i ${u[2]} -filter_complex \
   "[0:v]scale=360:480,setsar=1[a];[1:v]scale=360:480,setsar=1,tpad=stop_mode=clone:stop=-1[b];[2:v]scale=360:480,setsar=1,tpad=stop_mode=clone:stop=-1[c];[3:v]scale=360:480,setsar=1,tpad=stop_mode=clone:stop=-1[d];[a][b][c][d]hstack=4,trim=end_frame=$n[o]" \
   -map "[o]" -r 24 -c:v libx264 -crf 22 -pix_fmt yuv420p $out && echo "wrote $out ($n frames)"
}
pair pier_weary_walk  $U1 Watcher-pierwalk
pair startled_flinch  $U2 Watcher-flinch
pair hands_in_pockets $U2 Watcher-pockets
pair wary_look        $U2 Watcher-lookleftright
pair stiff_jog_stop   $U2 Watcher-jogstop
pair sidestep_dodge   $U2 Watcher-sidestep
pair chained_sequence $U2 Watcher-startleseq
pair chained_sequence_v2 $U2 Watcher-startleseq
