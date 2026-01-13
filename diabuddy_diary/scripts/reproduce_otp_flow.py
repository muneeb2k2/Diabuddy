import os
import sys
import django
import json

# Ensure project root is on sys.path so Django settings package can be imported
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'diabuddy_diary.settings')
django.setup()


from django.test import Client
from django.conf import settings

client = Client()

# 1) Create a test user
user_payload = {
    "username": "testuser_otp",
    "fullname": "Test User",
    "father_name": "Father",
    "dob": "1990-01-01",
    "weight": "70",
    "height": "175",
    "phone_num": "1234567890",
    "email": "testuser_otp@example.com",
    "password": "P@ssw0rd!",
}

print('== Creating user ==')
res = client.post('/api/user/create/', data=json.dumps(user_payload), content_type='application/json')
print('Create status:', res.status_code)
try:
    print('Create response:', res.json())
except Exception:
    print('Create response body:', res.content)

# 2) Request OTP (forgot-password/send-otp)
print('\n== Requesting OTP ==')
res = client.post('/api/auth/forgot-password/send-otp/', data=json.dumps({"email": user_payload['email'], "strict": True}), content_type='application/json')
print('Send-OTP status:', res.status_code)
resp_json = res.json()
print('Send-OTP response:', json.dumps(resp_json, indent=2))

otp = resp_json.get('otp')
# Always attempt to read the latest OTP from the DB to make testing deterministic.
from chat.models import ProfileUser, EmailOTP
try:
    user = ProfileUser.objects.get(email=user_payload['email'])
    # show last few OTP records for this user for debugging
    otp_qs = EmailOTP.objects.filter(user=user).order_by('-created_at')[:5]
    otp_list = [f"id={o.id} otp={o.otp} is_used={o.is_used} created_at={o.created_at}" for o in otp_qs]
    if otp_list:
        print('Recent OTP records for user:')
        for line in otp_list:
            print('  ', line)
    else:
        print('No OTP records found in DB for user')
    # prefer server-returned otp if present, otherwise take latest unused
    if not otp:
        otp_obj = EmailOTP.objects.filter(user=user, is_used=False).order_by('-created_at').first()
        otp = otp_obj.otp if otp_obj else None
        print('Selected OTP for verification:', otp)
except Exception as e:
    print('Failed to read OTP from DB:', e)

if not otp:
    raise SystemExit('Cannot proceed without OTP')

# 3) Verify OTP
print('\n== Verifying OTP ==')
res = client.post('/api/auth/forgot-password/verify-otp/', data=json.dumps({"email": user_payload['email'], "otp": otp}), content_type='application/json')
print('Verify-OTP status:', res.status_code)
verify_json = res.json()
print('Verify-OTP response:', json.dumps(verify_json, indent=2))

token = verify_json.get('token')
user_obj = verify_json.get('user')

# 4) Frontend logs (AuthController.saveSession)
print('\n== Frontend console logs (simulated) ==')
if token and user_obj:
    print(f"AuthController.saveSession: saved token={token}")
    print(f"AuthController.saveSession: saved user={json.dumps(user_obj)}")
else:
    print('AuthController.saveSession: No token/user returned; login required')

# 5) MetricsService request details
metrics_url = f"/api/user/{user_payload['username']}/metrics/?metrics=glucose,pressure"
headers = { 'Authorization': f'Bearer {token}' } if token else {}
print('\nMetricsService: GET', metrics_url, 'with headers:', headers)

# Perform the GET with header
meta = {}
if token:
    res = client.get(metrics_url, **{'HTTP_AUTHORIZATION': f'Bearer {token}'})
else:
    res = client.get(metrics_url)

print('Metrics GET status:', res.status_code)
try:
    print('Metrics response:', json.dumps(res.json(), indent=2))
except Exception:
    print('Metrics response body:', res.content)

# 6) Print backend request META seen by view (wsgi_request)
print('\n== Backend request.META for metrics request ==')
try:
    meta = res.wsgi_request.META
    # Show relevant headers
    auth_meta = meta.get('HTTP_AUTHORIZATION') or meta.get('Authorization') or None
    cookie_meta = meta.get('HTTP_COOKIE') or meta.get('Cookie') or None
    print('HTTP_AUTHORIZATION:', auth_meta)
    print('HTTP_COOKIE:', cookie_meta)
except Exception as e:
    print('Unable to retrieve request META from response:', e)

print('\nDone')
