import cv2
import numpy as np
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods

from . import pipeline


@require_http_methods(["GET"])
def health(request):
    """Open this in the phone's browser to check the connection."""
    try:
        pipeline.load_models()
        return JsonResponse({"status": "ok", "classes": len(pipeline.get_classes())})
    except Exception as e:  # model file missing, wrong sklearn version, ...
        return JsonResponse({"status": "error", "message": str(e)}, status=500)


@require_http_methods(["GET"])
def sign_list(request):
    """The 8 known signs with name, category and driver action."""
    return JsonResponse({"signs": pipeline.get_classes()})


@csrf_exempt
@require_http_methods(["POST"])
def predict(request):
    """multipart/form-data with a file field named 'image'. Optional field
    'annotated' = 1 also returns the photo with boxes drawn (base64 JPEG)."""
    upload = request.FILES.get("image")
    if upload is None:
        return JsonResponse({"error": "No file named 'image' in the request."}, status=400)

    data = np.frombuffer(upload.read(), np.uint8)
    img = cv2.imdecode(data, cv2.IMREAD_COLOR)  # also applies the phone's EXIF rotation
    if img is None:
        return JsonResponse({"error": "The file is not a readable image."}, status=400)

    annotate = request.POST.get("annotated", "0") in ("1", "true", "True")

    try:
        result = pipeline.recognize_image(img, annotate=annotate)
    except FileNotFoundError as e:
        return JsonResponse({"error": str(e)}, status=500)

    return JsonResponse(result)
