#!/bin/bash
set -euo pipefail
PYTHON_BIN="${PYTHON:-python}"
# Use a dedicated VERSA environment. The SDK extra pins Transformers and NumPy.
wheel="https://github.com/QwenAudio/Qwen-Audio-Jev/releases/download/sdk-v0.6.1/qwen_audio_jev-0.6.1-py3-none-any.whl"
if [[ -n "${JEV_WHEEL:-}" ]]; then
    wheel=$("$PYTHON_BIN" -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve(strict=True).as_uri())' "$JEV_WHEEL")
fi
"$PYTHON_BIN" -m pip install "qwen-audio-jev[hf] @ ${wheel}#sha256=68d9025948720d0dfd96570200264b3cfc913070750c8d5085ee7a27eb8e16f6"
"$PYTHON_BIN" -m pip check
"$PYTHON_BIN" -c 'from qwen_audio_jev import JevProcessor; from qwen_audio_jev.hf.inference import load_inference_model'
