#!/bin/bash
# Timeline (s): shot1 0-8 wide | shot2 8-16 low angle | shot3 16-24 OTS | shot4 24-32 close-up
set -e
cd /workspace/watcher-grey-harbour/pier-pirate/audio
S=sfx/wav
D=32
# --- Dialogue stem (clips pre-normalised to -17 LUFS: n-norm, pA/pB/pC-norm) ---
ffmpeg -v error -y \
 -i n-norm.wav -i pA-norm.wav -i pB-norm.wav -i pC-norm.wav -filter_complex "
[0]adelay=${PN:-750}:all=1[n];
[1]adelay=${PA:-11200}:all=1[a];
[2]adelay=${PB:-18000}:all=1[b];
[3]adelay=${PC:-26000}:all=1[c];
[n][a][b][c]amix=inputs=4:normalize=0:duration=longest,apad=whole_dur=$D,atrim=0:$D[out]" -map "[out]" -ar 48000 -ac 1 stem-dialogue.wav
# --- Ambience/SFX stem (stereo) ---
ffmpeg -v error -y \
 -i $S/wharf-boat2-pd.wav -i $S/waves-tropical-cc0.wav -i $S/gulls-dawn-pd.wav -i $S/gulls-xc707075-cc0.wav \
 -i $S/engine-seffle-ccby4.wav -i $S/shiphorn-albatros-cc0.wav -i $S/foghorn-bremerhaven-cc0.wav -i $S/shipbell-sodek-ccby4.wav \
 -i $S/creak-chair-pd.wav -i $S/creak-casket-pd.wav -i $S/water-rocks-tide-pd.wav -i $S/wharf-boat3-pd.wav -filter_complex "
[0]atrim=10:42,asetpts=N/SR/TB,volume=4dB,pan=stereo|c0=c0|c1=c0[bed];
[1]atrim=20:52,asetpts=N/SR/TB,lowpass=f=900,highpass=f=60,volume=-17dB,pan=stereo|c0=c0|c1=0.8*c0[sea];
[2]atrim=4:12,asetpts=N/SR/TB,highpass=f=500,volume=9dB,afade=t=in:d=1,afade=t=out:st=6.5:d=1.5,adelay=200|900[g1];
[3]atrim=1:10,asetpts=N/SR/TB,highpass=f=500,volume=2dB,afade=t=in:d=0.8,afade=t=out:st=7.5:d=1.5,adelay=15000|15300[g2];
[2]atrim=21:31,asetpts=N/SR/TB,highpass=f=500,volume=3dB,afade=t=in:d=1,afade=t=out:st=8:d=2,adelay=21500|22000[g3];
[3]atrim=4.5:8.5,asetpts=N/SR/TB,highpass=f=500,volume=4dB,afade=t=in:d=0.3,afade=t=out:st=3:d=1,adelay=8400|8600[g4];
[4]atrim=5:37,asetpts=N/SR/TB,lowpass=f=450,volume=-20dB,afade=t=in:d=3,pan=stereo|c0=0.6*c0|c1=c0[eng];
[5]atrim=2.5:8.5,asetpts=N/SR/TB,lowpass=f=700,volume=-30dB,aecho=0.8:0.7:400|900:0.35|0.2,afade=t=in:d=0.8,afade=t=out:st=3.5:d=2.5,adelay=15400|15600[horn];
[6]atrim=0:6,asetpts=N/SR/TB,lowpass=f=500,volume=-32dB,aecho=0.8:0.7:500|1100:0.3|0.15,afade=t=in:d=0.3,afade=t=out:st=3:d=3,pan=stereo|c0=0.7*c0|c1=c0[fog];
[6]atrim=0:6,asetpts=N/SR/TB,lowpass=f=500,volume=-33dB,aecho=0.8:0.7:500|1100:0.3|0.15,afade=t=in:d=0.3,afade=t=out:st=3:d=3,adelay=28600|28900[fog2];
[7]atrim=0:5,asetpts=N/SR/TB,lowpass=f=4000,volume=-22dB,aecho=0.8:0.6:300:0.3,afade=t=out:st=3.5:d=1.5,adelay=8300|8000[bell];
[7]atrim=6:11,asetpts=N/SR/TB,lowpass=f=4000,volume=-24dB,aecho=0.8:0.6:300:0.3,afade=t=out:st=3.5:d=1.5,adelay=23400|23100[bell2];
[8]atrim=0:6.5,asetpts=N/SR/TB,highpass=f=120,lowpass=f=3000,volume=4dB,adelay=13600|13700[cr1];
[9]asetpts=N/SR/TB,lowpass=f=2500,volume=-10dB,adelay=19800|19900[cr2];
[9]asetpts=N/SR/TB,lowpass=f=2000,asetrate=40000,aresample=48000,volume=-12dB,adelay=4200|4300[cr3];
[10]atrim=3:11,asetpts=N/SR/TB,volume=-2dB,afade=t=in:d=0.5,afade=t=out:st=6:d=2,adelay=1500|1500[splash];
[11]atrim=35:43,asetpts=N/SR/TB,highpass=f=100,volume=-8dB,afade=t=in:d=1,afade=t=out:st=6:d=2,adelay=16000|16000[rig];
[bed][sea][g1][g2][g3][eng][horn][fog][fog2][bell][bell2][cr1][cr2][cr3][splash][rig][g4]amix=inputs=17:normalize=0,apad=whole_dur=$D,atrim=0:$D,afade=t=in:d=1.2,afade=t=out:st=30.3:d=1.7[out]" -map "[out]" -ar 48000 -ac 2 stem-ambience.wav
# --- Final mix: duck ambience under dialogue ---
ffmpeg -v error -y -i stem-ambience.wav -i stem-dialogue.wav -filter_complex "
[1]asplit=2[dsc][dmix];
[dsc]pan=stereo|c0=c0|c1=c0[sc];
[0]volume=${AMB:-0dB}[amb];
[amb][sc]sidechaincompress=threshold=0.03:ratio=4:attack=30:release=500:makeup=1[ducked];
[dmix]pan=stereo|c0=c0|c1=c0[dl];
[ducked][dl]amix=inputs=2:normalize=0,alimiter=limit=0.89:level=false[m]" -map "[m]" -ar 48000 mix-pre.wav
ffmpeg -v error -y -i mix-pre.wav -af "volume=3.2dB,alimiter=limit=0.80:attack=3:release=60:level=false" -ar 48000 mix-final.wav
