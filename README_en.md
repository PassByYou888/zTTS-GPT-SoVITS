# zTTS-GPT-SoVITS — GPT-SoVITS v2 (RVC-Boss / bilibili, few-shot cloning) single-backend TTS service over LingoFuse

> **Z-series open-source navigation**: this project is part of the Z-series open-source ecosystem. Project entry [zpascal.net/capabilities.html?cat=voice](https://zpascal.net/capabilities.html?cat=voice) · Capability and download overview [zpascal.net](https://zpascal.net/) · Desktop workbench [Z-Studio](https://zpascal.net/zstudio.html) · GitHub [@PassByYou888](https://github.com/PassByYou888) · Feedback [Issues](https://github.com/PassByYou888/zTTS-GPT-SoVITS/issues)

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

`zTTS-GPT-SoVITS` is the seventh project in the zTTS series — the stand-alone, single-backend project for **GPT-SoVITS v2 (RVC-Boss / bilibili, few-shot cloning)** (MIT), exposed through the same LingoFuse contract as every other zTTS project: App `TTS`, endpoint `ipc:tts`, protocol version 1, eight JSON APIs.

It was split out of the multi-engine `TTS-LF` bundle so that one backend = one repository: one engine source tree, one worker virtual environment, one model set, one downloader, and one native client. The original `TTS-LF` repository is unchanged; this project is the stripped-out single-backend form.

## At a glance

- **Project:** `zTTS-GPT-SoVITS` (engine id `gpt-sovits`, adapter `src/ttslf/workers/gptsovits.py`)
- **Upstream project:** https://github.com/bilibili/GPT-SoVITS (license: MIT)
- **Protocol:** LingoFuse App `TTS`, endpoint `ipc:tts`, protocol v1
- **APIs:** `tts.info`, `tts.health`, `tts.list_engines`, `tts.list_voices`, `tts.synthesize`, `tts.ping`, `tts.bye`, `tts.shutdown`
- **Languages:** 5: zh, en, ja, ko, yue
- **Voices:** 5 language ids (`en` default, `en`, `ja`, `yue`, `ko`) for reference-audio zero-shot cloning
- **Audio:** 32000 Hz, mono 16-bit PCM WAV
- **Runtime model groups:** gpt-sovits (10 files, 1.2 GB); g2pw-model (7 files, 607.8 MB)
- **Worker environment:** Python 3.11 (`envs/gptsovits/Scripts/python.exe`), pins in `requirements/engine-gpt-sovits-py311.txt`
- **Default device:** `cuda`
- **Pascal client:** `clients/pascal/` (TTS.Types / TTS.Json / TTS.Protocol / TTS.Client / TTS.Service.Manager / TTS.Facade)
- **CLI demo:** `demos/pascal/_1526_ZTTS_GPT-SoVITS_CLI/ztTTS_GPT-SoVITS_demo_cli.lpr` (10-check `--auto` self test)
- **Service version:** 0.1.0

## What is inside

- `tts_lf_service.py` — service entry point: `--engines`, `--selftest --engine gpt-sovits`, `--endpoint ipc:tts` (resident LingoFuse server).
- `src/ttslf/` — configuration, engine registry, LingoFuse transport, protocol helpers, and the single worker adapter `workers/gptsovits.py`.
- `engines/CosyVoice/, engines/GPT-SoVITS/` — vendored upstream engine source that actually runs (no network clone at runtime).
- `config/service.json` — single engine `gpt-sovits`; `config/models.json` — runtime and optional model groups with byte sizes and SHA256.
- `requirements/engine-gpt-sovits-py311.txt` — pinned worker packages (PyTorch wheels are installed separately, see `docs/DEPENDENCIES.md`).
- `scripts/download_models.py`, `download_models.py` — standard-library model downloader / verifier for ModelScope `PassByYou888/tts-lf-gpt-sovits`.
- `clients/pascal/` — Object Pascal client library for the `TTS` app (the native Pascal client for this project).
- `demos/pascal/_1526_ZTTS_GPT-SoVITS_CLI/` — Pascal CLI demo (`_1526_ZTTS_GPT-SoVITS_CLI.exe --auto`, 10 checks).
- `docs/` — API reference, build and run guide, dependency/CPU-GPU guide, model guide, demo overview.
- `vendor/lingofuse/` — vendored LingoFuse Python binding used by the control process.

## Quick start (Windows x64)

```powershell
git clone https://github.com/PassByYou888/zTTS-GPT-SoVITS.git
cd zTTS-GPT-SoVITS
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')

# 1. Models (17 files, about 1.8 GB) from ModelScope PassByYou888/tts-lf-gpt-sovits
python scripts\download_models.py --hash
python scripts\download_models.py --check --hash

# 2. Worker virtual environment (Python 3.11) + pinned packages
<Python311>\python.exe -m venv "%TTS_LAB_ROOT%\envs\gptsovits"
& "%TTS_LAB_ROOT%\envs/gptsovits/Scripts/python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs/gptsovits/Scripts/python.exe" -m pip install -r requirements/engine-gpt-sovits-py311.txt

# 3. Service self test
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine gpt-sovits --text "Hello, this is the zTTS-GPT-SoVITS single-backend speech service self-test."

# 4. LingoFuse native DLLs + Pascal CLI demo (FPC 3.2.2)
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
$env:TTS_LF_PYTHON = '<Python310+>\python.exe'
.\demos\pascal\Binary\_1526_ZTTS_GPT-SoVITS_CLI.exe --auto
```

`--auto` starts the service, runs 10 checks (service ready, connect, `tts.info`, `tts.list_engines`, `tts.list_voices`, synthesis + RIFF/WAVE validation, unknown-engine error, empty-text error, worker ready, stop) and exits 0 on `10/10 PASS`. Results land in `demos\pascal\Binary\_1526_ZTTS_GPT-SoVITS_CLI_result.json` and `_run.log`; recorded evidence lives in `source-data/demo/`.

## Engine behaviour over the protocol

- `voice` is the language id for the text: `en` (default), `en`, `ja`, `ko`, `yue` (and `auto` is accepted). The list comes from `tts.list_voices`.
- Zero-shot cloning uses a reference clip and its transcript. By default the worker uses the bundled prompt `engines/CosyVoice/asset/zero_shot_prompt.wav` (`prompt_wav_path` in `config/service.json`) with the default prompt text `希望你以后能够做的比我还好呦。` (`prompt_text`). To clone another voice, pass a local WAV path as `voice` and its transcript as `prompt_text` (optional `prompt_lang`, default `zh`).
- `speed` maps to the upstream `speed_factor` (default 1.0). Other sampling settings are fixed in the adapter (top_k 5, temperature 1.0, text_split_method `cut5`, sample_steps 32, seed 42).
- Output is a 32 kHz, mono, 16-bit PCM WAV.

## Documentation map

- `docs/API.md` — LingoFuse API reference and message examples
- `docs/BUILD_AND_RUN.md` — fresh-machine setup, run commands, Pascal build/run
- `docs/DEPENDENCIES.md` — three Python layers, CPU/GPU notes, troubleshooting
- `docs/MODELS.md` — ModelScope repository, groups, files, SHA256, offline layout
- `docs/DEMOS.md` — demo overview and architecture
- `demos/pascal/README.md` — CLI demo usage and build notes
- `PLATFORM_COMPATIBILITY.md` — verified environments and boundaries
- `THIRD_PARTY_NOTICES.md` — third-party source, weights and runtime licenses
- `llms.txt` — one-page digest for agents

## Verified in this repository

- `tts_lf_service.py --engines` lists exactly one engine, `gpt-sovits`, with `python_ok=true` and `model_ok=true`.
- `tts_lf_service.py --selftest --engine gpt-sovits` returns `"ok": true` and writes a 32000 Hz mono WAV (GPU worker, CUDA-capable Windows x64 machine).
- FPC 3.2.2 compiles the Pascal CLI demo with exit code 0; `_1526_ZTTS_GPT-SoVITS_CLI.exe --auto` reports `10/10 PASS`, exit 0.
- Evidence: `source-data/demo/` (result JSON, run log, selftest JSON, WAV).

## Limits

- Windows x64 only is verified; Linux, macOS, ARM and Delphi are not verified.
- One backend only (`gpt-sovits`); other TTS backends are separate zTTS repositories.
- Model weights, virtual environments and the LingoFuse native DLLs are not stored in Git.

## Lazarus GUI demos (8, distinct showcase themes)

Besides the CLI self-test, this repository ships eight Lazarus + FPC (LCL) native Windows GUI demos under the **SoVITS Character Stage** theme, all using the same LingoFuse `TTS` / `ipc:tts` endpoint:

- `_1630_ZTTS_GPT-SoVITS_Studio` (Character Voice Desk): Single-sentence voice workbench
- `_1631_ZTTS_GPT-SoVITS_Presets` (Persona Cards): Scene preset deck
- `_1632_ZTTS_GPT-SoVITS_Batch` (Roleplay Queue): Batch reading queue
- `_1633_ZTTS_GPT-SoVITS_Voices` (Character Audition): Voice audition room
- `_1634_ZTTS_GPT-SoVITS_Diag` (Character Health): Engine health station
- `_1658_ZTTS_GPT-SoVITS_Duel` (Persona Duel): A/B voice duel
- `_1659_ZTTS_GPT-SoVITS_PhrasePad` (Line Palette): Phrase palette
- `_1660_ZTTS_GPT-SoVITS_Teleprompter` (Character Prompter): Cue prompter

Every form is a real `.lfm` design file paired with `.pas` event/business code (no batch creation of standard controls in code), body text >= 12pt, and purpose plus click path are printed at the top of each window. Each program supports `--auto` and `--shot`. See `demos/pascal/README.md` for click paths, run/build commands and `demos/pascal/LEDGER.md` for the id ledger.

## License

Own code and documentation: Apache-2.0 (`LICENSE`). Engine source keeps its own license (MIT); see `LICENSES/` and `THIRD_PARTY_NOTICES.md`.

## Related

- Upstream engine: https://github.com/bilibili/GPT-SoVITS
- ModelScope models: https://www.modelscope.cn/models/PassByYou888/tts-lf-gpt-sovits
- Multi-engine bundle (unchanged): https://github.com/PassByYou888/TTS-LF (mirror: https://gitee.com/passbyyou888/TTS-LF)
- Repository: https://github.com/PassByYou888/zTTS-GPT-SoVITS (mirror: https://gitee.com/passbyyou888/zTTS-GPT-SoVITS)

---

## Dependencies

- This repository is a standalone project and declares no mandatory dependency on other repositories in the family; toolchains, third-party components, models and other build/runtime requirements are described in the corresponding sections above.

---

## Technology Systems

Classified by source files:

- Audio Codec & Speech (S16)
- Cross-Language RPC & Distributed Systems (S07)
- AI (S17)

---

## Code Statistics

- Code lines (non-empty, non-comment): 66,106
- Physical lines: 83,222
- Code files: 263
- Language breakdown: Python 59,514 (90.0%); Pascal 5,583 (8.4%); Shell/Bat/PS 1,009 (1.5%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 946,137 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 18,922,740 input tokens, about 7,569,096 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥375 ($52.77)
- Claude (Claude Sonnet 5.5/5.6): about ¥806 ($113.54)
- GPT (GPT-6.2 Sol): about ¥806 ($113.54)

---

## About the author

**Lao Zhang (QQ: 600585)** — independent developer (PassByYou888), maintaining the Z-family open-source projects. Projects and feedback: <https://github.com/PassByYou888>.

<!-- ZMODELS:START -->
## Available Models (ModelScope PassByYou888)

The local models used by this project are hosted by [PassByYou888](https://www.modelscope.cn/organization/PassByYou888) on ModelScope (3 applicable models). See [MODELS.md](MODELS.md) for each model's role in this project, upstream origin, license and download command. Web archive: [zpascal.net/models.html](https://zpascal.net/models.html).

Applicable models: `moss-tts-nano-100m`, `vibevoice-1.5b`, `moss-ttsd-v0.5`
<!-- ZMODELS:END -->
