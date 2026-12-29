# Guided audio narration

The guided Rosary, Night Prayer and sleep prayers reuse the app's bundled
natural-voice recordings (`assets/audio/voice/en/`, see docs/licences/voice/).
The lines those recordings do not cover (the Rosary introduction, the names
of the mystery sets and the twenty mysteries, the Night Prayer and sleep
introductions and closings, and the Compline responsory in the app's own
translation from the Latin) were rendered on the build box with the same
voice and processing: Kokoro-82M, voice af_heart, speed 0.92, en-us, the same
EQ and -16 LUFS. They are encoded as mono AAC-LC 48 kbps, 24 kHz, in
`assets/audio/guided/`. `silence.m4a` is one second of silence for the pauses
between prayers.

- `render.py` renders the clips from `lines.json`.
- `asr-check.json` is the speech-recognition check (faster-whisper base.en,
  float32): every clip matches its script. The only difference is the
  spelling "Kana" for "Cana" in ga-l2.
