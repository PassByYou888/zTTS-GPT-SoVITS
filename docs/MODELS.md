# Model Repository and Download Guide

## 1. Where the models come from

Model weights are **not** in the Git repository. They are downloaded from the author's dedicated ModelScope repository:

- ModelScope repository: https://www.modelscope.cn/models/PassByYou888/tts-lf-gpt-sovits
- File URL template: `https://www.modelscope.cn/models/PassByYou888/tts-lf-gpt-sovits/resolve/master/<file path>`
- Repository total: 3 groups, 17 runtime files, about 1.8 GB
- Upstream source: https://github.com/bilibili/GPT-SoVITS ; license: MIT

## 2. Model groups in `config/models.json`

### Runtime groups (required)

- ``gpt-sovits` — 10 files, 1.2 GB, dest `models/gpt-sovits`, ModelScope `PassByYou888/tts-lf-gpt-sovits`
- `g2pw-model` — 7 files, 607.8 MB, dest `repos/GPT-SoVITS/GPT_SoVITS/text/G2PWModel`, ModelScope `PassByYou888/tts-lf-gpt-sovits``

### Optional groups (not required by the default configuration)

- `gpt-sovits-variants` — 18 files, 5.2 GB, prefix `(root)`

- Optional groups are never downloaded by the default command; add `--group <name>` to fetch one. `models.json` remains the single source of truth for their titles, file lists and SHA256 values.

Runtime groups: `gpt-sovits` (10 files, about 1.2 GB: v2 final pretrained weights, offline BERT/HuBERT, tokenizer assets) and `g2pw-model` (7 files, about 0.6 GB: Chinese polyphone G2PW models, unpacked to `repos/GPT-SoVITS/GPT_SoVITS/text/G2PWModel`). The optional group `gpt-sovits-variants` (18 files, about 5.2 GB) mirrors other official pretrained variants for comparison and is never downloaded by default.

Prompt audio: `engines/CosyVoice/asset/zero_shot_prompt.wav` ships inside the repository (it is the default cloning reference used by `config/service.json`); no `repos/CosyVoice` download is needed.

## 3. Files in the runtime groups

### `gpt-sovits` — GPT-SoVITS v2 pretrained weights (includes chinese-roberta-wwm-ext-large for Chinese BERT)

Group total: 10 files, 1.2 GB.

- `chinese-hubert-base/config.json` — 1449 bytes, SHA256 `c3e5060a1277e0f078cc6be9da4528a605dba6ece93018981fe2c820e5c7b103`
- `chinese-hubert-base/preprocessor_config.json` — 212 bytes, SHA256 `dcd684124d06722947939d41ea6ae58dbf10968c60a11a29f23ddc602c64a29b`
- `chinese-hubert-base/pytorch_model.bin` — 188811417 bytes, SHA256 `24164f129c66499d1346e2aa55f183250c223161ec2770c0da3d3b08cf432d3c`
- `chinese-roberta-wwm-ext-large/config.json` — 963 bytes, SHA256 `3d57de2fd7e80d0e5c8ff194f0bbb6baa10df7e43fc262a0cc71298a78b0a3e5`
- `chinese-roberta-wwm-ext-large/pytorch_model.bin` — 651225145 bytes, SHA256 `e53a693acc59ace251d143d068096ae0d7b79e4b1b503fa84c9dcf576448c1d8`
- `chinese-roberta-wwm-ext-large/tokenizer.json` — 268962 bytes, SHA256 `173796956820ea27bd14f76bf28162607ff4254807e2948253eb5b46f5bb643b`
- `gsv-v2final-pretrained/s1bert25hz-5kh-longer-epoch=12-step=369668.ckpt` — 155315150 bytes, SHA256 `732f94e63b148066e24c7f9d2637f3374083e637635f07fbdb695dee20ddbe1f`
- `gsv-v2final-pretrained/s2D2333k.pth` — 93534164 bytes, SHA256 `8ae7fe8dd8c8f2e718de359e00edac88b0c71ab2fd10b07ad4cc45070eb8a836`
- `gsv-v2final-pretrained/s2G2333k.pth` — 106035259 bytes, SHA256 `924fdccaa3c574bf139c25c9759aa1ed3b3f99e19a7c529ee996c2bc17663695`
- `sv/pretrained_eres2netv2w24s4ep4.ckpt` — 107528697 bytes, SHA256 `4f5a0bf73c61eb41b174e1bb54e7ee3c83233892be8e0af1f187024e8e581a35`

### `g2pw-model` — G2PWModel Chinese grapheme-to-phoneme front-end for GPT-SoVITS

Group total: 7 files, 607.8 MB.

- `bopomofo_to_pinyin_wo_tune_dict.json` — 7739 bytes, SHA256 `0fe90e26be7653023772b3ad2d08952961bbf295fb39ba685c7172d3d9769f52`
- `char_bopomofo_dict.json` — 1851143 bytes, SHA256 `4832fb6a553a9c5ee0c18b5cb698ce0acc312f324ee77ee61c340266d228184d`
- `config.py` — 347 bytes, SHA256 `b6154e494355d14a8d2c8a38d07720f77b34479e26aab21a5f63495ae904da76`
- `g2pW.onnx` — 635212732 bytes, SHA256 `2eb3c71fd95117b2e1abef8d2d0cd78aae894bbe7f0fac105ddc9c32ce63cbd0`
- `MONOPHONIC_CHARS.txt` — 120744 bytes, SHA256 `fe7ed53098648441a94f414ed5fd3395789d1dceb98dc1e584489c2d43036b69`
- `POLYPHONIC_CHARS.txt` — 102444 bytes, SHA256 `cc7e5a3eb377e3289af5e3a6be7505ac11a0d21422f80cfbf161059798f8671b`
- `version` — 5 bytes, SHA256 `cf063c2ce8ac1403d4dca358f0568dfd32684e7a4412e24bc6e7cd1a7cd0cefb`


## 4. Download and verify

```powershell
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')

# Download all groups listed in config/models.json
python scripts\download_models.py --hash

# Check local completeness only (size + SHA256)
python scripts\download_models.py --check --hash

# Only the runtime groups, or one group
python scripts\download_models.py --hash --runtime-only
python scripts\download_models.py --hash --group gpt-sovits
```

- Files are written as `<name>.part` and renamed after the size check; interrupted downloads resume when the server supports Range.
- `--hash` verifies SHA256 and removes/re-downloads abnormal files.
- Point an existing data root: `python scripts\download_models.py --dest <data-root> --check --hash`.

## 5. How the service references the models

Engine `gpt-sovits` in `config/service.json`:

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

If you move the models, update `TTS_LAB_ROOT` (or those paths) and run `python -X utf8 tts_lf_service.py --engines` to confirm `model_ok=true`.

## 6. Licenses

- `engines/GPT-SoVITS/` source: MIT (`LICENSES/GPT-SoVITS-MIT.txt`); upstream RVC-Boss/GPT-SoVITS (also mirrored as bilibili/GPT-SoVITS).
- Weights: GPT-SoVITS v2 final pretrained bundle (MIT), offline `chinese-roberta-wwm-ext-large` (Apache-2.0) and `chinese-hubert-base`; G2PW polyphone models from the upstream PaddleSpeech/pypinyin-g2pW line (Apache-2.0 label). Verify each upstream model card before redistribution.
- Prompt audio in `engines/CosyVoice/asset/zero_shot_prompt.wav`: from FunAudioLLM/CosyVoice (Apache-2.0, `LICENSES/CosyVoice-Apache-2.0.txt`).
