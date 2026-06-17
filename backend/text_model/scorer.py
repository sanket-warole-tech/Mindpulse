# ============================================================
# Mental Health Monitoring App
# Module: Scorer
# Description: Processes user responses and calculates
# severity scores for depression, anxiety, stress and mood.
# Scoring logic based on PHQ-9, GAD-7, PSS-10 and PANAS
# clinical thresholds adapted for this application.
# Author: Sanket
# ============================================================


# ── Clinical Severity Thresholds ─────────────────────────────
# Adapted from PHQ-9, GAD-7 and PSS-10 published guidelines

THRESHOLDS ={
    "depression":{
        "max_score": 12,
        "levels":[
            {"label":"Minimal", "min":0, "max":3},
            {"label":"Mild", "min":4, "max":6},
            {"label":"Moderate", "min":7,"max":9},
            {"label":"Severe", "min":10,"max":12}
        ]
    },
    "anxiety":{
        "max_score": 8,
        "levels":[
            {"label":"Minimal", "min":0, "max":2},
            {"label":"Mild", "min":3, "max":4},
            {"label":"Moderate", "min":5,"max":6},
            {"label":"Severe", "min":7,"max":8}
        ]
    }, 
    "stress":{
        "max_score": 12,
        "levels":[
            {"label":"Low", "min":0, "max":3},
            {"label":"Moderate", "min":4, "max":7},
            {"label":"High", "min":8,"max":10},
            {"label":"Very High", "min":11,"max":12}
        ]
    },
    "mood":{
        "max_score": 8,
        "levels":[
            {"label":"Positive", "min":0, "max":2},
            {"label":"Neutral", "min":3, "max":4},
            {"label":"Low", "min":5,"max":6},
            {"label":"Very Low", "min":7,"max":8} 
        ]
    }
}


def calculate_raw_scores(responses: list)->dict:
    """
    Takes a list of user responses and calculates
    raw scores for each category.

    Each response must be a dict:
    {
        "category": "depression",
        "score": 2
    }

    Returns:
    {
        "depression": 6,
        "anxiety": 3,
        "stress": 8,
        "mood": 4
    }
    """
    raw_scores = {
        "depression":0,
        "anxiety":0,
        "stress":0,
        "mood":0
    }
    for response in responses:
        category = response.get("category")
        score = response.get("score",0)

        if category in raw_scores:
            raw_scores[category]+= score
    return raw_scores

#------Percentage Calculator-------------------------
def convert_to_percentage(raw_scores:dict)->dict:
    """
    Converts raw scores to percentage values (0-100)
    for easier visualization in the app.
    """
    percentages={}

    for category, score in raw_scores.items():
        max_score = THRESHOLDS[category]["max_score"]
        percentage = round((score/max_score)*100,1)
        percentages[category] = percentage

    return percentages

#---Severity Level Detector---------------------------
def get_severity_level(category:str, raw_score:int)->str:

    levels = THRESHOLDS[category]["levels"]

    for level in levels:
        if level["min"]<= raw_score <= level["max"]:
            return level["label"]
        
    return "Unknow"

#--Overall mood calculator----------------------------
def calculate_overall_mood(raw_scores:dict)-> str:
    """
    Combines all category scores into a single
    overall mood label using a weighted formula.

    Weights reflect clinical importance:
    - Depression carries highest weight (0.35)
    - Anxiety carries second weight (0.30)
    - Stress carries third weight (0.25)
    - Mood carries lowest weight (0.10)
    """
    weights = {
        "depression":0.35,
        "anxiety":0.30,
        "stress":0.25,
        "mood":0.10
    
    }

    normalized = {}
    for category, score in raw_scores.items():
        max_score= THRESHOLDS[category]["max_score"]
        normalized[category]= score/max_score

    combined = sum(
        normalized[cat]*weights[cat]
        for cat in weights
    )

    if combined<=0.20:
        return "Positive"
    elif combined<= 0.40:
        return "Stable"
    elif combined<=0.60:
        return "Unsettled"
    elif combined<=0.80:
        return "Distressed"
    else:
        return "Critical"
    

def generate_score_report(responses:list)->dict:
    """
    Master function that takes raw responses and
    returns a complete structured score report.

    Returns:
    {
        "raw_scores": {...},
        "percentages": {...},
        "severity": {...},
        "overall_mood": "Stable",
        "requires_attention": ["depression", "stress"]
    }
    """

    raw_scores = calculate_raw_scores(responses)

    percentages = convert_to_percentage(raw_scores)

    severity = {}
    for category, score in raw_scores.items():
        severity[category]= get_severity_level(category,score)

    overall_mood = calculate_overall_mood(raw_scores)


    attention_labels = ["Moderate","High","Severe","Very High","Low","Very Low"]
    requires_attention = [
        cat for cat, level in severity.items()
        if level in attention_labels
    ]

    return{
        "raw_scores":  raw_scores,
        "percentages": percentages,
        "severity": severity,
        "overall_mood": overall_mood,
        "requires_attention": requires_attention
    }