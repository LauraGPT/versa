# Jev Tiny NISQA Live

`jev_nisqa_live` estimates the overall listening quality of a single phone speech recording on a 1–5 scale. It uses the [NISQA Live rating head](https://huggingface.co/FunAudioLLM/Qwen-Audio-3.1-Jev-Tiny-NISQA-Live) trained on English phone speech with the original Jev Tiny checkpoint. The output is the expected rating across five ordered levels. It needs no reference audio or transcript.

## Run on CPU

Use a separate Python 3.12 environment with matching CPU builds of PyTorch and TorchAudio. From a checkout containing this metric, install VERSA and the [Jev SDK 0.6.1](https://github.com/QwenAudio/Qwen-Audio-Jev/releases/tag/sdk-v0.6.1). The SDK's `hf` extra pins **Transformers 5.3.0** and **NumPy 1.26.4**. Keep metrics requiring Transformers 4.x in another environment. These pins only apply to the optional SDK installation.

```bash
python -m pip install .
bash tools/install_jev_nisqa_live.sh
```

The [installer](../tools/install_jev_nisqa_live.sh) checks the wheel digest and package compatibility. To use a downloaded wheel set `JEV_WHEEL` to its local path. Dependencies must be installed or available to pip. The installer does not download weights.

Both checkpoints use [CC BY-NC-SA 4.0](https://huggingface.co/FunAudioLLM/Qwen-Audio-3.1-Jev-Tiny/blob/63057b786f90c0faf5a98ffaa285e05c9bb76a5d/LICENSE), including the noncommercial condition. Prepare the two fixed revisions in VERSA's shared Hugging Face cache and place mono WAV files under `audio/`.

```bash
export VERSA_HF_CACHE_DIR="$PWD/versa_cache/huggingface"
hf download FunAudioLLM/Qwen-Audio-3.1-Jev-Tiny --revision 63057b786f90c0faf5a98ffaa285e05c9bb76a5d --cache-dir "$VERSA_HF_CACHE_DIR"
hf download FunAudioLLM/Qwen-Audio-3.1-Jev-Tiny-NISQA-Live decision-head.json score.safetensors example.wav --revision 44048dff53a161e25160577a0824bc8c2974e3dd --cache-dir "$VERSA_HF_CACHE_DIR"
versa-score --score_config egs/separate_metrics/jev_nisqa_live.yaml --pred audio/ --io dir --output_file results.jsonl --strict
```

Scoring reads local files only. It loads one CPU model per scorer process and checks the head against its base. With `--cache_folder CACHE`, prepare the snapshots in `CACHE/huggingface`. For explicit paths use `checkpoint` (base directory) and `decision_head` (JSON file) in the [example YAML](../egs/separate_metrics/jev_nisqa_live.yaml). The `cache_dir` setting applies to missing paths when `VERSA_HF_CACHE_DIR` is unset.

Jev receives the original prediction and its sample rate even when the same run includes a lower-rate reference for STOI or PESQ. Paired metrics still use the aligned signals. Start a new output file if you previously scored mixed rates with the earlier adapter. The SDK resamples to 16 kHz using FFmpeg and scores the full recording if the audio and question together fit the released processor’s 2,048-token context. Six minutes already exceeds that budget. Longer inputs produce a failed metric in VERSA. Split them into shorter clips before scoring and interpret each clip’s rating separately. Both mono float audio in [-1, 1] and signed PCM16 are supported. The Python metric rejects multi-channel arrays; VERSA's file scorer selects the first channel before calling waveform metrics.

## Check the installation

From the checkout, with pytest installed and both snapshots prepared, run the optional test on the [published example](https://huggingface.co/FunAudioLLM/Qwen-Audio-3.1-Jev-Tiny-NISQA-Live/resolve/44048dff53a161e25160577a0824bc8c2974e3dd/example.wav). The reference-condition clip scores about 3.29 in CPU FP32.

```bash
VERSA_RUN_REAL_MODEL_TESTS=1 python -m pytest -q test/test_pipeline/test_jev_nisqa_live_real.py
```

## Interpretation

The head was trained to predict listener mean opinion scores. Individual recordings can move farther from the human mean after tuning. The [232-recording held-out evaluation](https://huggingface.co/FunAudioLLM/Qwen-Audio-3.1-Jev-Tiny-NISQA-Live#how-close-are-the-ratings-to-listeners) includes original and tuned predictions for German conversation recordings and reference conditions. This metric predicts overall quality; VERSA's separate `nisqa` metric also estimates degradation dimensions.
