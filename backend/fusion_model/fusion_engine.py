# ============================================================
# MindPulse - Mental Health Monitoring App
# Module: Fusion Engine
# This file combines results from all three models
# (text, voice, face) into one final mental health score.
# Each model is given a different weight based on its
# reliability and accuracy level.
# Author: Sanket
# ============================================================

import warnings
warnings.filterwarnings("ignore")


# ── Weight given to each model in final score ─────────────────
# Text analysis is most reliable so gets highest weight.
# Voice is second, face is third.
# These weights are based on published multimodal
# sentiment analysis research.

MODEL_WEIGHTS = {
    "text":  0.50,    # 50% contribution
    "voice": 0.30,    # 30% contribution
    "face":  0.20     # 20% contribution
}

# ── Categories we track across all models ─────────────────────

CATEGORIES = ["depression", "anxiety", "stress", "mood"]

# ── Severity thresholds for final fused score ─────────────────

FINAL_SEVERITY = {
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


# ── Extract percentage scores from each model report ─────────

def extract_percentages(report: dict, model_type: str) -> dict:
    """
    Pulls out the percentage scores for each category
    from a model report. Each model stores scores
    slightly differently so we handle each case.
    """
    percentages = {
        "depression": 0.0,
        "anxiety":    0.0,
        "stress":     0.0,
        "mood":       0.0
    }

    if not report or not report.get("success", True):
        return percentages

    if model_type == "text":
        raw = report.get("percentages", {})
        for cat in CATEGORIES:
            percentages[cat] = float(raw.get(cat, 0))

    elif model_type == "voice":
        raw = report.get("scores", {}).get("percentages", {})
        for cat in CATEGORIES:
            percentages[cat] = float(raw.get(cat, 0))

    elif model_type == "face":
        raw = report.get("health_scores", {})
        for cat in CATEGORIES:
            percentages[cat] = float(raw.get(cat, 0))

    return percentages


# ── Weighted fusion of all three model scores ─────────────────

def fuse_scores(
    text_report:  dict,
    voice_report: dict,
    face_report:  dict
) -> dict:
    """
    Core fusion function that combines scores from
    text, voice and face models using weighted average.

    If a model failed or was skipped its weight is
    redistributed to the remaining models automatically.
    """

    # Get percentages from each model
    text_scores  = extract_percentages(text_report,  "text")
    voice_scores = extract_percentages(voice_report, "voice")
    face_scores  = extract_percentages(face_report,  "face")

    # Check which models have valid results
    available_models = {}
    if text_report  and text_report.get("overall_mood"):
        available_models["text"]  = text_scores
    if voice_report and voice_report.get("module") == "voice":
        available_models["voice"] = voice_scores
    if face_report  and face_report.get("module") == "face":
        available_models["face"]  = face_scores

    print(f"\n[MindPulse Fusion] Models available: {list(available_models.keys())}")

    # Recalculate weights if some models are missing
    total_weight = sum(
        MODEL_WEIGHTS[m] for m in available_models.keys()
    )

    adjusted_weights = {
        m: MODEL_WEIGHTS[m] / total_weight
        for m in available_models.keys()
    }

    # Calculate weighted fused score for each category
    fused = {}
    for cat in CATEGORIES:
        score = sum(
            available_models[m][cat] * adjusted_weights[m]
            for m in available_models.keys()
        )
        fused[cat] = round(score, 1)

    return {
        "fused_percentages": fused,
        "models_used":       list(available_models.keys()),
        "weights_used":      adjusted_weights
    }


# ── Get severity label from fused percentage ──────────────────

def get_final_severity(category: str, percentage: float) -> str:
    """
    Maps final fused percentage to a severity label.
    """
    levels = FINAL_SEVERITY.get(category, [])
    for level in levels:
        if level["min"] <= percentage <= level["max"]:
            return level["label"]
    return "Unknown"


# ── Calculate final overall mood from fused scores ────────────

def get_final_mood(fused_percentages: dict) -> str:
    """
    Calculates one single overall mood label from
    the fused category scores using weighted formula.
    """
    weights = {
        "depression": 0.35,
        "anxiety":    0.30,
        "stress":     0.25,
        "mood":       0.10
    }

    combined = sum(
        fused_percentages.get(cat, 0) * weight
        for cat, weight in weights.items()
    ) / 100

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


# ── Determine recommendation type from final report ───────────

def get_recommendation_type(
    overall_mood: str,
    severity:     dict
) -> str:
    """
    Decides what type of recommendation to give user
    based on their final fused report.

    Returns one of:
    - "doctor"     → severe cases, needs professional help
    - "support"    → moderate cases, needs guided support
    - "preventive" → mild cases, preventive steps needed
    - "positive"   → doing well, just maintenance tips
    """
    severe_count   = sum(
        1 for level in severity.values()
        if level in ["Severe", "Very High"]
    )
    moderate_count = sum(
        1 for level in severity.values()
        if level in ["Moderate", "High"]
    )

    if overall_mood == "Critical" or severe_count >= 2:
        return "doctor"
    elif overall_mood == "Distressed" or severe_count >= 1:
        return "doctor"
    elif overall_mood == "Unsettled" or moderate_count >= 2:
        return "support"
    elif overall_mood == "Stable" or moderate_count >= 1:
        return "preventive"
    else:
        return "positive"


# ── Master fusion function ────────────────────────────────────

def run_fusion(
    text_report:  dict,
    voice_report: dict,
    face_report:  dict
) -> dict:
    """
    Master function that takes all three model reports
    and returns one complete unified mental health report.
    """

    print("\n" + "="*50)
    print("     MINDPULSE SCORE FUSION STARTING")
    print("="*50)

    # Step 1: Fuse all scores
    fusion_result = fuse_scores(text_report, voice_report, face_report)
    fused_pct     = fusion_result["fused_percentages"]

    # Step 2: Get severity for each category
    severity = {
        cat: get_final_severity(cat, pct)
        for cat, pct in fused_pct.items()
    }

    # Step 3: Get overall mood
    overall_mood = get_final_mood(fused_pct)

    # Step 4: Get recommendation type
    recommendation_type = get_recommendation_type(overall_mood, severity)

    # Step 5: Flag categories needing attention
    concern_labels  = ["Moderate", "Severe", "High", "Very High", "Low", "Very Low"]
    needs_attention = [
        cat for cat, level in severity.items()
        if level in concern_labels
    ]

    # Step 6: Build final unified report
    final_report = {
        "overall_mood":          overall_mood,
        "recommendation_type":   recommendation_type,
        "fused_percentages":     fused_pct,
        "severity":              severity,
        "needs_attention":       needs_attention,
        "models_used":           fusion_result["models_used"],
        "weights_used":          fusion_result["weights_used"],
        "individual_results": {
            "text":  text_report,
            "voice": voice_report,
            "face":  face_report
        }
    }

    return final_report


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":

    # Sample test reports from each model
    sample_text_report = {
        "overall_mood": "Distressed",
        "percentages": {
            "depression": 75.0,
            "anxiety":    62.5,
            "stress":     66.7,
            "mood":       50.0
        }
    }

    sample_voice_report = {
        "module": "voice",
        "scores": {
            "percentages": {
                "depression": 77.8,
                "anxiety":    66.7,
                "stress":     66.7,
                "mood":       44.4
            }
        }
    }

    sample_face_report = {
        "module":       "face",
        "success":      True,
        "health_scores": {
            "depression": 0.7,
            "anxiety":    0.1,
            "stress":     0.1,
            "mood":       0.0
        }
    }

    report = run_fusion(
        sample_text_report,
        sample_voice_report,
        sample_face_report
    )

    print("\n====== MINDPULSE FINAL FUSED REPORT ======\n")
    print(f"Overall Mood         : {report['overall_mood']}")
    print(f"Recommendation Type  : {report['recommendation_type']}")
    print(f"Models Used          : {report['models_used']}")
    print(f"\nFused Scores:")
    for cat, pct in report['fused_percentages'].items():
        print(f"  {cat:<12}: {pct}%")
    print(f"\nFinal Severity:")
    for cat, level in report['severity'].items():
        print(f"  {cat:<12}: {level}")
    print(f"\nNeeds Attention : {report['needs_attention']}")
    print("\n==========================================\n")