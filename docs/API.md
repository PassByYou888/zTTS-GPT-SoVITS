# zTTS-GPT-SoVITS API Reference

The service identity on LingoFuse is fixed: App name `TTS`, default endpoint `ipc:tts`, protocol version 1. All APIs use LingoFuse Call with JSON object requests and responses. The Pascal side corresponds to `clients/pascal/TTS.Client.pas` and `TTS.Protocol.pas`.

## Common envelope

- Success: `{"ok":true,"data":{...}}`
- Failure: `{"ok":false,"error":{"code":"...","message":"..."}}`
- Common error codes: `UNKNOWN_ENGINE`, `TEXT_EMPTY`, `BAD_REQUEST`, `ENGINE_DISABLED`, `WORKER_FAILED`.

## tts.info

- Request: `data:{}`
- Response: `service` (`zTTS-GPT-SoVITS`), `version`, `protocol`, `app` (`TTS`), `default_engine` (`gpt-sovits`), `engines_total` (1), `engines_ready`, `uptime_s`, `synth_count`, `fail_count`, `out_dir`, `python`.

## tts.health

- Request: `data:{}`
- Response: all `tts.info` fields plus an `engines` detail list.

## tts.list_engines

- Response: `{"default":"gpt-sovits","engines":[{"id":"gpt-sovits","title":"GPT-SoVITS v2 (RVC-Boss / bilibili, few-shot cloning)","upstream":"https://github.com/bilibili/GPT-SoVITS","license":"MIT","languages":[...],"device":"cuda","enabled":true,"python_ok":true,"model_ok":true,"running":false,"status":"stopped|ready|...","default_voice":"en","voice_count":5,"notes":"..."}]}`.

## tts.list_voices

- Request: `data:{"engine":"gpt-sovits"}` (omitting `engine` selects the default engine).
- Response: `{"engine":"gpt-sovits","default":"en","count":5,"voices":[{"id":"zh","name":"..."}, {"id":"en","name":"..."}, {"id":"ja","name":"..."}, {"id":"yue","name":"..."}, ...]}`

## tts.synthesize

- Request: `data:{"text":"...","engine":"gpt-sovits","voice":"","speed":1.0,"out":"optional absolute WAV path"}`
- `text` must be non-empty (max 2000 chars per call by default); `engine` defaults to `gpt-sovits`.
- `voice`: text language id `en` (default) / `zh` / `ja` / `ko` / `yue`, or a local WAV path for zero-shot cloning with `prompt_text`; `speed` maps to `speed_factor`; optional `prompt_lang` (default `zh`).
- Response: `{"ok":true,"engine":"gpt-sovits","voice":"...","audio_path":"...wav","sample_rate":32000,"duration_s":...,"channels":1,"synth_s":...,"rtf":...,"file_bytes":...,"text_chars":...,"wall_ms":...}`
- Audio format: mono 16-bit PCM WAV at 32000 Hz (native sample rate).

## tts.ping / tts.bye / tts.shutdown

- `tts.ping`: liveness check.
- `tts.bye`: caller leave registration; does not stop the service.
- `tts.shutdown`: asks the service process to exit (the Pascal `--auto` demo calls it at the end).

## LingoFuse message examples

```json
{"v":1,"seq":7,"data":{"text":"Hello, this is the Pascal-to-LingoFuse synthesis test for the zTTS-GPT-SoVITS single-backend speech service.","engine":"gpt-sovits","voice":"","speed":1.0}}
```

```json
{"ok":true,"data":{"audio_path":"<data-root>/out/pascal_gpt-sovits_demo.wav","engine":"gpt-sovits","voice":"zh","sample_rate":32000,"duration_s":4.2,"channels":1,"synth_s":3.1,"rtf":0.7,"file_bytes":134000,"text_chars":36,"wall_ms":3100.0}}
```

## Engine configuration (`config/service.json`)

```json
{
  "engines": {
    "gpt-sovits": {
      "title": "GPT-SoVITS v2 (RVC-Boss / bilibili, few-shot cloning)",
      "upstream": "https://github.com/bilibili/GPT-SoVITS",
      "license": "MIT",
      "adapter": "gptsovits",
      "enabled": true,
      "python": "${TTS_LAB_ROOT}/envs/gptsovits/Scripts/python.exe",
      "repo_dir": "${TTS_LAB_ROOT}/repos/GPT-SoVITS",
      "model_dir": "${TTS_LAB_ROOT}/models/gpt-sovits",
      "required_files": [
        "gsv-v2final-pretrained/s1bert25hz-5kh-longer-epoch=12-step=369668.ckpt",
        "gsv-v2final-pretrained/s2G2333k.pth",
        "gsv-v2final-pretrained/s2D2333k.pth"
      ],
      "languages": [
        "zh",
        "en",
        "ja",
        "ko",
        "yue"
      ],
      "notes": "Standalone deployment passed service selftest and LingoFuse integration test (2026-12-22)",
      "device": "cuda",
      "is_half": true,
      "default_voice": "en",
      "voices": [
        {
          "id": "zh",
          "name": "Chinese"
        },
        {
          "id": "en",
          "name": "English"
        },
        {
          "id": "ja",
          "name": "Japanese"
        },
        {
          "id": "yue",
          "name": "Cantonese"
        },
        {
          "id": "ko",
          "name": "Korean"
        }
      ],
      "call_timeout_s": 600,
      "prompt_wav_path": "${REPO_ROOT}/engines/CosyVoice/asset/zero_shot_prompt.wav",
      "prompt_text": "希望你以后能够做的比我还好呦。"
    }
  }
}
```

Cloning defaults (from `config/service.json`): `prompt_wav_path` = `${REPO_ROOT}/engines/CosyVoice/asset/zero_shot_prompt.wav`, `prompt_text` = `希望你以后能够做的比我还好呦。`. Pass another WAV path as `voice` plus `prompt_text` to clone a different voice.
