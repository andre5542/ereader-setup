# AI audiobooks with Kokoro

[storyteller-kokoro](https://github.com/andre5542/storyteller-kokoro) turns an EPUB into an audiobook with Kokoro, an AI voice model. Use your own books, without DRM. Its README has the setup.

It can do all the work: it finds the books on Storyteller that have no audio, narrates them, uploads the audiobooks, and starts the alignment.

## Narrate one book by hand

First narrate one chapter, so you can judge the voice:

```bash
.venv/bin/python build.py book.epub --only 1 --voice af_heart
.venv/bin/python build.py book.epub --voice af_heart
```

Then add the audiobook to Storyteller:

1. Add the EPUB and the `.m4b` file as one book.
2. Open the book and choose `Create readaloud`.
3. In the web reader, make sure that the highlighted text follows the audio.

The setup installs the CPU version of PyTorch. If you have a GPU, install a version for it instead.

## Voices

The grades come from the [model's voice list](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md).

| Voice | Accent | Grade |
|---|---|---|
| `af_heart` | American, female | A |
| `af_bella` | American, female | A- |
| `af_nicole` | American, female | B- |
| `am_michael`, `am_fenrir`, `am_puck` | American, male | C+ |
| `bf_emma` | British, female | B- |
| `bm_george`, `bm_fable` | British, male | C |
| `ff_siwis` | French, female | B- |

`ff_siwis` is the only French voice. For French books, compare it with a paid service such as ElevenLabs before you narrate many.
