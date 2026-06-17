# ============================================================
# MindPulse - Mental Health Monitoring App
# Module: Report Builder
# This file takes the fused score report and builds a
# complete human readable final report with recommendations,
# doctor referral info and prevention tips based on the
# user's mental health scores.
# Author: Sanket
# ============================================================

import warnings
warnings.filterwarnings("ignore")
from datetime import datetime


# ── Prevention tips for each category and severity ────────────

PREVENTION_TIPS = {
    "depression": {
        "Mild": [
            "Try to maintain a regular daily routine and sleep schedule",
            "Spend at least 20 minutes outdoors every day",
            "Stay connected with friends and family regularly",
            "Engage in one activity you enjoy every day"
        ],
        "Moderate": [
            "Consider speaking to a counsellor or therapist",
            "Practice mindfulness or meditation for 10 minutes daily",
            "Exercise at least 3 times a week, even light walks help",
            "Avoid isolating yourself, reach out to someone you trust"
        ],
        "Severe": [
            "Please consult a mental health professional as soon as possible",
            "Do not hesitate to reach out to a trusted person today",
            "Avoid making major life decisions when feeling this way",
            "Follow a structured daily routine to create stability"
        ]
    },
    "anxiety": {
        "Mild": [
            "Practice deep breathing exercises for 5 minutes daily",
            "Reduce caffeine intake as it can worsen anxiety",
            "Write down your worries in a journal to process them",
            "Take short breaks during stressful tasks"
        ],
        "Moderate": [
            "Try progressive muscle relaxation techniques",
            "Limit exposure to news and social media if it triggers worry",
            "Practice grounding techniques like the 5-4-3-2-1 method",
            "Consider speaking to a counsellor about anxiety management"
        ],
        "Severe": [
            "Please seek professional help from a therapist or psychiatrist",
            "Avoid situations that trigger severe anxiety if possible",
            "Practice slow controlled breathing during anxiety episodes",
            "Do not face severe anxiety alone, reach out for support"
        ]
    },
    "stress": {
        "Low": [
            "Maintain your current healthy habits",
            "Practice 10 minutes of relaxation daily as prevention",
            "Keep a work life balance to avoid stress buildup"
        ],
        "Moderate": [
            "Identify your main stress triggers and address them",
            "Break large tasks into smaller manageable steps",
            "Take regular short breaks during work or study",
            "Try yoga or light exercise to release physical tension"
        ],
        "High": [
            "Prioritize and delegate tasks where possible",
            "Talk to someone you trust about what is stressing you",
            "Consider professional stress management counselling",
            "Practice daily relaxation techniques like meditation"
        ],
        "Very High": [
            "Please speak to a professional about your stress levels",
            "Take immediate steps to reduce workload or responsibilities",
            "Your physical health may also be affected, consult a doctor",
            "Reach out to support networks immediately"
        ]
    },
    "mood": {
        "Neutral": [
            "Engage in activities that bring you joy regularly",
            "Connect with positive and supportive people",
            "Get enough sleep as it directly affects mood"
        ],
        "Low": [
            "Try to do one small enjoyable activity every day",
            "Spend time in nature or sunlight when possible",
            "Avoid negative media or content that brings you down",
            "Consider speaking to someone about how you are feeling"
        ],
        "Very Low": [
            "Please reach out to a mental health professional",
            "Talk to someone you trust about your feelings today",
            "Try to maintain basic self care like eating and sleeping",
            "Know that what you are feeling is temporary and help is available"
        ]
    }
}


# ── Music suggestions based on mood ──────────────────────────

MUSIC_SUGGESTIONS = {
    "Positive":   {
        "genre": "Upbeat and energetic",
        "note":  "Keep your positive energy going with upbeat music"
    },
    "Stable":     {
        "genre": "Light acoustic or classical",
        "note":  "Maintain your stable mood with calming melodies"
    },
    "Unsettled":  {
        "genre": "Calm instrumental or nature sounds",
        "note":  "Soothing music can help settle an unsettled mind"
    },
    "Distressed": {
        "genre": "Soft slow instrumental music",
        "note":  "Gentle music can help regulate intense emotions"
    },
    "Critical":   {
        "genre": "Very soft calming music or silence",
        "note":  "Focus on breathing first, let calming sounds guide you"
    }
}


# ── Daily mood boost routine based on overall mood ────────────

DAILY_ROUTINES = {
    "Positive": [
        "Morning: 10 minutes stretching or yoga",
        "Afternoon: Take a short walk outside",
        "Evening: Reflect on 3 good things from your day"
    ],
    "Stable": [
        "Morning: 5 minutes of deep breathing",
        "Afternoon: Connect with a friend or family member",
        "Evening: Read something positive or inspiring"
    ],
    "Unsettled": [
        "Morning: Write down your thoughts in a journal",
        "Afternoon: Take a 15 minute walk in fresh air",
        "Evening: Practice 10 minutes of mindfulness meditation"
    ],
    "Distressed": [
        "Morning: Start with slow deep breathing before anything else",
        "Afternoon: Do one small task to feel a sense of achievement",
        "Evening: Talk to someone you trust about how you feel"
    ],
    "Critical": [
        "Morning: Focus only on basic self care today",
        "Afternoon: Please reach out to a professional or helpline",
        "Evening: Rest and be gentle with yourself tonight"
    ]
}


# ── Get relevant prevention tips for the report ───────────────

def get_prevention_tips(severity: dict) -> dict:
    """
    Gets relevant prevention tips for each category
    based on the severity level detected.
    """
    tips = {}

    for category, level in severity.items():
        category_tips = PREVENTION_TIPS.get(category, {})
        level_tips    = category_tips.get(level, [])

        if level_tips:
            tips[category] = {
                "severity": level,
                "tips":     level_tips
            }

    return tips


# ── Build complete human readable report ──────────────────────

def build_final_report(fusion_report: dict) -> dict:
    """
    Takes the fused score report from fusion_engine
    and builds a complete final report with all
    recommendations, tips, routines and music suggestions.

    This is the report that will be shown to the user
    in the Flutter app after their full scan.
    """

    overall_mood        = fusion_report.get("overall_mood", "Stable")
    severity            = fusion_report.get("severity", {})
    recommendation_type = fusion_report.get("recommendation_type", "preventive")
    fused_pct           = fusion_report.get("fused_percentages", {})
    needs_attention     = fusion_report.get("needs_attention", [])

    # Get timestamp
    scan_time = datetime.now().strftime("%d %B %Y, %I:%M %p")

    # Get prevention tips
    prevention_tips = get_prevention_tips(severity)

    # Get music suggestion
    music = MUSIC_SUGGESTIONS.get(overall_mood, MUSIC_SUGGESTIONS["Stable"])

    # Get daily routine
    routine = DAILY_ROUTINES.get(overall_mood, DAILY_ROUTINES["Stable"])

    # Build recommendation message
    if recommendation_type == "doctor":
        recommendation_message = (
            "Based on your scan results MindPulse recommends "
            "consulting a mental health professional. Your scores "
            "indicate that professional support would be very beneficial. "
            "Please use the doctor referral section to find help near you."
        )
    elif recommendation_type == "support":
        recommendation_message = (
            "Your results suggest you may be going through a difficult time. "
            "MindPulse recommends speaking to a counsellor or trusted person. "
            "Please explore the support resources and exercises in the app."
        )
    elif recommendation_type == "preventive":
        recommendation_message = (
            "Your results show mild signs that are worth monitoring. "
            "Following the prevention tips and daily routine below can "
            "help you maintain and improve your mental wellbeing."
        )
    else:
        recommendation_message = (
            "You are doing well! Keep up your positive habits. "
            "Continue using MindPulse daily to track your progress."
        )

    # Build complete final report
    final_report = {
        "scan_time":             scan_time,
        "overall_mood":          overall_mood,
        "recommendation_type":   recommendation_type,
        "recommendation_message": recommendation_message,
        "fused_scores":          fused_pct,
        "severity":              severity,
        "needs_attention":       needs_attention,
        "prevention_tips":       prevention_tips,
        "music_suggestion":      music,
        "daily_routine":         routine,
        "models_used":           fusion_report.get("models_used", []),
        "show_doctor_referral":  recommendation_type == "doctor"
    }

    return final_report


# ── Print formatted report to terminal ────────────────────────

def print_final_report(report: dict):
    """
    Prints a clean formatted version of the final
    report to the terminal for testing purposes.
    """
    print("\n" + "="*55)
    print("         MINDPULSE MENTAL HEALTH REPORT")
    print("="*55)
    print(f"Scan Time      : {report['scan_time']}")
    print(f"Overall Mood   : {report['overall_mood']}")
    print(f"Models Used    : {report['models_used']}")

    print(f"\n── Scores ──────────────────────────────────────")
    for cat, pct in report['fused_scores'].items():
        level = report['severity'][cat]
        print(f"  {cat.capitalize():<12}: {pct}%  ({level})")

    print(f"\n── Recommendation ──────────────────────────────")
    print(f"  {report['recommendation_message']}")

    if report['show_doctor_referral']:
        print(f"\n⚠  DOCTOR REFERRAL RECOMMENDED")
        print(f"   Please check the doctor section in the app.")

    print(f"\n── Prevention Tips ─────────────────────────────")
    for cat, data in report['prevention_tips'].items():
        print(f"\n  {cat.capitalize()} ({data['severity']}):")
        for tip in data['tips']:
            print(f"    • {tip}")

    print(f"\n── Daily Mood Boost Routine ─────────────────────")
    for step in report['daily_routine']:
        print(f"  • {step}")

    print(f"\n── Music Suggestion ─────────────────────────────")
    print(f"  Genre : {report['music_suggestion']['genre']}")
    print(f"  Note  : {report['music_suggestion']['note']}")

    print("\n" + "="*55 + "\n")


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    from fusion_engine import run_fusion

    # Sample test data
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

    # Run fusion
    fusion_report = run_fusion(
        sample_text_report,
        sample_voice_report,
        sample_face_report
    )

    # Build final report
    final_report = build_final_report(fusion_report)

    # Print formatted report
    print_final_report(final_report)