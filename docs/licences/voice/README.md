# Natural voice: licence notes (Catholic Prayer Life 1.2.0)

Written Sun 29 Nov 2026 (Europe/London). Not legal advice.

## What ships in the app
Only pre-rendered audio files (`assets/audio/voice/en/*.m4a`, mono AAC-LC 32 kbps) and a manifest
(`assets/audio/voice/manifest.json`). No speech model, no phonemiser and no speech engine code ships.
Nothing is downloaded; no data leaves the device (privacy label unchanged).

## How the audio was made (on the build box only)
| Component | Licence | Saved copy / source |
|---|---|---|
| Kokoro-82M v1.0 weights (hexgrad), voice `af_heart` | Apache License 2.0 (model card front matter `license: apache-2.0`: "With Apache-licensed weights, Kokoro can be deployed anywhere from production environments to personal projects.") | `kokoro-82m-README.md`, `kokoro-82m-VOICES.md` (fetched 29 Nov 2026 from https://huggingface.co/hexgrad/Kokoro-82M), `apache-2.0.txt` |
| kokoro-onnx runtime (thewh1teagle), model files `kokoro-v1.0.onnx` / `voices-v1.0.bin` | MIT | `kokoro-onnx-LICENSE.txt` (https://github.com/thewh1teagle/kokoro-onnx) |
| espeak-ng via phonemizer / espeakng-loader (grapheme-to-phoneme at render time) | GPL-3.0-or-later | Used on the box only; not distributed. The GPL FAQ treats program output as not covered by the program's copyright unless it copies the program's own material: https://www.gnu.org/licenses/gpl-faq.en.html#WhatCaseIsOutputGPL |
| Training data | Model card: "trained exclusively on permissive/non-copyrighted audio data"; CC BY sets listed (Koniwa, SIWIS) relate to the Japanese and French voices, not `af_heart` | `kokoro-82m-README.md` |

Settings: voice `af_heart`, speed 0.92, lang `en-us` (as the Video Maker pipeline), then EQ (high shelf 6.5 kHz −2 dB,
low shelf 200 Hz +1.5 dB) and loudness −16 LUFS; no echo, no tempo change.

## Credit shown in the app
Settings › Acknowledgements (5 languages), English: "Natural voice for English prayers: made with the Kokoro
text-to-speech model (hexgrad/Kokoro-82M, voice af_heart), Apache License 2.0. It is a synthetic voice, recorded
in advance and built into the app."

## Which texts were voiced
Allowlist logic (`/workspace/aso/am18-voice/allowlist.csv`, rendered by `render.py`): every English prayer in
`assets/data/book_prayers.json` EXCEPT
- the 63 ids flagged in the 25 Nov 2026 liturgical copyright audit (`flagged-ids.json`: ICEL / Roman Missal /
  Liturgy of the Hours / Book of Blessings / Rite of Penance, other third-party texts, the addendum, and the
  modern Bible translations), whatever their later replacement status;
- Latin / mixed-language prayers (cpl-0008, cpl-0029);
- prayers excluded after the spot-check (`voice-exclusions.csv`, with reasons).
The app also refuses a recording if the prayer's words no longer match the hash in the manifest, and never voices
a rights-flagged id (`lib/data/rights_flags.dart`).

## Spot-check

Every rendered clip was transcribed on the box with faster-whisper base.en (float32) and compared with the prayer text (`asr-spot-check.csv`): 664 clips, mean word error 1.5%, highest 0.20, with differences only on proper names and "Saint". No render was garbled. The ten prayers first left out because the corpus text contained extraction debris were corrected from the source PDF on 29 Nov 2026 (AM-18b), re-rendered and re-checked with every other prayer whose English text changed (64 clips); no prayer is excluded now (`voice-exclusions.csv` is empty).
