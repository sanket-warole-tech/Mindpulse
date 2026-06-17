# ============================================================
# Mental Health Monitoring App
# Module: Voice Analyser
# Description: Master module that orchestrates recording,
# transcription, feature extraction and sentiment analysis
# to produce a unified voice-based mental health report.
# ============================================================

import os
import warnings
warnings.filterwarnings("ignore")

from recorder          import record_all_voice_questions
from transcriber       import load_whisper_model, transcribe_all_recordings, get_combined_text
from feature_extractor import extract_all_features

import sys
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'text_model'))
from analyser import analyze_with_vader, analyse_with_huggingface


# ── Voice Questions Bank ──────────────────────────────────────
# These questions are designed to naturally elicit emotional
# speech patterns - longer answers reveal more vocal features

VOICE_QUESTIONS = [
    {
        "id":   "VQ01",
        "text": "Please describe how you have been feeling emotionally over the past few days. Take your time."
    },
    {
        "id":   "VQ02",
        "text": "Talk about something that has been worrying or stressing you recently."
    },
    {
        "id":   "VQ03",
        "text": "How has your energy and motivation been lately? Do you feel like doing things you enjoy?"
    }
]


# ── Individual Recording Analyser ─────────────────────────────

def analyse_single_recording(model, recording: dict) -> dict:
    """
    Analyses a single voice recording completely.
    Combines acoustic features + whisper transcription
    + VADER sentiment for that specific answer.

    Parameters:
    - model     : loaded Whisper model
    - recording : dict from recorder.py

    Returns complete per-question voice analysis.
    """
    filepath   = recording.get("filepath", "")
    qid        = recording.get("question_id", "unknown")
    is_silent  = recording.get("is_silent", False)

    if is_silent or not os.path.exists(filepath):
        return {
            "question_id": qid,
            "success":     False,
            "reason":      "Silent or missing recording"
        }

    # Extract acoustic features
    features = extract_all_features(filepath)

    # Transcribe audio to text
    from transcriber import transcribe_audio
    transcription = transcribe_audio(model, filepath)
    transcription["question_id"] = qid

    # Analyse transcribed text with VADER
    text = transcription.get("text", "")
    vader_result = analyze_with_vader(text) if text.strip() else {
        "sentiment": "Neutral",
        "compound":  0.0
    }

    return {
        "question_id":   qid,
        "transcription": transcription,
        "features":      features,
        "vader":         vader_result,
        "success":       True
    }


# ── Score Calculator ──────────────────────────────────────────

def calculate_voice_scores(analyses: list) -> dict:
    """
    Aggregates individual recording analyses into
    category scores for depression, anxiety, stress and mood.

    Scoring logic:
    - Each vocal indicator flag adds points to its category
    - Negative VADER sentiment adds to overall score
    - Final scores normalized to 0-100 scale
    """
    scores = {
        "depression": 0,
        "anxiety":    0,
        "stress":     0,
        "mood":       0
    }

    valid_count = 0

    for analysis in analyses:
        if not analysis.get("success"):
            continue

        valid_count += 1
        indicators = analysis["features"].get("emotion_indicators", {})
        vader      = analysis.get("vader", {})

        # Add points based on vocal indicators
        if indicators.get("depression_vocal_signs"):
            scores["depression"] += 2

        if indicators.get("anxiety_vocal_signs"):
            scores["anxiety"] += 2

        if indicators.get("stress_vocal_signs"):
            scores["stress"] += 2

        if indicators.get("positive_vocal_signs"):
            scores["mood"] -= 1     # Positive signs reduce mood score

        # VADER compound score contribution
        compound = vader.get("compound", 0.0)
        if compound <= -0.5:
            scores["depression"] += 1
            scores["mood"]       += 2
        elif compound <= -0.05:
            scores["mood"] += 1
        elif compound >= 0.05:
            scores["mood"] -= 1     # Positive sentiment reduces mood score

    # Clamp all scores to minimum 0
    for category in scores:
        scores[category] = max(0, scores[category])

    # Normalize to 0-100
    max_possible = valid_count * 3 if valid_count > 0 else 1
    percentages = {
        cat: round(min((score / max_possible) * 100, 100), 1)
        for cat, score in scores.items()
    }

    return {
        "raw_scores":  scores,
        "percentages": percentages,
        "valid_count": valid_count
    }


# ── Severity Mapper ───────────────────────────────────────────

def map_voice_severity(percentages: dict) -> dict:
    """
    Maps voice score percentages to severity labels
    consistent with text model severity labels.
    """
    severity = {}

    for category, pct in percentages.items():
        if pct <= 25:
            severity[category] = "Minimal" if category != "stress" else "Low"
        elif pct <= 50:
            severity[category] = "Mild" if category != "stress" else "Moderate"
        elif pct <= 75:
            severity[category] = "Moderate" if category != "stress" else "High"
        else:
            severity[category] = "Severe" if category != "stress" else "Very High"

    return severity


# ── Master Voice Analysis Function ───────────────────────────

def run_voice_analysis(use_test_mode: bool = False) -> dict:
    """
    Master function that runs the complete voice
    analysis pipeline end to end.

    Parameters:
    - use_test_mode: if True uses existing recordings
      instead of recording new ones (for testing)

    Returns complete unified voice analysis report.
    """

    print("\n" + "="*50)
    print("      VOICE ANALYSIS MODULE STARTING")
    print("="*50)

    # Step 1: Record or load recordings
    if use_test_mode:
        print("\n[VoiceAnalyser] Running in TEST MODE")
        print("[VoiceAnalyser] Looking for existing recordings...")

        recordings = []
        for q in VOICE_QUESTIONS:
            filepath = f"recordings/answer_{q['id']}.wav"
            exists   = os.path.exists(filepath)
            recordings.append({
                "question_id": q["id"],
                "filepath":    filepath,
                "is_silent":   not exists
            })
            print(f"  {q['id']}: {'Found' if exists else 'Not found'}")
    else:
        recordings = record_all_voice_questions(VOICE_QUESTIONS)

    # Step 2: Load Whisper model
    whisper_model = load_whisper_model("base")

    # Step 3: Analyse each recording
    print("\n[VoiceAnalyser] Analysing recordings...")
    analyses = []
    for recording in recordings:
        result = analyse_single_recording(whisper_model, recording)
        analyses.append(result)

    # Step 4: Get combined transcription text
    transcriptions = [
        {
            "text":    a["transcription"]["text"],
            "success": a["transcription"]["success"]
        }
        for a in analyses if a.get("success")
    ]
    combined_text = get_combined_text(transcriptions)

    # Step 5: Run HuggingFace on combined text
    print("\n[VoiceAnalyser] Running emotion analysis on transcribed text...")
    hf_result = analyse_with_huggingface(combined_text) if combined_text.strip() else {
        "top_emotion": "neutral",
        "confidence":  0
    }

    # Step 6: Calculate voice scores
    voice_scores = calculate_voice_scores(analyses)

    # Step 7: Map to severity
    severity = map_voice_severity(voice_scores["percentages"])

    # Step 8: Build final report
    final_report = {
        "module":          "voice",
        "combined_text":   combined_text,
        "analyses":        analyses,
        "scores":          voice_scores,
        "severity":        severity,
        "emotion_analysis": hf_result,
        "overall_voice_mood": (
            "Positive"   if voice_scores["percentages"]["mood"] <= 25  else
            "Stable"     if voice_scores["percentages"]["mood"] <= 50  else
            "Unsettled"  if voice_scores["percentages"]["mood"] <= 75  else
            "Distressed"
        )
    }

    return final_report


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    import sys

    # Pass "record" argument to record new audio
    # Otherwise runs in test mode with existing recordings
    test_mode = "--record" not in sys.argv

    report = run_voice_analysis(use_test_mode=test_mode)

    print("\n====== VOICE ANALYSIS REPORT ======\n")
    print(f"Overall Voice Mood : {report['overall_voice_mood']}")
    print(f"Combined Text      : {report['combined_text'][:100]}...")
    print(f"\nVoice Scores (%):")
    for cat, pct in report['scores']['percentages'].items():
        print(f"  {cat.capitalize():<12}: {pct}%")
    print(f"\nSeverity Levels:")
    for cat, level in report['severity'].items():
        print(f"  {cat.capitalize():<12}: {level}")
    print(f"\nTop Emotion : {report['emotion_analysis'].get('top_emotion', 'N/A')}")
    print(f"Confidence  : {report['emotion_analysis'].get('confidence', 0)}%")
    print("\n===================================\n")