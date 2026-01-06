# diabuddy_diary/urls.py
from django.contrib import admin
from django.urls import path, include
from django.shortcuts import redirect

from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    # Redirect root to a GET-friendly endpoint that shows a simple message.
    # `/api/chat/` requires POST requests, so redirecting there caused the
    # browser to show "Only POST is allowed" when users visited '/'.
    path("", lambda request: redirect('/api/muneeb/')),
    path("admin/", admin.site.urls),
    path("api/", include("chat.urls")),
]

# serve media files in development only
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)