#!/usr/bin/env bash
# Usage: compose.sh BASE.mp4 CUT1 CUT2 CUT3 OVERLAY_DIR OUT.mp4
set -euo pipefail
BASE=$1; C1=$2; C2=$3; C3=$4; OV=$5; OUT=$6
prep(){ # clip overlay fadein-colour -> 6s graded segment with captions
  local clip=$1 ov=$2 fin=$3 dur
  dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$clip")
  local f; f=$(python3 -c "d=float('$dur');print(f'{max(1.0,6.0/d):.4f}')")
  echo "[$(basename "$clip")] ${dur}s, stretch x$f" >&2
  echo "[CLIP]setpts=PTS*$f,fps=30,scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080,trim=0:6,setpts=PTS-STARTPTS,eq=saturation=0.55:contrast=1.06:brightness=-0.02,vignette=PI/5,format=yuva420p[g];[g][OVL]overlay=0:0:shortest=1,fade=t=in:st=0:d=0.35:color=$fin,fade=t=out:st=5.65:d=0.35:color=f4f2ed,format=yuv420p,setsar=1"
}
F1=$(prep "$C1" "$OV/ov1.mov" 000000); F2=$(prep "$C2" "$OV/ov2.mov" f4f2ed); F3=$(prep "$C3" "$OV/ov3.mov" f4f2ed)
FC="$(echo "$F1" | sed 's/\[CLIP\]/[1:v]/; s/\[OVL\]/[4:v]/; s/\[g\]/[g1]/g')[s1];\
$(echo "$F2" | sed 's/\[CLIP\]/[2:v]/; s/\[OVL\]/[5:v]/; s/\[g\]/[g2]/g')[s2];\
$(echo "$F3" | sed 's/\[CLIP\]/[3:v]/; s/\[OVL\]/[6:v]/; s/\[g\]/[g3]/g')[s3];\
[0:v]trim=6:38,setpts=PTS-STARTPTS,setsar=1[b1];[0:v]trim=44:66,setpts=PTS-STARTPTS,setsar=1[b2];[0:v]trim=72:90,setpts=PTS-STARTPTS,setsar=1[b3];\
[s1][b1][s2][b2][s3][b3]concat=n=6:v=1:a=0[v]"
ffmpeg -loglevel error -y -i "$BASE" -i "$C1" -i "$C2" -i "$C3" -i "$OV/ov1.mov" -i "$OV/ov2.mov" -i "$OV/ov3.mov" \
  -filter_complex "$FC" -map "[v]" -c:v libx264 -pix_fmt yuv420p -crf 18 -preset medium -movflags +faststart "$OUT"
ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT"
