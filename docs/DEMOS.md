# Demos Overview (1526)

This repository ships one Pascal CLI self-test `1526`. It synthesizes speech through LingoFuse App `TTS` (endpoint `ipc:tts`), plus eight Lazarus + FPC (LCL) desktop GUI demos in the 1600 series (5 core workbenches + 3 showcase roles); all programs exercise the shipped Pascal client units end to end through LingoFuse App `TTS` (endpoint `ipc:tts`).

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

## Lazarus + FPC native GUI demos (8, distinct showcase themes)

Besides the CLI self-test, this repository ships eight standalone Lazarus / FPC (LCL) desktop GUI demos built around the **SoVITS Character Stage** theme.

- All eight share one LingoFuse `TTS` / `ipc:tts` endpoint, `TTSGui.Core.pas`, and the same `.lfm` + `.pas` development route, while each has its own palette, gradient header artwork, layout and workflow: 5 core workbenches (Studio / Presets / Batch / Voices / Diag) plus 3 showcase roles for this repository (Duel, PhrasePad, Teleprompter).
- Every form is a complete `.lfm` design file paired with a `.pas` unit holding only event handlers and business logic; `.lfm` and `.pas` are text-edited, then compiled, run, screenshotted and refined without an IDE designer and without batch-creating standard controls at runtime.
- Body text is >= 12pt; each window states brand, purpose and click path at the top; user-visible paths show file names only.
- Sources and Lazarus projects live under `demos\pascal\_<id>_...\`; executables are built into `demos\pascal\Binary\`. Each supports `--auto` (writes `_result.json` / `_run.log`) and `--shot` (`_screen.png`).

- **`_1630_ZTTS_GPT-SoVITS_Studio`** — Character Voice Desk / 角色语音工坊: Single-sentence voice workbench Click path: edit text -> pick voice/speed -> [Synthesize & Play] -> [Play] / [Open Folder]. Auto: --auto synthesizes the first sample and writes result/log/screenshot.
- **`_1631_ZTTS_GPT-SoVITS_Presets`** — Persona Cards / 人设场景卡: Scene preset deck Click path: pick preset -> edit copy -> pick voice/speed -> [Generate Local Dub] -> [Play Last] / [Open Folder]. Auto: --auto loads the first scene and generates it.
- **`_1632_ZTTS_GPT-SoVITS_Batch`** — Roleplay Queue / 多角色对白队列: Batch reading queue Click path: one line per item -> pick voice/speed -> [Start Batch Synthesis] -> queue/log -> [Play Last] / [Open Folder]. Auto: --auto runs the built-in queue.
- **`_1633_ZTTS_GPT-SoVITS_Voices`** — Character Audition / 角色试音间: Voice audition room Click path: pick voice -> edit audition sample -> [Preview Selected Voice] -> [Play Last] / [Open Folder]. Auto: --auto auditions the default voice.
- **`_1634_ZTTS_GPT-SoVITS_Diag`** — Character Health / 角色引擎体检: Engine health station Click path: [Run All Checks] -> inspect PASS/FAIL and service info -> optional [Ping]. Auto: --auto runs all 8 checks and screenshots the report.
- **`_1658_ZTTS_GPT-SoVITS_Duel`** — Persona Duel / 角色声线对决: A/B voice duel Click path: pick voice A and B -> edit the shared line -> [Start A/B Duel] -> [Play A] / [Play B]. Auto: --auto runs both sides A then B.
- **`_1659_ZTTS_GPT-SoVITS_PhrasePad`** — Line Palette / 角色台词板: Phrase palette Click path: click phrase tiles -> edit paragraph -> pick voice/speed -> [Synthesize Paragraph] -> play. Auto: --auto joins two phrases and synthesizes them.
- **`_1660_ZTTS_GPT-SoVITS_Teleprompter`** — Character Prompter / 角色提词器: Cue prompter Click path: edit the large prompt -> pick voice/speed -> [Cue & Synthesize] -> [Play Result]. Auto: --auto loads the sample cue and synthesizes it.
