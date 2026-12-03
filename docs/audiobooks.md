# AI audiobooks with Kokoro

[audiblez](https://github.com/santinic/audiblez) turns an EPUB into a
chaptered `.m4b` with the Kokoro-82M voice model. Use your own DRM-free books.

## Install (Arch)

```bash
sudo pacman -S --needed ffmpeg espeak-ng uv
uv tool install --python 3.12 audiblez
```

audiblez 0.4.9 needs a Python version below 3.13. Without `ffmpeg` you get chapter WAV files but no `.m4b`.

## Make a book

```bash
audiblez book.epub -v af_heart -o out/            # CPU
audiblez book.epub -v af_heart -o out/ --cuda     # with CUDA
audiblez book.epub -v af_heart -o out/ --pick     # choose chapters
```

`--speed` (`-s`) accepts 0.5 to 2.0. Start with `--pick` and one short chapter
to judge the voice.

`--cuda` needs a GPU with CUDA support. Check that PyTorch sees it:

```bash
~/.local/share/uv/tools/audiblez/bin/python -c \
  "import torch; print(torch.cuda.is_available())"
```

## Voices

Names start with the language and gender: `af_` is American female, `am_`
American male, `bf_`/`bm_` British, `ff_` French female. Grades are from the
[model's voice list](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md).

| Voice | Accent | Grade |
|---|---|---|
| `af_heart` | American | A |
| `af_bella` | American | A- |
| `af_nicole` | American | B- |
| `am_michael`, `am_fenrir`, `am_puck` | American, male | C+ |
| `bf_emma` | British | B- |
| `bm_george`, `bm_fable` | British, male | C |
| `ff_siwis` | French (the only one) | B- |

For French, compare a paid service (such as ElevenLabs) before settling on
Kokoro.

## Add it to Storyteller

1. Add the original EPUB and the `.m4b` as one book.
2. Open the book and choose **Create readaloud**.
3. Check in the web reader that highlighting follows the audio.

## Automation

[storyteller-kokoro](https://github.com/andre5542/storyteller-kokoro) picks books
from Storyteller that have no audio, narrates them with Kokoro, uploads the
`.m4b` and starts alignment. Its README has the usage.
