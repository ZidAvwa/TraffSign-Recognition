"""Run the recognition on one photo WITHOUT Django.

    python test_pipeline.py path/to/photo.jpg

Prints the result and writes <photo>_result.jpg with the boxes drawn.
Run this first: if it works, the Django part is only plumbing.
"""
import base64
import json
import sys

import cv2
import numpy as np

from signs import pipeline

if len(sys.argv) < 2:
    sys.exit("usage: python test_pipeline.py photo.jpg")

path = sys.argv[1]
img = cv2.imdecode(np.fromfile(path, np.uint8), cv2.IMREAD_COLOR)  # works with Windows paths
if img is None:
    sys.exit(f"cannot read image: {path}")

result = pipeline.recognize_image(img, annotate=True)
jpg = result.pop("annotated_image")

print(json.dumps(result, indent=2))

out_path = path.rsplit(".", 1)[0] + "_result.jpg"
with open(out_path, "wb") as f:
    f.write(base64.b64decode(jpg))
print("annotated image saved to", out_path)
