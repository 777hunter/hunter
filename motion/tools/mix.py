"""Mix narration clips and a ducked music bed onto a silent video.
Usage: python3 mix.py VIDEO MUSIC VO_DIR OUT   (VO_DIR holds vo_01.mp3 ... matching narration_lines.L)"""
import subprocess, sys, os
here = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(here, 'narration_lines.py')).read())
video, music, vo, out = sys.argv[1:5]
ins = ['-i', video, '-i', music]; fc = []; labs = []
for i, (s, e, t) in enumerate(L, 1):
    ins += ['-i', os.path.join(vo, f'vo_{i:02d}.mp3')]; ms = int(s * 1000)
    fc.append(f'[{i+1}:a]aresample=48000,aformat=channel_layouts=stereo,adelay={ms}|{ms}[v{i}]'); labs.append(f'[v{i}]')
fc.append(''.join(labs) + f'amix=inputs={len(L)}:normalize=0,apad=whole_dur=90,asplit=2[vo][sc]')
fc.append('[1:a]aresample=48000,aformat=channel_layouts=stereo,volume=0.32,afade=t=in:st=0:d=1.0,afade=t=out:st=88.3:d=1.7[mu]')
fc.append('[mu][sc]sidechaincompress=threshold=0.03:ratio=6:attack=40:release=600:makeup=1[duck]')
fc.append('[vo][duck]amix=inputs=2:normalize=0:duration=longest,loudnorm=I=-16:TP=-1.5:LRA=11,atrim=0:90[a]')
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', *ins, '-filter_complex', ';'.join(fc), '-map', '0:v', '-map', '[a]',
                '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-movflags', '+faststart', out], check=True)
