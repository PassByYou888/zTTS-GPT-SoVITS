# Dependencies and CPU / GPU Runtime Guide

This page answers which Python packages are required, whether the project runs on CPU and GPU, and how to install everything for zTTS-GPT-SoVITS.

## 1. Three separate Python environments

zTTS-GPT-SoVITS uses three process layers. Keep their dependencies separate.

1. **Control process and tools** (`tts_lf_service.py`, `download_models.py`, `src/ttslf/`)
   - Python standard library + vendored `vendor/lingofuse/` only; Python 3.10+ (tested on Windows x64 with Python 3.14.7).
   - Calls the four native DLLs in `deploy/` (`LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, `mimalloc-redirect.dll`); obtain them with `scripts/fetch_runtime.ps1`.
2. **GPT-SoVITS worker inference environment** (`src/ttslf/workers/gptsovits.py`)
   - Python 3.11 (Windows x64), PyTorch 2.6.0 + torchaudio 2.6.0.
   - Interpreter path: `engines.gpt-sovits.python` in `config/service.json`, default `${TTS_LAB_ROOT}/envs/gptsovits/Scripts/python.exe`.
   - Pinned packages: `requirements/engine-gpt-sovits-py311.txt` (141 pins; PyTorch/torchaudio are installed separately from the PyTorch wheel index).
3. **Optional HTTP access** (`vendor/lingofuse/bridge.py`, not used by the CLI demo)
   - Needs `flask` and `requests` in the control-process Python: `python -m pip install flask requests`.

## 2. What the worker pins do

`requirements/engine-gpt-sovits-py311.txt` is a full freeze of the working worker environment. Main pillars for GPT-SoVITS:

- PyTorch 2.6.0 / torchaudio 2.6.0 (installed separately, cu124 wheel for the verified configuration).
- GPT-SoVITS text front-end: `transformers` (for the offline `chinese-roberta-wwm-ext-large` BERT), `tokenizers`, `jieba_fast`/`jieba`, `pypinyin`, `g2p_en`, `pyopenjtalk`/`jpype` extras, `cn2an`, `wordsegment`, `LangSegment`, `Budoux`.
- Audio: `librosa`, `soundfile`, `numpy`, `scipy`, `ffmpeg-python`; `onnxruntime` for the G2PW polyphone model; `peft`, `accelerate` helper deps.
- The worker patches lang-segmentation offline (a small character-range heuristic replaces the `fast_langdetect` download).

## 3. CPU or GPU?

The worker defaults to `device=cuda` and `is_half=true` (FP16), the normal GPT-SoVITS v2 configuration on an NVIDIA GPU. GPU: install the CUDA wheel (`cu124`), keep `device = "cuda"`; the recorded evidence was produced this way. CPU: set `device = "cpu"` and `is_half = false` — the worker passes both to the upstream `TTS_Config`, but CPU execution is not verified here. The runtime groups total about 1.8 GB (pretrained v2 weights + G2PW model + offline BERT/HuBERT); an NVIDIA CUDA-capable GPU was used for the recorded self-test.

## 4. Fresh installation on a new machine

Prerequisites: Windows x64, Python 3.11 for the worker, Python 3.10+ for the control process, Git.

```powershell
cd <repository>
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
python scripts\download_models.py --hash

# Worker virtual environment (Python 3.11)
<Python311>\python.exe -m venv "%TTS_LAB_ROOT%\envs\gptsovits"
& "%TTS_LAB_ROOT%\envs/gptsovits/Scripts/python.exe" -m pip install --upgrade pip
& "%TTS_LAB_ROOT%\envs/gptsovits/Scripts/python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs/gptsovits/Scripts/python.exe" -m pip install -r requirements/engine-gpt-sovits-py311.txt

python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine gpt-sovits
```

## 5. Troubleshooting

- **`ModuleNotFoundError: No module named 'torch'`** — the worker Python in `config/service.json` lacks the packages; check `engines.gpt-sovits.python` and install with that interpreter.
- **`python_ok=false` / `model_ok=false` in `--engines`** — the interpreter path or model directory is wrong; run `python scripts\download_models.py --check --hash`.
- **Missing `deploy\LingoFuse64.dll`** — run `powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary`.
- **Model checksum failure** — `python scripts\download_models.py --check --hash` locates bad files; re-run with `--hash` (add `--force` to redownload).
- **`torch.cuda.is_available()` is False** — CUDA wheel not installed, driver missing, or no NVIDIA GPU; see section 3.

