# chat/urls.py
from django.urls import path
from . import views

urlpatterns = [
    path("chat/", views.chat_view, name="chat"),
    path("muneeb/", views.show_hello, name="chat"),

    # User endpoints
    path("user/create/", views.create_user, name="create_user"),
    path("user/login/", views.login_user, name="login_user"),
    path("user/logout/", views.logout_user, name="logout_user"),
    path("user/<str:username>/image/upload/", views.upload_user_image, name="upload_user_image"),
    path("user/<str:username>/image/", views.get_user_image, name="get_user_image"),
    path("user/<str:username>/update/", views.update_user, name="update_user"),
    path("user/<str:username>/diary/", views.create_or_update_diary, name="create_or_update_diary"),
    path("user/<str:username>/diary/get/", views.get_diary, name="get_diary"),
    path("user/<str:username>/", views.get_user, name="get_user"),
    path("user/<str:username>/metrics/", views.get_metrics, name="get_metrics"),
    # Auth
    path("auth/change-password/", views.change_password, name="change_password"),
    path("auth/delete-account/", views.delete_account, name="delete_account"),
    path("auth/forgot-password/send-otp/", views.send_forgot_password_otp, name="send_forgot_password_otp"),
    path("auth/forgot-password/verify-otp/", views.verify_forgot_password_otp, name="verify_forgot_password_otp"),
    path("auth/forgot-password/reset/", views.reset_password_with_otp, name="reset_password_with_otp"),
    path("auth/forgot-password/latest-otp/", views.get_latest_otp_debug, name="get_latest_otp_debug"),
    path("auth/forgot-password/debug-send/", views.forgot_password_debug_page, name="forgot_password_debug_page"),
]
