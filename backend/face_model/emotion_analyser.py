# ============================================================
# MindPulse - Mental Health Monitoring App
# Module: Emotion Analyser
# This file takes the raw emotion data from face detection
# and builds a detailed emotional pattern report over time.
# It tracks how emotions change during the session and
# identifies dominant emotional states.
# Author: Sanket
# ============================================================

import numpy as np
import warnings
warnings.filterwarnings("ignore")


# ── Severity thresholds for face based scores ─────────────────

SEVERITY_THRESHOLDS = {
    "depression": [
        {"label": "Minimal",  "min": 0,  "max": 25},
        {"label": "Mild",     "min": 26, "max": 50},
        {"label": "Moderate", "min": 51, "max": 75},
        {"label": "Severe",   "min": 76, "max": 100}
    ],
    "anxiety": [
        {"label": "Minimal",  "min": 0,  "max": 25},
        {"label": "Mild",     "min": 26, "max": 50},
        {"label": "Moderate", "min": 51, "max": 75},
        {"label": "Severe",   "min": 76, "max": 100}
    ],
    "stress": [
        {"label": "Low",      "min": 0,  "max": 25},
        {"label": "Moderate", "min": 26, "max": 50},
        {"label": "High",     "min": 51, "max": 75},
        {"label": "Very High","min": 76, "max": 100}
    ],
    "mood": [
        {"label": "Positive", "min": 0,  "max": 25},
        {"label": "Neutral",  "min": 26, "max": 50},
        {"label": "Low",      "min": 51, "max": 75},
        {"label": "Very Low", "min": 76, "max": 100}
    ]
}


# ── Get severity label from percentage score ──────────────────

def get_severity(category: str, percentage: float) -> str:
    """
    Maps a percentage score to a severity label
    for a given mental health category.
    """
    thresholds = SEVERITY_THRESHOLDS.get(category, [])

    for level in thresholds:
        if level["min"] <= percentage <= level["max"]:
            return level["label"]

    return "Unknown"


# ── Track emotion changes over session ────────────────────────

def track_emotion_timeline(frame_results: list) -> dict:
    """
    Tracks how emotions change across frames during
    the session. Useful for identifying emotional spikes
    or sustained negative emotions.

    Parameters:
    - frame_results: list of per frame emotion results

    Returns timeline showing emotion patterns over time.
    """
    if not frame_results:
        return {}

    timeline = {}

    for emotion in ["happy", "sad", "angry", "fear", "disgust", "surprise", "neutral"]:
        scores = [
            r.get("emotion_scores", {}).get(emotion, 0)
            for r in frame_results
            if r.get("success")
        ]

        if scores:
            timeline[emotion] = {
                "mean":    round(float(np.mean(scores)), 1),
                "max":     round(float(np.max(scores)), 1),
                "min":     round(float(np.min(scores)), 1),
                "std":     round(float(np.std(scores)), 1)
            }

    return timeline


# ── Detect emotional spikes ───────────────────────────────────

def detect_emotional_spikes(timeline: dict) -> list:
    """
    Identifies emotions that spiked significantly
    during the session. A spike means the emotion
    went much higher than its average at some point.

    High spikes in fear/sadness/anger are important
    mental health warning signs.
    """
    spikes = []

    concern_emotions = ["sad", "fear", "angry", "disgust"]

    for emotion, stats in timeline.items():
        # Spike detected if max is much higher than mean
        spike_ratio = stats["max"] / (stats["mean"] + 0.1)

        if emotion in concern_emotions and spike_ratio > 2.0 and stats["max"] > 30:
            spikes.append({
                "emotion":     emotion,
                "peak_score":  stats["max"],
                "avg_score":   stats["mean"],
                "spike_ratio": round(spike_ratio, 2),
                "note": f"{emotion.capitalize()} spiked to {stats['max']}% during session"
            })

    return spikes


# ── Calculate overall face mood ───────────────────────────────

def calculate_face_mood(health_percentages: dict) -> str:
    """
    Combines all health category percentages into
    a single overall mood label for the face analysis.
    Uses same mood labels as text and voice models
    for consistency in fusion later.
    """
    weights = {
        "depression": 0.35,
        "anxiety":    0.30,
        "stress":     0.25,
        "mood":       0.10
    }

    combined = sum(
        health_percentages.get(cat, 0) * weight
        for cat, weight in weights.items()
    )

    # Divide by 100 to normalize
    combined = combined / 100

    if combined <= 0.20:
        return "Positive"
    elif combined <= 0.40:
        return "Stable"
    elif combined <= 0.60:
        return "Unsettled"
    elif combined <= 0.80:
        return "Distressed"
    else:
        return "Critical"


# ── Build complete face emotion report ────────────────────────

def build_face_emotion_report(
    emotion_result:      dict,
    health_percentages:  dict,
    frame_results:       list = []
) -> dict:
    """
    Master function that builds the complete face
    based emotion report combining all analysis.

    Parameters:
    - emotion_result     : averaged emotion data from face_detector
    - health_percentages : health scores from face_detector
    - frame_results      : individual frame results for timeline

    Returns complete structured face analysis report.
    """

    # Get severity for each category
    severity = {
        cat: get_severity(cat, pct)
        for cat, pct in health_percentages.items()
    }

    # Track emotion changes over time
    timeline = track_emotion_timeline(frame_results)

    # Detect any emotional spikes
    spikes = detect_emotional_spikes(timeline)

    # Calculate overall face mood
    overall_mood = calculate_face_mood(health_percentages)

    # Flag categories needing attention
    concern_labels = ["Moderate", "Severe", "High", "Very High", "Low", "Very Low"]
    needs_attention = [
        cat for cat, level in severity.items()
        if level in concern_labels
    ]

    # Build final report
    report = {
        "module":           "face",
        "top_emotion":      emotion_result.get("top_emotion", "neutral"),
        "emotion_scores":   emotion_result.get("emotion_scores", {}),
        "health_scores":    health_percentages,
        "severity":         severity,
        "overall_mood":     overall_mood,
        "needs_attention":  needs_attention,
        "emotion_timeline": timeline,
        "emotional_spikes": spikes,
        "frames_analysed":  emotion_result.get("frames_analysed", 0),
        "success":          emotion_result.get("success", False)
    }

    # Add spike warning if any detected
    if spikes:
        report["spike_warning"] = True
        report["spike_note"]    = f"Emotional spikes detected in: {[s['emotion'] for s in spikes]}"
    else:
        report["spike_warning"] = False

    return report


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    # Sample test data to verify logic works
    sample_emotion_result = {
        "success":        True,
        "top_emotion":    "sad",
        "emotion_scores": {
            "happy":    5.0,
            "sad":      45.0,
            "angry":    10.0,
            "fear":     20.0,
            "disgust":  5.0,
            "surprise": 5.0,
            "neutral":  10.0
        },
        "frames_analysed": 8,
        "total_frames":    10
    }

    sample_health = {
        "depression": 60.0,
        "anxiety":    45.0,
        "stress":     40.0,
        "mood":       55.0
    }

    report = build_face_emotion_report(
        sample_emotion_result,
        sample_health
    )

    print("\n===== FACE EMOTION ANALYSIS REPORT =====\n")
    print(f"Top Emotion     : {report['top_emotion']}")
    print(f"Overall Mood    : {report['overall_mood']}")
    print(f"\nHealth Scores:")
    for cat, score in report['health_scores'].items():
        print(f"  {cat:<12}: {score}%")
    print(f"\nSeverity Levels:")
    for cat, level in report['severity'].items():
        print(f"  {cat:<12}: {level}")
    print(f"\nNeeds Attention : {report['needs_attention']}")
    print(f"Spike Warning   : {report['spike_warning']}")
    print("\n=========================================\n")