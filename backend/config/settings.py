from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = "dev-only-key-change-me"  # semester project, runs on a laptop only
DEBUG = True
ALLOWED_HOSTS = ["*"]  # the phone reaches the laptop by its LAN IP

INSTALLED_APPS = ["signs"]

MIDDLEWARE = [
    "signs.middleware.SimpleCorsMiddleware",  # only needed for Flutter web
    "django.middleware.common.CommonMiddleware",
]

ROOT_URLCONF = "config.urls"

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db.sqlite3",
    }
}

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"
USE_TZ = True

# Photos are small, but allow headroom for full-size phone pictures.
DATA_UPLOAD_MAX_MEMORY_SIZE = 25 * 1024 * 1024
FILE_UPLOAD_MAX_MEMORY_SIZE = 25 * 1024 * 1024
