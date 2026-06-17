# Mental Health Monitoring App
# Module: Feature Extractor
# Description: Extracts acoustic features from recorded
# voice answers using librosa. Features like pitch, energy,
# speech rate and MFCCs are used to detect emotional state.
# Scientific basis: Acoustic correlates of emotion research
# (Scherer 2003, Cowie et al. 2001)

import librosa
import numpy as np
import scipy.io.wavfile as wav
import os
import warnings

warnings.filterwarnings("ignore")

#Audio loader
def load_audio(filepath:str):

    if not os.path.exists(filepath):
        raise FileNotFoundError(f"[FeatureExtractor] File not found: {filepath}")
    
    audio, sample_rate = librosa.load(filepath, sr=16000, mono=True)
    print(f"[FeatureExtractor] Loaded: {filepath} | Duration: {len(audio)/sample_rate:.1f}s")
    return audio, sample_rate

#Pitch Features
def extract_pitch_features(audio, sample_rate:int) -> dict:

    pitches, magnitudes = librosa.piptrack(
        y=audio,
        sr=sample_rate,
        fmin=75,   #--Min human voice frequency
        fmax=300   #--Max human voice frequecy
    )

    pitch_values=[]
    for t in range(pitches.shape[1]):
        index = magnitudes[:, t].argmax()
        pitch = pitches[index, t]
        if pitch>0:
            pitch_values.append(pitch)

    if len(pitch_values)==0:
        return {
            "pitch_mean":    0.0,
            "pitch_std":     0.0,
            "pitch_min":     0.0,
            "pitch_max":     0.0,
            "pitch_range":   0.0
        }
    pitch_array = np.array(pitch_values)
    return {
        "pitch_mean":  round(float(np.mean(pitch_array)), 2),
        "pitch_std":   round(float(np.std(pitch_array)), 2),
        "pitch_min":   round(float(np.min(pitch_array)), 2),
        "pitch_max":   round(float(np.max(pitch_array)), 2),
        "pitch_range": round(float(np.max(pitch_array) - np.min(pitch_array)), 2)
    }

#Energy features
def extract_energy_features(audio, sample_rate: int) -> dict:
    rms = librosa.feature.rms(y=audio)[0]

    # Zero crossing rate - how often signal crosses zero
    # High ZCR = more voiced/noisy speech
    zcr = librosa.feature.zero_crossing_rate(y=audio)[0]

    return {
        "energy_mean":   round(float(np.mean(rms)), 6),
        "energy_std":    round(float(np.std(rms)), 6),
        "energy_max":    round(float(np.max(rms)), 6),
        "zcr_mean":      round(float(np.mean(zcr)), 6),
        "zcr_std":       round(float(np.std(zcr)), 6)
    }

# ── Speech Rate Features ──────────────────────────────────────

def extract_speech_rate_features(audio, sample_rate: int) -> dict:
    
    # Detect onset events (start of sounds/syllables)
    onset_frames = librosa.onset.onset_detect(
        y=audio,
        sr=sample_rate,
        units="time"
    )
    duration = len(audio) / sample_rate

    # Estimate syllables per second
    if duration > 0:
        speech_rate = round(len(onset_frames) / duration, 2)
    else:
        speech_rate = 0.0

    # Detect pauses using silent segments
    intervals = librosa.effects.split(
        audio,
        top_db=20    # Segments below 20dB considered silence
    )

    total_speech_duration = sum(
        (end - start) for start, end in intervals
    ) / sample_rate

    silence_duration = duration - total_speech_duration
    silence_ratio    = round(silence_duration / duration, 3) if duration > 0 else 0

    return {
        "speech_rate":             speech_rate,
        "total_duration":          round(duration, 2),
        "total_speech_duration":   round(total_speech_duration, 2),
        "silence_duration":        round(silence_duration, 2),
        "silence_ratio":           silence_ratio,
        "onset_count":             len(onset_frames)
    }

#MFCC Features
def extract_mfcc_features(audio, sample_rate:int, n_mfcc: int = 13) -> dict:

    mfccs = librosa.feature.mfcc(
        y=audio,
        sr=sample_rate,
        n_mfcc=n_mfcc
    )

    mfcc_features = {}

    for i in range(n_mfcc):
        mfcc_features[f"mfcc_{i+1}_mean"] = round(float(np.mean(mfccs[i])), 4)
        mfcc_features[f"mfcc_{i+1}_std"]  = round(float(np.std(mfccs[i])), 4)

    return mfcc_features

#Emotion Indicator Mapper
def map_features_to_emotion_indicators(
    pitch: dict,
    energy: dict,
    speech_rate: dict
) -> dict:
    
    indicators = {
        "depression_vocal_signs":  False,
        "anxiety_vocal_signs":     False,
        "stress_vocal_signs":      False,
        "positive_vocal_signs":    False,
        "notes":                   []
    }
    # Depression indicators
    if pitch["pitch_mean"] < 120 and energy["energy_mean"] < 0.02:
        indicators["depression_vocal_signs"] = True
        indicators["notes"].append("Low pitch and energy suggest possible low mood")

    if speech_rate["silence_ratio"] > 0.4:
        indicators["depression_vocal_signs"] = True
        indicators["notes"].append("High silence ratio suggests possible low mood or fatigue")

    if speech_rate["speech_rate"] < 2.0:
        indicators["depression_vocal_signs"] = True
        indicators["notes"].append("Slow speech rate suggests possible depression")

    # Anxiety indicators
    if pitch["pitch_std"] > 30:
        indicators["anxiety_vocal_signs"] = True
        indicators["notes"].append("High pitch variability suggests possible anxiety")

    if speech_rate["speech_rate"] > 5.0:
        indicators["anxiety_vocal_signs"] = True
        indicators["notes"].append("Fast speech rate suggests possible anxiety")

    # Stress indicators
    if energy["energy_std"] > 0.02:
        indicators["stress_vocal_signs"] = True
        indicators["notes"].append("High energy variance suggests possible stress")

    if pitch["pitch_range"] > 150:
        indicators["stress_vocal_signs"] = True
        indicators["notes"].append("Wide pitch range suggests emotional instability")

    # Positive indicators
    if (pitch["pitch_mean"] > 150
            and energy["energy_mean"] > 0.03
            and speech_rate["speech_rate"] > 3.0
            and speech_rate["silence_ratio"] < 0.3):
        indicators["positive_vocal_signs"] = True
        indicators["notes"].append("Voice features suggest positive emotional state")

    return indicators

#Master Feature Extraction Function
def extract_all_features(filepath: str) -> dict:
    try:
        # Load audio
        audio, sample_rate = load_audio(filepath)

        # Extract all feature groups
        pitch_features       = extract_pitch_features(audio, sample_rate)
        energy_features      = extract_energy_features(audio, sample_rate)
        speech_rate_features = extract_speech_rate_features(audio, sample_rate)
        mfcc_features        = extract_mfcc_features(audio, sample_rate)

        # Map to emotion indicators
        emotion_indicators = map_features_to_emotion_indicators(
            pitch_features,
            energy_features,
            speech_rate_features
        )
        return {
            "filepath":          filepath,
            "pitch":             pitch_features,
            "energy":            energy_features,
            "speech_rate":       speech_rate_features,
            "mfcc":              mfcc_features,
            "emotion_indicators": emotion_indicators,
            "success":           True
        }
    
    except Exception as e:
        print(f"[FeatureExtractor] Error: {str(e)}")
        return {
            "filepath": filepath,
            "success":  False,
            "error":    str(e)
        }
    
# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    test_file = "recordings/answer_Q01.wav"

    if not os.path.exists(test_file):
        print("[FeatureExtractor] No recording found.")
        print("[FeatureExtractor] Please run recorder.py first.")
    else:
        print("\n[FeatureExtractor] Running feature extraction test...\n")
        report = extract_all_features(test_file)

        print("\n===== FEATURE EXTRACTION REPORT =====\n")
        print(f"File          : {report['filepath']}")
        print(f"\nPitch Features:")
        for k, v in report['pitch'].items():
            print(f"  {k:<20}: {v}")
        print(f"\nEnergy Features:")
        for k, v in report['energy'].items():
            print(f"  {k:<20}: {v}")
        print(f"\nSpeech Rate Features:")
        for k, v in report['speech_rate'].items():
            print(f"  {k:<20}: {v}")
        print(f"\nEmotion Indicators:")
        for k, v in report['emotion_indicators'].items():
            if k != "notes":
                print(f"  {k:<30}: {v}")
        print(f"\nNotes:")
        for note in report['emotion_indicators']['notes']:
            print(f"  - {note}")
        print("\n=====================================\n")

