"""Word start times for a passage: python timing.py <recording.mp3> <from> <to>

Needs faster-whisper (pip, in a venv) and ffmpeg. Whisper's times are a first
guess: it places words late after a pause, so check each line's start against
the spectrogram this also writes (timing.png), and re-run on single phrases.
"""
import subprocess
import sys

import numpy as np
from faster_whisper import WhisperModel

mp3, a, b = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
cut = ["-ss", str(a), "-t", str(b - a), "-i", mp3]
pcm = subprocess.run(["ffmpeg", "-v", "error", *cut, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"],
                     capture_output=True, check=True).stdout
subprocess.run(["ffmpeg", "-v", "error", "-y", *cut, "-lavfi", "showspectrumpic=s=1500x500:stop=4000", "timing.png"], check=True)
audio = np.frombuffer(pcm, np.int16).astype(np.float32) / 32768
segments, _ = WhisperModel("small", device="cpu", compute_type="int8").transcribe(
    audio, language="ar", word_timestamps=True, condition_on_previous_text=False)
for s in segments:
    for w in s.words:
        print(f"{w.start + a:8.2f}  {w.word.strip()}")
