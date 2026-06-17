# ============================================================
# MindPulse - Mental Health Monitoring App
# Module: Face Detector
# This file handles face detection in camera frames and
# uses DeepFace to identify emotions from facial expressions.
# Emotions detected are used as one layer of mental health
# assessment alongside text and voice analysis.
# Author: Sanket
# ============================================================

import cv2
import numpy as np
from deepface import DeepFace
import warnings
warnings.filterwarnings("ignore")


# ── Emotion categories we track ───────────────────────────────

TRACKED_EMOTIONS = ["happy", "sad", "angry", "fear", "disgust", "surprise", "neutral"]

# Mapping DeepFace emotions to mental health indicators
EMOTION_TO_HEALTH = {
    "happy":    {"depression": 0, "anxiety": 0, "stress": 0, "mood": -2},
    "neutral":  {"depression": 0, "anxiety": 0, "stress": 0, "mood": 0},
    "surprise": {"depression": 0, "anxiety": 1, "stress": 1, "mood": 1},
    "sad":      {"depression": 2, "anxiety": 0, "stress": 0, "mood": 2},
    "fear":     {"depression": 0, "anxiety": 2, "stress": 1, "mood": 2},
    "angry":    {"depression": 0, "anxiety": 1, "stress": 2, "mood": 2},
    "disgust":  {"depression": 1, "anxiety": 0, "stress": 1, "mood": 1}
}


# ── Detect face and emotion in a single frame ─────────────────

def analyse_frame(frame: np.ndarray) -> dict:
    """
    Takes a single camera frame and runs DeepFace
    emotion detection on it.

    Returns detected emotion and confidence scores.
    If no face found returns None.
    """
    try:
        # Run DeepFace analysis on frame
        result = DeepFace.analyze(
            img_path     = frame,
            actions      = ["emotion"],
            enforce_detection = False,  # Don't crash if no face found
            silent       = True
        )

        # DeepFace returns a list, take first face found
        if isinstance(result, list):
            result = result[0]

        emotions    = result.get("emotion", {})
        top_emotion = result.get("dominant_emotion", "neutral")

        # Round all emotion scores to 1 decimal
        rounded_emotions = {
            k: round(v, 1) for k, v in emotions.items()
        }

        return {
            "top_emotion":       top_emotion,
            "emotion_scores":    rounded_emotions,
            "face_detected":     True,
            "success":           True
        }

    except Exception as e:
        return {
            "top_emotion":    "neutral",
            "emotion_scores": {},
            "face_detected":  False,
            "success":        False,
            "error":          str(e)
        }


# ── Analyse multiple frames and average results ───────────────

def analyse_multiple_frames(frames: list) -> dict:
    """
    Analyses a list of frames and averages the emotion
    scores across all frames for a more stable result.

    Single frame results can be noisy, averaging across
    multiple frames gives much better accuracy.
    """
    if not frames:
        return {
            "success":       False,
            "error":         "No frames provided",
            "top_emotion":   "neutral",
            "emotion_scores": {}
        }

    print(f"\n[MindPulse] Analysing {len(frames)} frames for emotions...")

    all_results      = []
    successful_count = 0

    for i, frame in enumerate(frames):
        result = analyse_frame(frame)
        if result["success"] and result["face_detected"]:
            all_results.append(result["emotion_scores"])
            successful_count += 1
        print(f"[MindPulse] Processed frame {i+1}/{len(frames)}", end="\r")

    print(f"\n[MindPulse] Successfully analysed {successful_count}/{len(frames)} frames")

    if not all_results:
        return {
            "success":        False,
            "error":          "No faces detected in any frame",
            "top_emotion":    "neutral",
            "emotion_scores": {}
        }

    # Average emotion scores across all successful frames
    averaged = {}
    for emotion in TRACKED_EMOTIONS:
        scores = [r.get(emotion, 0) for r in all_results]
        averaged[emotion] = round(float(np.mean(scores)), 1)

    # Find dominant emotion from averaged scores
    top_emotion = max(averaged, key=averaged.get)

    return {
        "success":          True,
        "top_emotion":      top_emotion,
        "emotion_scores":   averaged,
        "frames_analysed":  successful_count,
        "total_frames":     len(frames)
    }


# ── Convert emotion results to health scores ──────────────────

def map_emotions_to_health_scores(emotion_result: dict) -> dict:
    """
    Converts averaged emotion scores into mental health
    category scores for depression, anxiety, stress and mood.

    Uses weighted mapping based on psychological research
    linking facial expressions to emotional states.
    """
    health_scores = {
        "depression": 0.0,
        "anxiety":    0.0,
        "stress":     0.0,
        "mood":       0.0
    }

    if not emotion_result.get("success"):
        return health_scores

    emotion_scores = emotion_result.get("emotion_scores", {})
    total_weight   = sum(emotion_scores.values()) or 1

    for emotion, score in emotion_scores.items():
        if emotion in EMOTION_TO_HEALTH:
            weight     = score / total_weight
            mapping    = EMOTION_TO_HEALTH[emotion]

            health_scores["depression"] += mapping["depression"] * weight
            health_scores["anxiety"]    += mapping["anxiety"]    * weight
            health_scores["stress"]     += mapping["stress"]     * weight
            health_scores["mood"]       += mapping["mood"]       * weight

    # Normalize to 0-100 scale
    max_possible = 2.0
    percentages  = {
        cat: round(min((score / max_possible) * 100, 100), 1)
        for cat, score in health_scores.items()
    }

    # Clamp negatives to 0
    percentages = {
        cat: max(0.0, val)
        for cat, val in percentages.items()
    }

    return percentages


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    import os
    from camera import initialize_camera, capture_frames_over_duration, release_camera

    print("\n[MindPulse] Testing face detector...")

    try:
        cap    = initialize_camera()
        frames = capture_frames_over_duration(cap, duration=10)

        if frames:
            result = analyse_multiple_frames(frames)
            scores = map_emotions_to_health_scores(result)

            print("\n===== FACE DETECTION REPORT =====")
            print(f"Top Emotion     : {result['top_emotion']}")
            print(f"Frames Analysed : {result['frames_analysed']}/{result['total_frames']}")
            print(f"\nEmotion Scores:")
            for emotion, score in result["emotion_scores"].items():
                print(f"  {emotion:<12}: {score}%")
            print(f"\nHealth Score Mapping:")
            for cat, score in scores.items():
                print(f"  {cat:<12}: {score}%")
            print("==================================")

    except Exception as e:
        print(f"[MindPulse] Error: {str(e)}")
    finally:
        release_camera(cap)