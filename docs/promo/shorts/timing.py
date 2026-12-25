"""When each word of a passage is said: python timing.py <recording.mp3> <from> <to> "<Arabic line>" ...

Give it exactly the lines recited between the two times (seconds). It lines the
known text up with the sound, so unlike a transcription it cannot drop or invent
a word, and it hears a word that starts after a pause. Prints each line's
`words` for shorts.json, with a confidence per word, and writes timing.png, the
spectrogram: check that each line starts where the sound does, and look twice at
any word marked `?`. Re-run a doubtful line on its own, with a window that starts
and ends in a pause (HF_HUB_OFFLINE=1 once the model is downloaded, or it can stall).

Needs torch, torchaudio and transformers (pip, in a venv; 1.2 GB model) and ffmpeg.
"""
import re
import subprocess
import sys
import unicodedata

import numpy as np
import torch
import torchaudio.functional as F
from transformers import Wav2Vec2ForCTC, Wav2Vec2Processor

MODEL = "jonatasgrosman/wav2vec2-large-xlsr-53-arabic"
mp3, a, b, lines = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), sys.argv[4:]
cut = ["-ss", str(a), "-t", str(b - a), "-i", mp3]
pcm = subprocess.run(["ffmpeg", "-v", "error", *cut, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"],
                     capture_output=True, check=True).stdout
subprocess.run(["ffmpeg", "-v", "error", "-y", *cut, "-lavfi", "showspectrumpic=s=1500x500:stop=4000", "timing.png"], check=True)

processor, model = Wav2Vec2Processor.from_pretrained(MODEL), Wav2Vec2ForCTC.from_pretrained(MODEL).eval()
vocab = processor.tokenizer.get_vocab()


def letters(word):
    """The word's bare letters, as the model spells them."""
    w = unicodedata.normalize("NFC", word).replace("\u0670", "ا").replace("ی", "ي").replace("ک", "ك").replace("ہ", "ه")
    w = re.sub("[^\u0621-\u063a\u0641-\u064a]", "", w)
    return [vocab[c] for c in w if c in vocab]


words = [letters(w) for l in lines for w in l.split()]
audio = np.frombuffer(pcm, np.int16).astype(np.float32) / 32768
inputs = processor(audio, sampling_rate=16000, return_tensors="pt")
with torch.no_grad():
    logp = model(inputs.input_values).logits.log_softmax(-1)
path, scores = F.forced_align(logp, torch.tensor([sum(words, [])]), blank=processor.tokenizer.pad_token_id)
spans = F.merge_tokens(path[0], scores[0].exp(), blank=processor.tokenizer.pad_token_id)
step, spans, left = (b - a) / logp.shape[1], iter(spans), iter(words)
for l in lines:
    times, notes = [], []
    for w in l.split():
        said = [next(spans) for _ in next(left)]
        start, end = a + said[0].start * step, a + said[-1].end * step
        sure = sum(x.score for x in said) / len(said) > .5
        times.append(round(start, 2))
        notes.append(f"{w} {start:.2f}-{end:.2f}{'' if sure else ' ?'}")
    print(l, "\n  ", times, "\n  ", " | ".join(notes))
