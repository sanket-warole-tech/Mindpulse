# ============================================================
# MindPulse - Mental Health Monitoring App
# Module: FastAPI Server
# This is the main API server that connects all models
# to the Flutter frontend. Flutter sends requests here
# and gets back analysis results.
# Author: Sanket
# ============================================================

import sys
import os
import socket
import warnings
warnings.filterwarnings("ignore")

# Add all model folders to path
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'text_model'))
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'voice_model'))
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'face_model'))
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'fusion_model'))

from fastapi              import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic             import BaseModel
from typing               import List, Optional
import shutil
import tempfile

# Import all models
from questions      import QUESTION_BANK, get_shuffled_questions, get_questions_by_category
from analyser       import run_text_analysis
from voice_analyser import run_voice_analysis, VOICE_QUESTIONS
from face_analyser  import run_face_analysis, run_quick_face_scan
from fusion_engine  import run_fusion
from report_builder import build_final_report


# ── Auto detect server IP ─────────────────────────────────────

def get_local_ip():
    """
    Automatically detects the laptop's current local IP address.
    Works on any network — home WiFi, college hotspot, USB tethering.
    """
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "127.0.0.1"

SERVER_IP = get_local_ip()


# ── Initialize FastAPI app ────────────────────────────────────

app = FastAPI(
    title       = "MindPulse API",
    description = "Mental Health Monitoring App Backend",
    version     = "1.0.0"
)

# Allow Flutter to connect from any device on local network
app.add_middleware(
    CORSMiddleware,
    allow_origins     = ["*"],
    allow_credentials = True,
    allow_methods     = ["*"],
    allow_headers     = ["*"]
)


# ── Request and Response Models ───────────────────────────────

class TextAnswer(BaseModel):
    category:  str
    score:     int

class TextAnalysisRequest(BaseModel):
    responses:  List[TextAnswer]
    open_text:  Optional[str] = ""

class QuickScanRequest(BaseModel):
    category:  str

class VoiceAnalysisRequest(BaseModel):
    use_test_mode: Optional[bool] = False


# ── Root endpoint ─────────────────────────────────────────────

@app.get("/")
def home():
    return {
        "app":     "MindPulse",
        "status":  "running",
        "version": "1.0.0",
        "message": "Mental Health Monitoring API is active"
    }


# ── Health check ──────────────────────────────────────────────

@app.get("/health")
def health_check():
    return {"status": "healthy"}


# ── Server IP endpoint ────────────────────────────────────────

@app.get("/server-ip")
def server_ip():
    """
    Returns the current IP of this server.
    Flutter calls this on startup to auto-configure itself.
    """
    return {
        "ip":  SERVER_IP,
        "url": f"http://{SERVER_IP}:8000"
    }


# ── Get all questions shuffled ────────────────────────────────

@app.get("/questions")
def get_questions():
    try:
        questions = get_shuffled_questions()
        return {
            "success":   True,
            "count":     len(questions),
            "questions": questions
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Get questions by category ─────────────────────────────────

@app.get("/questions/{category}")
def get_category_questions(category: str):
    valid = ["depression", "anxiety", "stress", "mood"]
    if category not in valid:
        raise HTTPException(
            status_code = 400,
            detail      = f"Invalid category. Choose from: {valid}"
        )
    try:
        questions = get_questions_by_category(category)
        return {
            "success":   True,
            "category":  category,
            "count":     len(questions),
            "questions": questions
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Text analysis endpoint ────────────────────────────────────

@app.post("/analyse/text")
def analyse_text(request: TextAnalysisRequest):
    try:
        responses = [
            {"category": r.category, "score": r.score}
            for r in request.responses
        ]
        report = run_text_analysis(responses, request.open_text)
        return {"success": True, "report": report}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Voice analysis endpoint ───────────────────────────────────

@app.post("/analyse/voice")
def analyse_voice(file: UploadFile = File(...)):
    try:
        temp_dir  = tempfile.mkdtemp()
        temp_path = os.path.join(temp_dir, "voice_input.wav")
        with open(temp_path, "wb") as f:
            shutil.copyfileobj(file.file, f)
        report = run_voice_analysis(use_test_mode=True)
        shutil.rmtree(temp_dir)
        return {"success": True, "report": report}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Face analysis endpoint ────────────────────────────────────

@app.post("/analyse/face")
def analyse_face(duration: Optional[int] = 30):
    try:
        report = run_face_analysis(duration=duration)
        return {"success": True, "report": report}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Combined full scan endpoint ───────────────────────────────

@app.post("/analyse/combined")
def analyse_combined(request: TextAnalysisRequest):
    try:
        responses = [
            {"category": r.category, "score": r.score}
            for r in request.responses
        ]
        text_report   = run_text_analysis(responses, request.open_text)
        voice_report  = run_voice_analysis(use_test_mode=True)
        face_report   = run_quick_face_scan()
        fusion_report = run_fusion(text_report, voice_report, face_report)
        final_report  = build_final_report(fusion_report)
        return {"success": True, "report": final_report}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Quick scan endpoint ───────────────────────────────────────

@app.post("/analyse/quick")
def quick_scan(request: QuickScanRequest):
    valid = ["depression", "anxiety", "stress"]
    if request.category not in valid:
        raise HTTPException(
            status_code = 400,
            detail      = f"Invalid category. Choose from: {valid}"
        )
    try:
        questions = get_questions_by_category(request.category)
        return {
            "success":   True,
            "category":  request.category,
            "questions": questions,
            "note":      "Quick scan uses text analysis only. For best accuracy use full scan."
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ── Get voice questions ───────────────────────────────────────

@app.get("/questions/voice/all")
def get_voice_questions():
    return {
        "success":   True,
        "count":     len(VOICE_QUESTIONS),
        "questions": VOICE_QUESTIONS
    }


# ── Run the server ────────────────────────────────────────────

if __name__ == "__main__":
    import uvicorn
    print("\n" + "="*50)
    print("   MINDPULSE API SERVER STARTING")
    print("="*50)
    print(f"Local IP      : {SERVER_IP}")
    print(f"API running at: http://{SERVER_IP}:8000")
    print(f"Health check  : http://{SERVER_IP}:8000/health")
    print("="*50 + "\n")

    uvicorn.run(
        "main:app",
        host  = "0.0.0.0",
        port  = 8000,
        reload= True
    )