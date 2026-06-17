# ============================================================
# Mental Health Monitoring App
# Module: Transcriber
# Description: Converts recorded voice answers to text
# using OpenAI Whisper (open source, runs fully offline).
# Transcribed text is later used for sentiment analysis.

import whisper
import os
import warnings

warnings.filterwarnings("ignore")

# Load whisper model

def load_whisper_model(size: str = "base"):
    """
    Loads the Whisper model into memory.
    Call this once at app startup to avoid reloading.

    Parameters:
    - size: model size (tiny/base/small/medium/large)

    Returns:
    - loaded whisper model
    """
    print(f"[Transcriber] Loading Whisper '{size}' model...")
    model = whisper.load_model(size)
    print(f"[Transcriber] Whisper model loaded successfully!")
    return model

# /single file transcriber
def transcribe_audio(model, filepath: str) -> dict:

    if not os.path.exists(filepath):
        print(f"[Transcriber] Error: File not found - {filepath}")
        return{
            "filepath": filepath,
            "text":     "",
            "language": "unknown",
            "success":  False,
            "error": "File not found"
        }
    
    try:
        print(f"[Transcriber]Transcribing: {filepath}")

        result = model.transcribe(
            filepath,
            language="en",
            fp16=False,
            verbose=False
        )

        transcribed_text =result["text"].strip()
        detected_language = result.get("language", "en")

        print(f"[Transcriber] Text: {transcribed_text}")

        return {
            "filepath": filepath,
            "text":     transcribed_text,
            "language": detected_language,
            "success":  True
        }
    
    except Exception as e:
        print(f"[Transcriber] Error during transcription: {str(e)}")
        return {
            "filepath": filepath,
            "text":     "",
            "language": "unknown",
            "success":  False,
            "error":    str(e)
        }
    
def transcribe_all_recordings(model, recordings: list) -> list:
    transcriptions = []

    print("\n[Transcriber] Starting batch transcription...")

    for recording in recordings:
        qid = recording.get("question_id","unknown")
        filepath= recording.get("filepath","")
        silent = recording.get("is_silent", False)


        if silent:
            print(f"[Transcriber] Skipping Q{qid} - silent recording")
            transcriptions.append({
                "question_id": qid,
                "filepath":    filepath,
                "text":        "",
                "language":    "unknown",
                "success":     False,
                "skipped":     True,
                "reason":      "Silent recording"
            })
            continue

        result = transcribe_audio(model, filepath)
        result["question_id"] = qid
        result["skipped"] = False
        transcriptions.append(result)

    print(f"[Transcriber] Transcription complete!")
    print(f"[Transcriber] Successful: {sum(1 for t in transcriptions if t['success'])}")
    print(f"[Transcriber] Skipped   : {sum(1 for t in transcriptions if t.get('skipped'))}")

    return transcriptions

def get_combined_text(transcriptions: list) -> str:
    """
    Combines all transcribed answers into one block of text.
    This combined text is passed to VADER and HuggingFace
    for overall sentiment and emotion analysis.
    """
    all_text = " ".join([
        t["text"] for t in transcriptions
        if t.get("success") and t["text"].strip()
    ])

    return all_text.strip()

#---------Test Runner ------------------------------------------

if __name__ == "__main__":
    import os

    test_file = "recordings/answer_Q01.wav"

    if not os.path.exists(test_file):
        print("[Transcriber] No recording found.")
        print("[Transcriber] Please run recorder.py first to create a recording.")
    else:
        model = load_whisper_model("base")

        sample_recordings =[
            {
                "question_id": "Q01",
                "filepath":    test_file,
                "is_silent":   False
            }
        ]

        results = transcribe_all_recordings(model, sample_recordings)
        combined = get_combined_text(results)

        print("\n===== TRANSCRIPTION SUMMARY =====")
        for r in results:
            print(f"Question : {r['question_id']}")
            print(f"Text     : {r['text']}")
            print(f"Success  : {r['success']}")
        print(f"\nCombined Text: {combined}")
        print("==================================")
