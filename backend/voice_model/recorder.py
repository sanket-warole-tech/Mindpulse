# ============================================================
# Mental Health Monitoring App
# Module: Voice Recorder
# Description: Captures real-time audio from the user's
# microphone and saves it as a .wav file for further
# analysis. Recording stops when user presses Enter.
# Author: Sanket
# ============================================================

import sounddevice as sd
import scipy.io.wavfile as wav
import numpy as np
import os
import threading

# ── Configuration ─────────────────────────────────────────────

SAMPLE_RATE    = 16000          # 16kHz - optimal for Whisper
CHANNELS       = 1              # Mono audio
RECORDINGS_DIR = "recordings"   # Folder to save audio files


# ── Setup Recordings Folder ───────────────────────────────────

def setup_recordings_folder():
    if not os.path.exists(RECORDINGS_DIR):
        os.makedirs(RECORDINGS_DIR)
        print(f"[Recorder] Created folder: {RECORDINGS_DIR}")


# ── Press Enter To Stop Recorder ─────────────────────────────

def record_answer(question_id: str) -> str:
    """
    Records user's spoken answer.
    Recording starts immediately and stops when
    user presses Enter. No time limit.

    Parameters:
    - question_id : unique ID of the question (e.g. 'VQ01')

    Returns:
    - filepath of saved .wav file
    """
    setup_recordings_folder()

    filename   = f"{RECORDINGS_DIR}/answer_{question_id}.wav"
    audio_chunks = []
    stop_event   = threading.Event()

    def callback(indata, frames, time, status):
        if not stop_event.is_set():
            audio_chunks.append(indata.copy())

    print(f"\n[Recorder] Starting recording for {question_id}...")
    print("[Recorder] Press ENTER when you are done speaking...\n")

    # Start recording stream
    stream = sd.InputStream(
        samplerate=SAMPLE_RATE,
        channels=CHANNELS,
        dtype=np.int16,
        callback=callback
    )

    with stream:
        input()   # Wait for Enter key
        stop_event.set()

    # Combine all recorded chunks
    if audio_chunks:
        audio_data = np.concatenate(audio_chunks, axis=0)
        wav.write(filename, SAMPLE_RATE, audio_data)
        duration = len(audio_data) / SAMPLE_RATE
        print(f"[Recorder] Recording saved! Duration: {duration:.1f} seconds")
        print(f"[Recorder] File saved to: {filename}")
    else:
        print("[Recorder] No audio captured!")

    return filename


# ── Silence Detector ──────────────────────────────────────────

def is_silent(filepath: str, threshold: int = 500) -> bool:
    """
    Checks if a recorded audio file is mostly silent.
    """
    if not os.path.exists(filepath):
        return True

    sample_rate, audio_data = wav.read(filepath)
    amplitude = np.abs(audio_data).mean()

    if amplitude < threshold:
        print(f"[Recorder] Warning: Audio appears silent (amplitude: {amplitude:.1f})")
        return True

    print(f"[Recorder] Audio detected (amplitude: {amplitude:.1f})")
    return False


# ── Multi Question Recorder ───────────────────────────────────

def record_all_voice_questions(voice_questions: list) -> list:
    """
    Records answers for all voice questions one by one.
    User presses Enter to stop each recording.
    """
    recordings = []

    print("\n" + "="*50)
    print("     VOICE ANALYSIS SESSION STARTING")
    print("="*50)
    print("You will be asked a few questions.")
    print("Speak clearly into your laptop microphone.")
    print("Press ENTER when you finish each answer.")
    print("="*50)

    for i, question in enumerate(voice_questions):
        qid  = question["id"]
        text = question["text"]

        print(f"\n── Question {i+1} of {len(voice_questions)} ──")
        print(f"📢 {text}")

        filepath = record_answer(qid)
        silent   = is_silent(filepath)

        recordings.append({
            "question_id": qid,
            "filepath":    filepath,
            "is_silent":   silent
        })

        if i < len(voice_questions) - 1:
            print("\n[Recorder] Moving to next question...")
            input("[Recorder] Press ENTER when ready for next question...")

    print("\n[Recorder] All questions recorded successfully!")
    return recordings


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    test_questions = [
        {
            "id":   "VQ01",
            "text": "Can you describe how you have been feeling emotionally over the past few days?"
        }
    ]

    results = record_all_voice_questions(test_questions)

    print("\n===== RECORDING SUMMARY =====")
    for r in results:
        print(f"Question : {r['question_id']}")
        print(f"File     : {r['filepath']}")
        print(f"Silent   : {r['is_silent']}")
    print("==============================")