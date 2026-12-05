from django.urls import path

from . import views

urlpatterns = [
    path("health/", views.health),
    path("signs/", views.sign_list),
    path("predict/", views.predict),
]
