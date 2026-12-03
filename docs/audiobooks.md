# AI audiobooks with Kokoro

The Kokoro-82M voice model turns an EPUB into a chaptered `.m4b`. Use your own DRM-free books.

## Install and run

Use [storyteller-kokoro](https://github.com/andre5542/storyteller-kokoro). It
runs Kokoro directly, so there is nothing else to install. Its README has the
setup (`setup.sh`, credentials file) and usage.

To narrate one EPUB by hand:

```bash
.venv/bin/python build.py book.epub --voice af_heart            # whole book
.venv/bin/python build.py book.epub --only 1 --voice af_heart   # one chapter, to judge the voice
```

Without `ffmpeg` you get chapter tracks but no `.m4b`. For a GPU, install a
CUDA build of PyTorch instead of the CPU one in `setup.sh`.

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

storyteller-kokoro also does the whole loop: it picks books from Storyteller
that have no audio, narrates them, uploads the `.m4b` and starts alignment.
