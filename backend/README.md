# Traffic sign backend (Django)

## 1. Setup (use the same conda env you trained in, `ann`)
    conda activate d:\envs\ann
    pip install django
    pip install "opencv-python-headless<5"      # NOT version 5, it has no CascadeClassifier
The notebook's scikit-learn is already installed there. Do NOT upgrade it:
the model file only loads with the same scikit-learn version it was saved with.

## 2. Put the trained model in place
Run section 20 of the notebook, then copy `model/knn_hog.joblib` from the
notebook folder into this project's `model/` folder.
(`signs.json` is already here.)

## 3. Test the recognition WITHOUT Django first
    python test_pipeline.py C:\path\to\a_road_photo.jpg
You get the JSON result and `<photo>_result.jpg` with boxes drawn.

## 4. Start the server
    python manage.py runserver 0.0.0.0:8000
Check in the laptop browser:  http://localhost:8000/api/health/   -> {"status": "ok", ...}
Check from the phone browser: http://<laptop-ip>:8000/api/health/
(laptop IP: `ipconfig`, the IPv4 address of the Wi-Fi adapter.)
If the phone can't open it, allow Python through the Windows firewall
(Private networks) and make sure both devices are on the same Wi-Fi.

## 5. Test the API by hand
    curl -F "image=@photo.jpg" http://localhost:8000/api/predict/

## Endpoints
| Method | URL | What |
|---|---|---|
| GET | /api/health/ | server + model OK? |
| GET | /api/signs/ | the 8 signs with name, category, action |
| POST | /api/predict/ | form field `image` (file), optional `annotated=1` |

## Flutter side
1. `flutter pub add http`
2. Copy `recognition_api.dart` to `lib/core/api/` and set `ApiConfig.baseUrl`.
3. Android: add `android:usesCleartextTraffic="true"` to the `<application>`
   tag in `android/app/src/main/AndroidManifest.xml`, and make sure
   `<uses-permission android:name="android.permission.INTERNET"/>` is there.
4. Pick photos with `maxWidth: 1920, maxHeight: 1920, imageQuality: 85`.
