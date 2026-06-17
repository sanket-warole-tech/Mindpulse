# ============================================================
# MindPulse - Mental Health Monitoring App
# Module: Face Analyser
# This is the master file for face analysis. It connects
# the camera, face detector and emotion analyser together
# to produce a complete face based mental health report.
# Author: Sanket
# ============================================================

import os
import sys
import warnings
warnings.filterwarnings("ignore")

from camera          import initialize_camera, capture_frames_over_duration, release_camera
from face_detector   import analyse_multiple_frames, map_emotions_to_health_scores
from emotion_analyser import build_face_emotion_report


# ── How long to capture face during full scan ─────────────────

DEFAULT_DURATION = 30   # 30 seconds during full scan
QUICK_DURATION   = 15   # 15 seconds during quick scan


# ── Run complete face analysis ────────────────────────────────

def run_face_analysis(duration: int = DEFAULT_DURATION) -> dict:
    """
    Master function that runs the complete face
    analysis pipeline from camera to final report.

    Parameters:
    - duration: how many seconds to capture face (default 30)

    Returns complete face analysis report.
    """

    print("\n" + "="*50)
    print("      MINDPULSE FACE ANALYSIS STARTING")
    print("="*50)
    print("Please look at the camera naturally.")
    print("Try not to pose or force expressions.")
    print("Just relax and answer questions normally.")
    print("="*50)

    cap          = None
    frame_results = []

    try:
        # Step 1: Initialize camera
        cap    = initialize_camera()

        # Step 2: Capture frames over duration
        frames = capture_frames_over_duration(cap, duration=duration)

        if not frames:
            return {
                "success": False,
                "error":   "No frames captured from camera",
                "module":  "face"
            }

        # Step 3: Analyse all frames for emotions
        emotion_result = analyse_multiple_frames(frames)

        # Step 4: Map emotions to health scores
        health_scores = map_emotions_to_health_scores(emotion_result)

        # Step 5: Build complete report
        final_report = build_face_emotion_report(
            emotion_result,
            health_scores,
            frame_results
        )

        return final_report

    except Exception as e:
        print(f"[MindPulse] Face analysis error: {str(e)}")
        return {
            "success": False,
            "error":   str(e),
            "module":  "face"
        }

    finally:
        # Always release camera even if error occurs
        if cap is not None:
            release_camera(cap)


# ── Quick face scan for quick analysis option ─────────────────

def run_quick_face_scan() -> dict:
    """
    Shorter face scan used for quick analysis option.
    Captures for 15 seconds instead of 30.
    """
    print("\n[MindPulse] Running quick face scan (15 seconds)...")
    return run_face_analysis(duration=QUICK_DURATION)


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    import sys

    # Pass --quick for a shorter test
    if "--quick" in sys.argv:
        report = run_quick_face_scan()
    else:
        report = run_face_analysis()

    if report.get("success"):
        print("\n====== FACE ANALYSIS REPORT ======\n")
        print(f"Top Emotion     : {report['top_emotion']}")
        print(f"Overall Mood    : {report['overall_mood']}")
        print(f"Frames Analysed : {report['frames_analysed']}")
        print(f"\nHealth Scores:")
        for cat, score in report['health_scores'].items():
            print(f"  {cat:<12}: {score}%")
        print(f"\nSeverity Levels:")
        for cat, level in report['severity'].items():
            print(f"  {cat:<12}: {level}")
        print(f"\nNeeds Attention : {report['needs_attention']}")
        if report['spike_warning']:
            print(f"⚠ Spike Warning : {report['spike_note']}")
        print("\n===================================\n")
    else:
        print(f"\n[MindPulse] Face analysis failed: {report.get('error')}")