# Demos Overview (1526)

This repository ships one Pascal CLI self-test `1526`. It synthesizes speech through LingoFuse App `TTS` (endpoint `ipc:tts`), plus five Lazarus + FPC (LCL) desktop GUI demos in the 1600 series; all programs exercise the shipped Pascal client units end to end through LingoFuse App `TTS` (endpoint `ipc:tts`).

## Architecture

```mermaid
flowchart LR
  P["Pascal CLI 1526 (_1526_ZTTS_GPT-SoVITS_CLI.exe)"] -->|"LingoFuse ipc:tts"| S["tts_lf_service.py (App TTS, ipc:tts)"]
  S --> W["worker gptsovits.py"]
  W --> M["engines/CosyVoice/, engines/GPT-SoVITS/ + local models"]
  M --> O["32000 Hz mono WAV + result JSON / run log"]
```

## 1. Pascal CLI demo (1526)

- Source: `demos/pascal/_1526_ZTTS_GPT-SoVITS_CLI/ztTTS_GPT-SoVITS_demo_cli.lpr`
- Executable: `demos/pascal/Binary/_1526_ZTTS_GPT-SoVITS_CLI.exe` (build first; the four LingoFuse DLLs must sit beside it)
- Purpose: verify the Pascal client units and the service with 10 checks; starts the service, synthesizes a WAV, validates the RIFF/WAVE header, and stops the service.
- Commands:

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python310+>\python.exe'
.\demos\pascal\Binary\_1526_ZTTS_GPT-SoVITS_CLI.exe --auto
.\demos\pascal\Binary\_1526_ZTTS_GPT-SoVITS_CLI.exe --synth --engine=gpt-sovits --text="Hello, this is the Pascal-to-LingoFuse synthesis test for the zTTS-GPT-SoVITS single-backend speech service."
```

- Verified: `RESULT: 10/10 PASS`, exit 0. Exact timings are recorded in `source-data/demo/_1526_ZTTS_GPT-SoVITS_CLI_result.json` and `_run.log`.
- Detailed guide: `demos/pascal/README.md`.

## Evidence

The CLI evidence is the result JSON, run log and synthesized WAV under `source-data/demo/`. Each GUI demo also supports `--auto --shot`, which writes `_result.json`, `_run.log` into `demos/pascal/Binary/` and a real window screenshot `_screen.png` into its project folder. See `demos/pascal/README.md` for click paths and `demos/pascal/LEDGER.md` for ids.
