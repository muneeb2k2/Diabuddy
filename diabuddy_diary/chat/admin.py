from django.contrib import admin
from .models import ProfileUser
from .models import Diary


@admin.register(ProfileUser)
class ProfileUserAdmin(admin.ModelAdmin):
	list_display = ("id", "username", "fullname", "email", "phone_num", "created_at", "profile_image")
	search_fields = ("username", "fullname", "email", "phone_num")
	readonly_fields = ("created_at",)


@admin.register(Diary)
class DiaryAdmin(admin.ModelAdmin):
	list_display = ("id", "user", "date", "glucose_level", "systolic", "diastolic", "weight", "exercise_steps", "created_at")
	search_fields = ("user__username", "user__email")
	readonly_fields = ("created_at", "updated_at")
