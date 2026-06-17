# ============================================================
# Mental Health Monitoring App
# Module: Camera Handler
# Description: Handles real-time camera feed using OpenCV.
# Captures frames from laptop webcam for face analysis.
# Author: Sanket
# ============================================================

import cv2
import os
import time
import numpy as np

# ── Configuration ─────────────────────────────────────────────

CAMERA_INDEX   = 0          # 0 = default laptop webcam
FRAME_WIDTH    = 640        # Frame width in pixels
FRAME_HEIGHT   = 480        # Frame height in pixels
CAPTURES_DIR   = "captures" # Folder to save captured frames
FPS            = 30         # Frames per second


# ── Setup Captures Folder ─────────────────────────────────────

def setup_captures_folder():
    if not os.path.exists(CAPTURES_DIR):
        os.makedirs(CAPTURES_DIR)
        print(f"[Camera] Created folder: {CAPTURES_DIR}")


# ── Camera Initializer ────────────────────────────────────────

def initialize_camera():
    """
    Initializes laptop webcam using OpenCV.
    Returns camera object if successful.
    """
    print("[Camera] Initializing webcam...")
    cap = cv2.VideoCapture(CAMERA_INDEX)

    if not cap.isOpened():
        raise RuntimeError("[Camera] Error: Could not open webcam!")

    # Set resolution
    cap.set(cv2.CAP_PROP_FRAME_WIDTH,  FRAME_WIDTH)
    cap.set(cv2.CAP_PROP_FRAME_HEIGHT, FRAME_HEIGHT)
    cap.set(cv2.CAP_PROP_FPS,          FPS)

    print(f"[Camera] Webcam initialized successfully!")
    print(f"[Camera] Resolution: {FRAME_WIDTH}x{FRAME_HEIGHT}")

    return cap


# ── Single Frame Capture ──────────────────────────────────────

def capture_frame(cap) -> np.ndarray:
    """
    Captures a single frame from the camera.
    Returns the frame as numpy array.
    """
    ret, frame = cap.read()

    if not ret:
        raise RuntimeError("[Camera] Error: Could not read frame!")

    return frame


# ── Multi Frame Capture ───────────────────────────────────────

def capture_frames_over_duration(cap, duration: int = 30) -> list:
    """
    Captures frames over a given duration in seconds.
    Captures one frame every second for analysis.

    Parameters:
    - cap      : initialized camera object
    - duration : how many seconds to capture (default 30)

    Returns list of captured frames.
    """
    frames    = []
    start     = time.time()
    last_cap  = 0

    print(f"\n[Camera] Capturing frames for {duration} seconds...")
    print("[Camera] Please look at the camera naturally...")

    while True:
        current_time = time.time()
        elapsed      = current_time - start

        if elapsed >= duration:
            break

        ret, frame = cap.read()
        if not ret:
            continue

        # Capture one frame per second
        if current_time - last_cap >= 1.0:
            frames.append(frame.copy())
            last_cap = current_time
            remaining = int(duration - elapsed)
            print(f"[Camera] {remaining} seconds remaining... ({len(frames)} frames captured)", end="\r")

        # Show live feed to user
        cv2.imshow("Mental Health App - Face Analysis (Press Q to stop)", frame)

        if cv2.waitKey(1) & 0xFF == ord('q'):
            print("\n[Camera] Recording stopped by user.")
            break

    print(f"\n[Camera] Captured {len(frames)} frames total.")
    return frames


# ── Save Frame ────────────────────────────────────────────────

def save_frame(frame: np.ndarray, filename: str) -> str:
    """
    Saves a single frame as an image file.
    Returns the filepath.
    """
    setup_captures_folder()
    filepath = os.path.join(CAPTURES_DIR, filename)
    cv2.imwrite(filepath, frame)
    return filepath


# ── Save Key Frames ───────────────────────────────────────────

def save_key_frames(frames: list, prefix: str = "frame") -> list:
    """
    Saves every 5th frame from captured frames list.
    Returns list of saved filepaths.
    """
    setup_captures_folder()
    saved = []

    for i, frame in enumerate(frames):
        if i % 5 == 0:
            filename = f"{prefix}_{i:03d}.jpg"
            filepath = save_frame(frame, filename)
            saved.append(filepath)

    print(f"[Camera] Saved {len(saved)} key frames.")
    return saved


# ── Release Camera ────────────────────────────────────────────

def release_camera(cap):
    """
    Releases camera and closes any OpenCV windows.
    Always call this when done.
    """
    cap.release()
    cv2.destroyAllWindows()
    print("[Camera] Camera released successfully.")


# ── Test Runner ───────────────────────────────────────────────

if __name__ == "__main__":
    try:
        # Initialize camera
        cap = initialize_camera()

        # Capture for 10 seconds as test
        frames = capture_frames_over_duration(cap, duration=10)

        # Save key frames
        saved_files = save_key_frames(frames)

        print("\n===== CAMERA TEST SUMMARY =====")
        print(f"Total Frames Captured : {len(frames)}")
        print(f"Key Frames Saved      : {len(saved_files)}")
        for f in saved_files:
            print(f"  - {f}")
        print("================================")

    except Exception as e:
        print(f"[Camera] Error: {str(e)}")

    finally:
        release_camera(cap)