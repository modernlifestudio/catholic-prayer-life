#!/usr/bin/env python3
"""Render the guided-audio narration clips (same voice and chain as the app's
bundled natural voice: Kokoro-82M af_heart, speed 0.92, en-us, EQ, -16 LUFS),
encoded mono AAC-LC 48 kbps 24 kHz."""
import json, subprocess, sys
from pathlib import Path
import soundfile as sf
from kokoro_onnx import Kokoro

B = Path(__file__).resolve().parent
R = Path('/workspace/modernlife/longform-build')
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else B / 'm4a'
OUT.mkdir(parents=True, exist_ok=True)
(B / 'wav').mkdir(exist_ok=True)
k = Kokoro(str(R / 'kokoro-v1.0.onnx'), str(R / 'voices-v1.0.bin'))

lines = json.loads((B / 'lines.json').read_text())
manifest = {}
for cid, text in lines.items():
    ph = k.tokenizer.phonemize(text, 'en-us')
    a, s = k.create(ph, voice='af_heart', speed=.92, lang='en-us', is_phonemes=True)
    raw = B / 'wav' / f'{cid}.wav'
    sf.write(raw, a, s)
    dst = OUT / f'{cid}.m4a'
    subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-i', str(raw),
        '-af', 'highshelf=f=6500:g=-2,lowshelf=f=200:g=1.5,loudnorm=I=-16:TP=-2:LRA=11',
        '-ar', '24000', '-ac', '1', '-c:a', 'aac', '-b:a', '48k', '-movflags', '+faststart', str(dst)], check=True)
    d = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(dst)],
        check=True, capture_output=True, text=True).stdout.strip()
    manifest[cid] = {'text': text, 'ms': int(round(float(d) * 1000))}
    print(cid, manifest[cid]['ms'], text, flush=True)

# One second of silence, for the pauses between prayers.
sil = OUT / 'silence.m4a'
subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-f', 'lavfi', '-i',
    'anullsrc=r=24000:cl=mono', '-t', '1', '-c:a', 'aac', '-b:a', '16k', '-movflags', '+faststart', str(sil)], check=True)
(B / 'rendered.json').write_text(json.dumps(manifest, indent=1, ensure_ascii=False))
