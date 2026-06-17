# ============================================================
# Mental Health Monitoring App
# Module: Question Bank
# Description: Original psychological assessment questions
# designed to evaluate mood, stress, anxiety and depression
# through a 5-point response scale.
# Author: Sanket
# ============================================================

# Each question has:
# - unique id
# - original question text
# - target category (mood/stress/anxiety/depression)
# - weight: how much this question contributes to final score
# - five response options with custom scores
import random


QUESTION_BANK=[
    {
        "id":"Q01",
        "text": "Over the past 2 weeks, how often have you felt down, hopeless or had no reason to look forward to anything?",
        "category":"depression",
        "source":"PHQ-9 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q02",
        "text": "How often have you had little interest or pleasure in doing things you normally enjoy?",
        "category":"depression",
        "source":"PHQ-9 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q03",
        "text": "How often have you felt so tired or low on energy that even small tasks felt like a big effort?",
        "category":"depression",
        "source":"PHQ-9 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q04",
        "text": "How often have you felt nervous, unable to relax or as if something terrible might happen?",
        "category":"anxiety",
        "source":"GAD-7 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q05",
        "text": "How often have you found yourself worrying so much that you couldn't stop or control it?",
        "category":"anxiety",
        "source":"GAD-7 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q06",
        "text": "How often have you felt that things in your life were completely out of your control?",
        "category":"stress",
        "source":"PSS-10 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q07",
        "text": "How often have you felt that difficulties were piling up so high that you couldn't overcome them?",
        "category":"stress",
        "source":"PSS-10 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q08",
        "text": "How often have you felt unable to cope with everything you had to do?",
        "category":"stress",
        "source":"PSS-10 adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    },
    {
        "id":"Q09",
        "text": "How much of the time today have you felt enthusiastic, alert and actively engaged with life?",
        "category":"mood",
        "source":"PANAS adapted",
        "reverse_scored": True,
        "options":[
            {"label": "All of the time", "score": 0},
            {"label": "Most of the time", "score": 1},
            {"label": "Some of the time", "score": 2},
            {"label": "Rarely", "score": 3},
            {"label": "Not at all", "score": 4}
        ]

    },
    {
        "id":"Q10",
        "text": "How much of the time today have you felt upset, irritable or distressed without a clear reason?",
        "category":"mood",
        "source":"PANAS adapted",
        "options":[
            {"label":"Never","score":0},
            {"label": "Rarely","score":1},
            {"label": "Sometimes", "score":2},
            {"label": "Often","score":3},
            {"label":"Always","score":4}
        ]

    }
]

#-------------Shuffle Function---------------------------------
def get_shuffled_questions():
    """
    Returns a fresh shuffled copy of the question bank.
    Original QUESTION_BANK order is never modified.
    Each session gets a unique question order.
    """
    shuffled = QUESTION_BANK.copy()
    random.shuffle(shuffled)
    return shuffled

#---Quick Test by Category-------------------------------------
def get_questions_by_category(category:str):


    filtered =[q for q in QUESTION_BANK if q["category"]==category]
    random.shuffle(filtered)
    return filtered


CATEGORIES = ["depression","anxiety","stress","mood"]