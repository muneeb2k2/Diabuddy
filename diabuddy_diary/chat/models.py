from django.db import models
from django.utils import timezone
from datetime import timedelta


class ProfileUser(models.Model):
    username = models.CharField(max_length=150, unique=True)
    fullname = models.CharField(max_length=255)
    father_name = models.CharField(max_length=255, blank=True)
    dob = models.DateField(null=True, blank=True)
    weight = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    height = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    phone_num = models.CharField(max_length=30, blank=True)
    email = models.EmailField(unique=True)
    password = models.CharField(max_length=128)
    profile_image = models.ImageField(upload_to="profile_images/", null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.username} ({self.fullname})"

    class Meta:
        verbose_name = "Profile User"
        verbose_name_plural = "Profile Users"


# Diary related entries will be stored in a separate model linked to this user
class Diary(models.Model):
    user = models.ForeignKey(ProfileUser, on_delete=models.CASCADE, related_name='diaries')
    date = models.DateField(null=False)
    glucose_level = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    glucose_unit = models.CharField(max_length=10, default='mmol/L')
    systolic = models.IntegerField(null=True, blank=True)
    diastolic = models.IntegerField(null=True, blank=True)
    pulse_rate = models.IntegerField(null=True, blank=True)
    weight = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    weight_unit = models.CharField(max_length=5, default='kg')
    body_fat_percentage = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)
    diet = models.TextField(blank=True)
    medication = models.TextField(blank=True)
    exercise_steps = models.IntegerField(null=True, blank=True)
    exercise_time_minutes = models.IntegerField(null=True, blank=True)
    notes = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Diary {self.user.username} - {self.date}"

    class Meta:
        verbose_name = "Diary Entry"
        verbose_name_plural = "Diary Entries"


class EmailOTP(models.Model):
    user = models.ForeignKey(ProfileUser, on_delete=models.CASCADE, related_name='email_otps')
    otp = models.CharField(max_length=6)
    created_at = models.DateTimeField(auto_now_add=True)
    is_used = models.BooleanField(default=False)

    def is_expired(self):
        return timezone.now() > self.created_at + timedelta(seconds=60)

    def mark_used(self):
        self.is_used = True
        self.save()
