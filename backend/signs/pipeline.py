"""Traffic sign recognition pipeline.

Ported from pcvk_traffic_sign_ml.ipynb. Steps for one photo:
  1. detect candidate boxes with the HSV color detector (red + blue masks)
  2. for each box: crop -> preprocess -> color, shape, HOG features
  3. KNN on the HOG vector -> sign class; a too-large distance means "unknown"

Needs two files in the model folder:
  knn_hog.joblib   (saved by section 20 of the notebook)
  signs.json       (name / category / driver action for each class)
"""
import base64
import json
import os
import threading
import time
from pathlib import Path

import cv2
import joblib
import numpy as np
from skimage.feature import hog

BASE_DIR = Path(__file__).resolve().parent.parent
MODEL_DIR = Path(os.environ.get("SIGN_MODEL_DIR", BASE_DIR / "model"))

# Same values as the notebook
MIN_SIZE = 20          # smallest box side (pixels) the detector accepts
MAX_SIZE = 500         # largest box side
PAD = 0.1              # extra margin around a detected box
# The notebook's thresholds were tuned on 1920x1080 photos, so every upload
# is scaled so its long side is this long before detection.
TARGET_LONG_SIDE = 1920

_lock = threading.Lock()
_state = {}  # filled once by load_models()


# ---------------------------------------------------------------- loading
def load_models():
    """Load the KNN model and the sign table once (not on every request)."""
    if _state:
        return _state
    with _lock:
        if _state:
            return _state
        knn_path = MODEL_DIR / "knn_hog.joblib"
        info_path = MODEL_DIR / "signs.json"
        if not knn_path.exists():
            raise FileNotFoundError(
                f"{knn_path} not found. Run section 20 of the notebook and copy "
                "knn_hog.joblib into the backend's model/ folder."
            )
        if not info_path.exists():
            raise FileNotFoundError(f"{info_path} not found.")
        bundle = joblib.load(knn_path)
        with open(info_path, encoding="utf-8") as f:
            classes = json.load(f)
        _state.update(
            knn=bundle["knn"],
            threshold=float(bundle["dist_threshold"]),
            size=int(bundle.get("size", 64)),
            classes=classes,
        )
    return _state


def get_classes():
    return load_models()["classes"]


# ---------------------------------------------------------------- preprocessing
def make_square(img):
    h, w = img.shape[:2]
    d = abs(h - w)
    if h > w:
        return cv2.copyMakeBorder(img, 0, 0, d // 2, d - d // 2, cv2.BORDER_REPLICATE)
    return cv2.copyMakeBorder(img, d // 2, d - d // 2, 0, 0, cv2.BORDER_REPLICATE)


def preprocess(crop_bgr, size):
    resized = cv2.resize(make_square(crop_bgr), (size, size))
    blur = cv2.GaussianBlur(resized, (3, 3), 0)
    gray = cv2.cvtColor(blur, cv2.COLOR_BGR2GRAY)
    gray_eq = cv2.equalizeHist(gray)
    hsv = cv2.cvtColor(blur, cv2.COLOR_BGR2HSV)
    return gray_eq, hsv


# ---------------------------------------------------------------- color + shape
def color_masks(hsv):
    red_low = cv2.inRange(hsv, (0, 70, 50), (10, 255, 255))
    red_high = cv2.inRange(hsv, (170, 70, 50), (180, 255, 255))
    red = cv2.bitwise_or(red_low, red_high)
    blue = cv2.inRange(hsv, (100, 100, 40), (130, 255, 255))
    yellow = cv2.inRange(hsv, (15, 70, 70), (35, 255, 255))
    return {"red": red, "blue": blue, "yellow": yellow}


def dominant_color(hsv, min_ratio=0.05):
    masks = color_masks(hsv)
    counts = {k: int(cv2.countNonZero(m)) for k, m in masks.items()}
    best = max(counts, key=counts.get)
    if counts[best] < min_ratio * hsv.shape[0] * hsv.shape[1]:
        return "unknown"
    return best


def sign_shape(hsv, color):
    if color == "unknown":
        return "unknown"
    mask = color_masks(hsv)[color]
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    if not contours:
        return "unknown"
    cnt = max(contours, key=cv2.contourArea)
    hull = cv2.convexHull(cnt)
    area = cv2.contourArea(hull)
    if area < 0.05 * hsv.shape[0] * hsv.shape[1]:
        return "unknown"
    (_, _), radius = cv2.minEnclosingCircle(hull)
    fill_ratio = area / (np.pi * radius ** 2)
    if fill_ratio < 0.5:
        approx = cv2.approxPolyDP(hull, 0.05 * cv2.arcLength(hull, True), True)
        ys = approx[:, 0, 1]
        if ys.mean() > (ys.min() + ys.max()) / 2:
            return "triangle_up"
        return "triangle_down"
    if fill_ratio < 0.75:
        return "square"
    if fill_ratio < 0.94:
        return "octagon"
    return "circle"


def extract_hog(gray):
    return hog(gray, orientations=9, pixels_per_cell=(8, 8),
               cells_per_block=(2, 2), block_norm="L2-Hys")


# ---------------------------------------------------------------- detector
def _iou(a, b):
    ax, ay, aw, ah = a
    bx, by, bw, bh = b
    ix = max(0, min(ax + aw, bx + bw) - max(ax, bx))
    iy = max(0, min(ay + ah, by + bh) - max(ay, by))
    inter = ix * iy
    union = aw * ah + bw * bh - inter
    return inter / union if union > 0 else 0


def _nms(boxes, thresh=0.4):
    scores = [w * h for (_, _, w, h) in boxes]
    order = sorted(range(len(boxes)), key=lambda i: scores[i], reverse=True)
    keep = []
    for i in order:
        if all(_iou(boxes[i], boxes[j]) < thresh for j in keep):
            keep.append(i)
    return [boxes[i] for i in keep]


def detect_color(img, min_size=MIN_SIZE, max_size=MAX_SIZE):
    hsv = cv2.cvtColor(cv2.GaussianBlur(img, (5, 5), 0), cv2.COLOR_BGR2HSV)
    masks = color_masks(hsv)
    mask = cv2.bitwise_or(masks["red"], masks["blue"])
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    boxes = []
    for cnt in contours:
        x, y, w, h = cv2.boundingRect(cnt)
        if w < min_size or h < min_size or w > max_size or h > max_size:
            continue
        if not 0.6 < w / h < 1.6:
            continue
        if cv2.contourArea(cnt) / (w * h) < 0.3:
            continue
        boxes.append((x, y, w, h))
    return _nms(boxes)


def crop_sign(img, bbox, pad=PAD):
    x, y, w, h = bbox
    px, py = int(w * pad), int(h * pad)
    x1, y1 = max(x - px, 0), max(y - py, 0)
    x2, y2 = min(x + w + px, img.shape[1]), min(y + h + py, img.shape[0])
    return img[y1:y2, x1:x2]


# ---------------------------------------------------------------- recognition
def recognize_crop(crop):
    """Classify one cropped sign. Returns label (or 'unknown') plus the evidence."""
    st = load_models()
    knn = st["knn"]
    gray, hsv = preprocess(crop, st["size"])
    color = dominant_color(hsv)
    shape = sign_shape(hsv, color)

    x = extract_hog(gray).reshape(1, -1)
    distance = float(knn.kneighbors(x)[0].mean())
    proba = knn.predict_proba(x)[0]
    best = int(np.argmax(proba))
    label = str(knn.classes_[best])
    confidence = float(proba[best])

    if distance > st["threshold"]:
        label = "unknown"
    return {"label": label, "color": color, "shape": shape,
            "distance": distance, "confidence": confidence}


def _normalize_size(img):
    h, w = img.shape[:2]
    scale = TARGET_LONG_SIDE / max(h, w)
    if abs(scale - 1.0) < 0.02:
        return img
    interp = cv2.INTER_AREA if scale < 1 else cv2.INTER_CUBIC
    return cv2.resize(img, None, fx=scale, fy=scale, interpolation=interp)


def _annotated_jpeg_b64(img, results):
    out = img.copy()
    thickness = max(2, img.shape[1] // 500)
    for r in results:
        b = r["box"]
        cv2.rectangle(out, (b["x"], b["y"]), (b["x"] + b["w"], b["y"] + b["h"]),
                      (0, 200, 0), thickness)
        cv2.putText(out, r["name"], (b["x"], max(b["y"] - 8, 20)),
                    cv2.FONT_HERSHEY_SIMPLEX, thickness / 2.0 + 0.4,
                    (0, 200, 0), thickness)
    if out.shape[1] > 960:
        s = 960 / out.shape[1]
        out = cv2.resize(out, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
    ok, buf = cv2.imencode(".jpg", out, [cv2.IMWRITE_JPEG_QUALITY, 85])
    return base64.b64encode(buf.tobytes()).decode("ascii") if ok else None


def recognize_image(img, annotate=False):
    """Full pipeline for one BGR photo. Returns a JSON-friendly dict.

    Box coordinates are in the scaled image (image_width x image_height).
    """
    t0 = time.perf_counter()
    st = load_models()
    classes = st["classes"]

    img = _normalize_size(img)
    boxes = detect_color(img)

    results, rejected = [], 0
    for box in boxes:
        crop = crop_sign(img, box)
        if crop.size == 0:
            continue
        res = recognize_crop(crop)
        if res["label"] == "unknown" or res["label"] not in classes:
            rejected += 1
            continue
        info = classes[res["label"]]
        x, y, w, h = box
        results.append({
            "class_id": res["label"],
            "name": info["name"],
            "category": info["category"],
            "action": info["action"],
            "color": res["color"],
            "shape": res["shape"],
            "confidence": round(res["confidence"], 3),
            "distance": round(res["distance"], 3),
            "box": {"x": int(x), "y": int(y), "w": int(w), "h": int(h)},
        })

    results.sort(key=lambda r: r["distance"])  # most reliable first

    if results:
        recognized, message = True, "Sign recognized."
    elif boxes:
        recognized, message = False, "A sign-like shape was found but it could not be identified."
    else:
        recognized, message = False, "No traffic sign was found in the photo."

    out = {
        "recognized": recognized,
        "message": message,
        "image_width": int(img.shape[1]),
        "image_height": int(img.shape[0]),
        "detected": len(boxes),
        "rejected": rejected,
        "best": results[0] if results else None,
        "results": results,
        "processing_ms": int((time.perf_counter() - t0) * 1000),
    }
    if annotate:
        out["annotated_image"] = _annotated_jpeg_b64(img, results)
    return out
