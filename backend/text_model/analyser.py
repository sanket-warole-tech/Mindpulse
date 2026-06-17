# ============================================================
# Mental Health Monitoring App
# Module: Analyser
# Description: Combines clinical scoring with AI-based
# sentiment analysis using VADER and HuggingFace to
# produce a deeper emotional understanding of user responses.
# Author: Sanket
# ============================================================

from vaderSentiment.vaderSentiment import SentimentIntensityAnalyzer
from transformers import pipeline
from scorer import generate_score_report


vader = SentimentIntensityAnalyzer()

emotion_classifier = pipeline(
    "text-classification",
    model = "j-hartmann/emotion-english-distilroberta-base",
    top_k=None
)


def analyze_with_vader(text: str)-> dict:
    """
    Analyses sentiment of a given text using VADER.
    Returns positive, negative, neutral and compound scores.

    Compound score ranges:
    >= 0.05  → Positive sentiment
    <= -0.05 → Negative sentiment
    between  → Neutral sentiment
    """
    scores = vader.polarity_scores(text)

    if scores["compound"]>=0.05:
        sentiment = "Positive"
    elif scores["compound"]<= -0.05:
        sentiment = "Negative"
    else:
        sentiment = "Neutral"

    return{
        "positive": round(scores["pos"]*100,1),
        "negative": round(scores["neg"]*100,1),
        "neutral": round(scores["neu"]*100,1),
        "compound": round(scores["compound"],4),
        "sentiment": sentiment
    }

def analyse_with_huggingface(text:str)->dict:

    try:
        results = emotion_classifier(text)[0]

        sorted_emotions = sorted(
            results,
            key= lambda x:x["score"],
            reverse=True
        )
        top_emotion = sorted_emotions[0]["label"]
        top_confidence = round(sorted_emotions[0]["score"]*100,1)

        emotion_breakdown ={
            item["label"]: round(item["score"]*100,1)
            for item in sorted_emotions
        }
        return{
            "top_emotion": top_emotion,
            "confidence": top_confidence,
            "emotion_breakdown": emotion_breakdown

        }
    except Exception as e:
        return{
            "top_emotion": "Unknown",
            "confidence": 0,
            "emotion_breakdown":{},
            "error": str(e)

        }
    

def map_emotion_to_context(top_emotion:str)->dict:

    mapping = {
        "joy":      {"flag": "positive",  "note": "User shows positive emotional state"},
        "neutral":  {"flag": "stable",    "note": "User appears emotionally stable"},
        "surprise": {"flag": "alert",     "note": "User may be experiencing unexpected stress"},
        "sadness":  {"flag": "concern",   "note": "Signs of low mood or sadness detected"},
        "fear":     {"flag": "concern",   "note": "Signs of anxiety or fear detected"},
        "anger":    {"flag": "concern",   "note": "Signs of frustration or anger detected"},
        "disgust":  {"flag": "concern",   "note": "Signs of strong negative emotion detected"}
    }

    return mapping.get(top_emotion,{
        "flag": "unknown",
        "note": "Could not map emotion to context"
    })

def combine_scores(clinical_report:dict, vader_result:dict, hf_result:dict)->dict:
    """
    Combines clinical scoring report with AI sentiment
    and emotion analysis into one unified final report.

    Fusion logic:
    - Clinical score contributes 70% to final assessment
    - AI sentiment analysis contributes 30% to final assessment
    - If AI detects strong negative emotion, severity is escalated
    """
    final_report = clinical_report.copy()

    final_report["vader_analysis"] = vader_result
    final_report["emotion_analysis"] = hf_result

    escalation_emotions = ["sadness","fear","anger"]
    top_emotion = hf_result.get("top_emotion","")
    confidence = hf_result.get("confidence",0)

    if top_emotion in escalation_emotions and confidence>=70:
        for category in final_report["requires_attention"]:
            current = final_report["severity"][category]
            if current == "Moderate":
                final_report["severity"][category]="Severe"
                final_report["escalated"]= True
                final_report["escalation_reason"]=(
                    f"AI detected strong { top_emotion }"
                    f"({confidence}% confidence) supporting escalation"
                )

    if final_report.get("escalated"):
        final_report["overall_status"] = "Requires Immediate Attention"
    elif final_report["overall_mood"] in ["Distressed","Critical"]:
        final_report["overall_status"] = "Needs Support"
    elif final_report["overall_mood"] in ["Unsettled"]:
        final_report["overall_status"] = "Monitor Closely"
    else:
        final_report["overall_status"]="Doing Well"

    return final_report

#---Master Analysis Function------------------------------
def run_text_analysis(responses:list,open_text:str = "")->dict:
    
    clinical_report = generate_score_report(responses)

    text_to_analyse = open_text if open_text.strip() else(
        f"I feel {clinical_report['overall_mood'].lower()}today"
    )
    vader_result = analyze_with_vader(text_to_analyse)

    hf_result = analyse_with_huggingface(text_to_analyse)

    final_report = combine_scores(clinical_report,vader_result,hf_result)

    return final_report

#---Test Runner------------------------------------------------
if __name__ == "__main__":

    sample_responses = [
        {"category": "depression","score":3},
        {"category": "depression","score":2},
        {"category": "depression", "score": 3},
        {"category": "anxiety","score": 3},
        {"category": "anxiety","score": 2},
        {"category": "stress","score": 2},
        {"category": "stress","score": 3},
        {"category": "stress","score": 2},
        {"category": "mood","score": 3},
        {"category": "mood","score": 2}
    ]
    sample_text = "I have been feeling really hopeless and tired lately. Nothing seems to make me happy."

    report = run_text_analysis(sample_responses,sample_text)

    print("\n===== MENTAL HEALTH ANALYSIS Report =====\n")
    print(f"Overall Mood     : {report['overall_mood']}")
    print(f"Overall Status   : {report['overall_status']}")
    print(f"\nSeverity Levels  :")
    for cat, level in report['severity'].items():
        print(f"  {cat.capitalize():<12}: {level}")
    print(f"\nVADER Sentiment  : {report['vader_analysis']['sentiment']}")
    print(f"Top Emotion      : {report['emotion_analysis']['top_emotion']} "
          f"({report['emotion_analysis']['confidence']}% confidence)")
    print(f"\nRequires Attention: {report['requires_attention']}")
    if report.get('escalated'):
        print(f"⚠ Escalated      : {report['escalation_reason']}")
    print("\n==========================================\n")
