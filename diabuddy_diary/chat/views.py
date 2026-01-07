# chat/views.py
import json
import datetime
from decimal import Decimal, InvalidOperation

from django.http import JsonResponse, HttpResponse
from django.views.decorators.csrf import csrf_exempt
from django.contrib.auth.hashers import make_password, check_password
from django.contrib.auth import logout
from django.http import FileResponse, Http404
from django.conf import settings
import os
import mimetypes
import jwt

from .temp import get_response
from .models import ProfileUser
from .models import Diary
import re


@csrf_exempt  # for quick testing; you can switch to proper CSRF / token auth later
@csrf_exempt
def chat_view(request):
    # Provide a simple GET page for manual testing in a browser.
    if request.method == "GET":
        html = """
        <!doctype html>
        <html>
        <head>
            <meta charset="utf-8" />
            <title>Diabuddy Chat Test</title>
            <style>body{font-family:Arial,Helvetica,sans-serif;padding:18px}textarea{width:100%;height:120px}</style>
        </head>
        <body>
            <h2>Diabuddy Chat (test)</h2>
            <p>Enter a question and click <b>Send</b>. This page sends a POST request as JSON.</p>
            <textarea id="q" placeholder="Ask about diabetes..."></textarea>
            <p><button id="send">Send</button></p>
            <pre id="out" style="background:#111;color:#fff;padding:12px;white-space:pre-wrap"></pre>
            <script>
                document.getElementById('send').addEventListener('click', async function(){
                    const q = document.getElementById('q').value;
                    const out = document.getElementById('out');
                    out.textContent = 'Sending...';
                    try{
                        const res = await fetch(window.location.pathname, {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ query: q })
                        });
                        const json = await res.json();
                        out.textContent = JSON.stringify(json, null, 2);
                    }catch(err){
                        out.textContent = 'Request failed: ' + err;
                    }
                });
            </script>
        </body>
        </html>
        """
        return HttpResponse(html)

    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    try:
        data = json.loads(request.body.decode("utf-8"))
    except json.JSONDecodeError:
        return JsonResponse({"error": "Invalid JSON"}, status=400)

    prompt = data.get("query") or data.get("prompt")
    rules = (
        "You are a diabetes expert assistant. Only answer questions related to diabetes "
        "(diagnosis, symptoms, blood sugar management, insulin, diet, medication, and related lifestyle guidance). "
        "If the user's question is outside this domain, reply exactly: \"Sorry, I can only answer questions related to diabetes.\" "
        "Keep answers concise (maximum 5 lines)."
    )

    if not prompt:
        return JsonResponse({"error": "Missing 'query' in request body"}, status=400)

    prompt = f"{prompt}\n{rules}"

    try:
        model_response = get_response(prompt)
    except Exception as e:
        # Don't leak internal details in production, just log them
        return JsonResponse({"error": "Failed to get response from AI"}, status=500)

    return JsonResponse({
        "query": prompt,
        "response": model_response,
    })

def show_hello(request):
    return JsonResponse({"message": "Hello, Diabuddy Diary!"})


@csrf_exempt
def create_user(request):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    try:
        data = json.loads(request.body.decode("utf-8"))
    except json.JSONDecodeError:
        return JsonResponse({"error": "Invalid JSON"}, status=400)

    required = [
        "username",
        "fullname",
        "father_name",
        "dob",
        "weight",
        "height",
        "phone_num",
        "email",
        "password",
    ]

    missing = [f for f in required if not data.get(f)]
    if missing:
        return JsonResponse({"error": "Missing fields", "missing": missing}, status=400)

    username = data["username"]
    email = data["email"]

    if ProfileUser.objects.filter(username=username).exists():
        return JsonResponse({"error": "Username already exists"}, status=400)

    if ProfileUser.objects.filter(email=email).exists():
        return JsonResponse({"error": "Email already exists"}, status=400)

    # parse/clean fields
    try:
        dob = datetime.datetime.strptime(data["dob"], "%Y-%m-%d").date()
    except Exception:
        return JsonResponse({"error": "Invalid date format for 'dob'. Use YYYY-MM-DD."}, status=400)

    try:
        weight = Decimal(str(data["weight"]))
        height = Decimal(str(data["height"]))
    except (InvalidOperation, ValueError):
        return JsonResponse({"error": "Invalid number for weight or height"}, status=400)

    hashed = make_password(data["password"])

    user = ProfileUser.objects.create(
        username=username,
        fullname=data["fullname"],
        father_name=data.get("father_name", ""),
        dob=dob,
        weight=weight,
        height=height,
        phone_num=data.get("phone_num", ""),
        email=email,
        password=hashed,
    )

    return JsonResponse({"id": user.id, "username": user.username, "created_at": user.created_at}, status=201)


def get_user(request, username: str):
    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    data = {
        "id": user.id,
        "username": user.username,
        "fullname": user.fullname,
        "father_name": user.father_name,
        "dob": user.dob.isoformat() if user.dob else None,
        "weight": str(user.weight) if user.weight is not None else None,
        "height": str(user.height) if user.height is not None else None,
        "phone_num": user.phone_num,
        "email": user.email,
        "created_at": user.created_at.isoformat() if user.created_at else None,
    }

    return JsonResponse({"user": data})


@csrf_exempt
def login_user(request):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    try:
        data = json.loads(request.body.decode("utf-8"))
    except json.JSONDecodeError:
        return JsonResponse({"error": "Invalid JSON"}, status=400)

    email = data.get("email")
    password = data.get("password")
    if not email or not password:
        return JsonResponse({"error": "Missing 'email' or 'password'"}, status=400)

    try:
        user = ProfileUser.objects.get(email=email)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "Invalid credentials"}, status=401)

    if not check_password(password, user.password):
        return JsonResponse({"error": "Invalid credentials"}, status=401)

    # Generate JWT token
    try:
        payload = {
            "user_id": user.id,
            "username": user.username,
            "email": user.email,
            "exp": datetime.datetime.utcnow() + datetime.timedelta(days=30),
            "iat": datetime.datetime.utcnow(),
        }
        token = jwt.encode(payload, settings.SECRET_KEY, algorithm="HS256")
    except Exception as e:
        return JsonResponse({"error": f"Token generation failed: {str(e)}"}, status=500)

    user_data = {
        "id": user.id,
        "username": user.username,
        "fullname": user.fullname,
        "father_name": user.father_name,
        "dob": user.dob.isoformat() if user.dob else None,
        "weight": str(user.weight) if user.weight is not None else None,
        "height": str(user.height) if user.height is not None else None,
        "phone_num": user.phone_num,
        "email": user.email,
        "created_at": user.created_at.isoformat() if user.created_at else None,
    }

    return JsonResponse({"token": token, "user": user_data})


@csrf_exempt
def logout_user(request):
    """Logout endpoint. Calls Django's logout() to clear session data.

    Expects POST. Returns JSON message on success.
    """
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    try:
        logout(request)
    except Exception:
        # best-effort: if sessions aren't used, just return success
        pass

    return JsonResponse({"message": "Logged out"})


@csrf_exempt
def change_password(request):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    # ADD THIS DEBUG LOGGING
    print("=== CHANGE PASSWORD DEBUG ===")
    print(f"Headers: {dict(request.META)}")
    print(f"Authorization: {request.META.get('HTTP_AUTHORIZATION', 'MISSING')}")
    print("============================")

    try:
        data = json.loads(request.body.decode("utf-8"))
    except json.JSONDecodeError:
        return JsonResponse({"error": "Invalid JSON"}, status=400)

    current = data.get("currentPassword")
    new = data.get("newPassword")
    if not current or not new:
        return JsonResponse({"error": "Missing 'currentPassword' or 'newPassword'"}, status=400)

    # Aggressive token extraction: META -> headers -> JSON body
    token = None

    # 1) Prefer the standard Django META header (most servers provide this)
    auth_header = request.META.get("HTTP_AUTHORIZATION", "")

    # 2) Fallback to request.headers if META is empty (newer Django versions)
    if not auth_header and hasattr(request, "headers"):
        auth_header = request.headers.get("Authorization", "")

    if auth_header:
        parts = auth_header.split()
        # Accept both "Bearer <token>" and bare token (some clients omit the prefix)
        if len(parts) == 2 and parts[0].lower() == "bearer":
            token = parts[1]
        elif len(parts) == 1:
            token = parts[0]

    # 3) Last resort: token provided inside JSON body (mobile clients)
    if not token:
        token = data.get("token") or data.get("authToken")

    if not token:
        return JsonResponse({"error": "Authentication token missing."}, status=401)

    try:
        import jwt
    except Exception:
        return JsonResponse({"error": "PyJWT is required on the server. Install 'PyJWT'."}, status=500)

    try:
        payload = jwt.decode(token, settings.SECRET_KEY, algorithms=["HS256"])
    except Exception:
        return JsonResponse({"error": "Invalid token"}, status=401)

    user_id = payload.get("user_id") or payload.get("id") or payload.get("sub")
    if not user_id:
        return JsonResponse({"error": "Token does not contain user identifier"}, status=401)

    try:
        user = ProfileUser.objects.get(pk=user_id)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=401)

    # Verify current password
    if not check_password(current, user.password):
        return JsonResponse({"error": "Current password is incorrect"}, status=401)

    # Validate new password strength
    # min 8 chars, uppercase, lowercase, number, special char
    pw_pattern = r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$'
    if not re.match(pw_pattern, new):
        return JsonResponse({"error": "New password does not meet complexity requirements"}, status=400)

    # Ensure the new password is not the same as the current password
    if check_password(new, user.password):
        return JsonResponse({"error": "New password must be different from current password"}, status=400)

    # All good: hash and save
    user.password = make_password(new)
    user.save()

    return JsonResponse({"message": "Password changed successfully"})


@csrf_exempt
def delete_account(request):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    # Attempt to parse body early (used for token fallback and optional password)
    try:
        body = json.loads(request.body.decode("utf-8"))
    except Exception:
        body = {}

    # 1) Look in META first
    auth_header = request.META.get("HTTP_AUTHORIZATION", "")

    # 2) Fallback to request.headers
    if not auth_header and hasattr(request, "headers"):
        auth_header = request.headers.get("Authorization", "")

    token = None
    if auth_header:
        parts = auth_header.split()
        if len(parts) == 2 and parts[0].lower() == "bearer":
            token = parts[1]
        elif len(parts) == 1:
            token = parts[0]

    # 3) Fallback to JSON body
    if not token:
        token = body.get("token") or body.get("authToken")

    if not token:
        return JsonResponse({"error": "Authentication token missing"}, status=401)

    # Decode token
    try:
        payload = jwt.decode(token, settings.SECRET_KEY, algorithms=["HS256"])
    except jwt.ExpiredSignatureError:
        return JsonResponse({"error": "Token has expired"}, status=401)
    except jwt.InvalidTokenError:
        return JsonResponse({"error": "Invalid token"}, status=401)
    except Exception as e:
        return JsonResponse({"error": f"Token validation failed: {str(e)}"}, status=401)

    user_id = payload.get("user_id") or payload.get("id") or payload.get("sub")
    if not user_id:
        return JsonResponse({"error": "Token does not contain user identifier"}, status=401)

    try:
        user = ProfileUser.objects.get(pk=user_id)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    # Optional password confirmation
    password = body.get("password")
    if password:
        if not check_password(password, user.password):
            return JsonResponse({"error": "Incorrect password"}, status=401)

    username = user.username

    try:
        user.delete()
        return JsonResponse({
            "message": f"Account '{username}' has been permanently deleted",
            "success": True,
        })
    except Exception as e:
        return JsonResponse({"error": f"Failed to delete account: {str(e)}"}, status=500)


@csrf_exempt
def create_or_update_diary(request, username: str):
    """Create or update a diary entry for a user on a given date.

    Accepts JSON body. If 'date' is provided (YYYY-MM-DD) it will use that, otherwise uses today.
    If a diary for the user+date exists, it will be updated; otherwise a new one will be created.

    Missing numeric/text fields will be left as null/blank or default values.
    """
    if request.method not in ("POST", "PUT", "PATCH"):
        return JsonResponse({"error": "Only POST/PUT/PATCH is allowed"}, status=405)

    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    try:
        data = json.loads(request.body.decode("utf-8"))
    except json.JSONDecodeError:
        return JsonResponse({"error": "Invalid JSON"}, status=400)

    # determine date
    date_str = data.get("date")
    if date_str:
        try:
            date_val = datetime.datetime.strptime(date_str, "%Y-%m-%d").date()
        except Exception:
            return JsonResponse({"error": "Invalid date format. Use YYYY-MM-DD."}, status=400)
    else:
        date_val = datetime.date.today()

    # Check if diary entry already exists for this user and date
    try:
        diary = Diary.objects.get(user=user, date=date_val)
        created = False
    except Diary.DoesNotExist:
        diary = Diary.objects.create(user=user, date=date_val)
        created = True

    # Helper to set decimal/int safely
    def set_decimal(field_name):
        if field_name in data and data.get(field_name) is not None:
            try:
                setattr(diary, field_name, Decimal(str(data.get(field_name))))
            except Exception:
                pass

    def set_int(field_name):
        if field_name in data and data.get(field_name) is not None:
            try:
                setattr(diary, field_name, int(data.get(field_name)))
            except Exception:
                pass

    # Glucose
    if "glucose_level" in data and data.get("glucose_level") is not None:
        try:
            diary.glucose_level = Decimal(str(data.get("glucose_level")))
        except Exception:
            return JsonResponse({"error": "Invalid glucose_level"}, status=400)
    if "glucose_unit" in data and data.get("glucose_unit"):
        diary.glucose_unit = data.get("glucose_unit")

    # Blood pressure
    set_int("systolic")
    set_int("diastolic")
    set_int("pulse_rate")

    # Weight and body fat
    set_decimal("weight")
    if "weight_unit" in data and data.get("weight_unit"):
        diary.weight_unit = data.get("weight_unit")
    if "body_fat_percentage" in data and data.get("body_fat_percentage") is not None:
        try:
            diary.body_fat_percentage = Decimal(str(data.get("body_fat_percentage")))
        except Exception:
            return JsonResponse({"error": "Invalid body_fat_percentage"}, status=400)

    # Diet / medication / notes
    if "diet" in data and data.get("diet") is not None:
        diary.diet = data.get("diet")
    if "medication" in data and data.get("medication") is not None:
        diary.medication = data.get("medication")
    if "notes" in data and data.get("notes") is not None:
        diary.notes = data.get("notes")

    # Exercise
    set_int("exercise_steps")
    if "exercise_time_minutes" in data and data.get("exercise_time_minutes") is not None:
        try:
            diary.exercise_time_minutes = int(data.get("exercise_time_minutes"))
        except Exception:
            return JsonResponse({"error": "Invalid exercise_time_minutes"}, status=400)

    diary.save()

    result = {
        "id": diary.id,
        "user": diary.user.username,
        "date": diary.date.isoformat(),
        "glucose_level": str(diary.glucose_level) if diary.glucose_level is not None else None,
        "glucose_unit": diary.glucose_unit,
        "systolic": diary.systolic,
        "diastolic": diary.diastolic,
        "pulse_rate": diary.pulse_rate,
        "weight": str(diary.weight) if diary.weight is not None else None,
        "weight_unit": diary.weight_unit,
        "body_fat_percentage": str(diary.body_fat_percentage) if diary.body_fat_percentage is not None else None,
        "diet": diary.diet,
        "medication": diary.medication,
        "exercise_steps": diary.exercise_steps,
        "exercise_time_minutes": diary.exercise_time_minutes,
        "notes": diary.notes,
        "created_at": diary.created_at.isoformat() if diary.created_at else None,
        "updated_at": diary.updated_at.isoformat() if diary.updated_at else None,
    }

    return JsonResponse({"diary": result, "created": created})

def get_diary(request, username: str):
    """Fetch a diary entry for a user. Optionally accepts `date` as query param (YYYY-MM-DD). If not provided, returns latest entry for user."""
    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    date_str = request.GET.get("date")
    if date_str:
        try:
            date_val = datetime.datetime.strptime(date_str, "%Y-%m-%d").date()
        except Exception:
            return JsonResponse({"error": "Invalid date format. Use YYYY-MM-DD."}, status=400)
        diaries = Diary.objects.filter(user=user, date=date_val).order_by('created_at')
    else:
        diaries = Diary.objects.filter(user=user).order_by('-date', 'created_at')

    if not diaries.exists():
        return JsonResponse({"error": "Diary not found"}, status=404)

    out = []
    for diary in diaries:
        out.append({
            "id": diary.id,
            "user": diary.user.username,
            "date": diary.date.isoformat(),
            "glucose_level": str(diary.glucose_level) if diary.glucose_level is not None else None,
            "glucose_unit": diary.glucose_unit,
            "systolic": diary.systolic,
            "diastolic": diary.diastolic,
            "pulse_rate": diary.pulse_rate,
            "weight": str(diary.weight) if diary.weight is not None else None,
            "weight_unit": diary.weight_unit,
            "body_fat_percentage": str(diary.body_fat_percentage) if diary.body_fat_percentage is not None else None,
            "diet": diary.diet,
            "medication": diary.medication,
            "exercise_steps": diary.exercise_steps,
            "exercise_time_minutes": diary.exercise_time_minutes,
            "notes": diary.notes,
            "created_at": diary.created_at.isoformat() if diary.created_at else None,
            "updated_at": diary.updated_at.isoformat() if diary.updated_at else None,
        })

    return JsonResponse({"diaries": out})


@csrf_exempt
def update_user(request, username: str):
    """Update profile fields for a user identified by username.

    Accepts JSON in request body. Allowed fields to update:
    - fullname, father_name, dob (YYYY-MM-DD), weight, height, phone_num, email, password

    Methods allowed: PUT, PATCH or POST (for convenience in testing).
    """
    if request.method not in ("PUT", "PATCH", "POST"):
        return JsonResponse({"error": "Only PUT, PATCH or POST is allowed"}, status=405)

    try:
        data = json.loads(request.body.decode("utf-8"))
    except json.JSONDecodeError:
        return JsonResponse({"error": "Invalid JSON"}, status=400)

    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)


    # Update username if provided (and ensure uniqueness)
    if "username" in data and data.get("username"):
        new_username = data.get("username")
        if new_username != user.username:
            if ProfileUser.objects.filter(username=new_username).exclude(pk=user.pk).exists():
                return JsonResponse({"error": "Username already exists"}, status=400)
            user.username = new_username

    # Update email uniqueness check if email provided
    if "email" in data and data.get("email") is not None:
        new_email = data.get("email")
        if new_email != user.email:
            if ProfileUser.objects.filter(email=new_email).exclude(pk=user.pk).exists():
                return JsonResponse({"error": "Email already exists"}, status=400)
            user.email = new_email

    # Simple string fields
    for fld in ("fullname", "father_name", "phone_num"):
        if fld in data and data.get(fld) is not None:
            setattr(user, fld, data.get(fld))

    # DOB
    if "dob" in data and data.get("dob") is not None:
        try:
            user.dob = datetime.datetime.strptime(data.get("dob"), "%Y-%m-%d").date()
        except Exception:
            return JsonResponse({"error": "Invalid date format for 'dob'. Use YYYY-MM-DD."}, status=400)

    # Numeric fields
    if "weight" in data and data.get("weight") is not None:
        try:
            user.weight = Decimal(str(data.get("weight")))
        except (InvalidOperation, ValueError):
            return JsonResponse({"error": "Invalid number for weight"}, status=400)

    if "height" in data and data.get("height") is not None:
        try:
            user.height = Decimal(str(data.get("height")))
        except (InvalidOperation, ValueError):
            return JsonResponse({"error": "Invalid number for height"}, status=400)

    # Password
    if "password" in data and data.get("password"):
        user.password = make_password(data.get("password"))

    user.save()

    updated = {
        "id": user.id,
        "username": user.username,
        "fullname": user.fullname,
        "father_name": user.father_name,
        "dob": user.dob.isoformat() if user.dob else None,
        "weight": str(user.weight) if user.weight is not None else None,
        "height": str(user.height) if user.height is not None else None,
        "phone_num": user.phone_num,
        "email": user.email,
        "created_at": user.created_at.isoformat() if user.created_at else None,
    }

    return JsonResponse({"user": updated})


@csrf_exempt
def upload_user_image(request, username: str):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    # accept multipart/form-data with key 'image' (file)
    image = request.FILES.get("image") or request.FILES.get("profile_image")
    if not image:
        return JsonResponse({"error": "No image file provided. Use multipart/form-data with key 'image'."}, status=400)

    # assign and save
    user.profile_image = image
    user.save()

    # try to return absolute URL if MEDIA_URL is configured
    try:
        url = request.build_absolute_uri(user.profile_image.url)
    except Exception:
        url = None

    return JsonResponse({"message": "Image uploaded", "image_url": url}, status=201)


def get_user_image(request, username: str):
    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    if not user.profile_image:
        return JsonResponse({"error": "User has no profile image"}, status=404)

    # serve file in development
    image_path = user.profile_image.path
    if not os.path.exists(image_path):
        return JsonResponse({"error": "Image file not found on server"}, status=404)

    mime_type, _ = mimetypes.guess_type(image_path)
    if not mime_type:
        mime_type = "application/octet-stream"

    try:
        return FileResponse(open(image_path, "rb"), content_type=mime_type)
    except Exception:
        raise Http404