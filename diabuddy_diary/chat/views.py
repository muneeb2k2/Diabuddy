"""
100% Local RAG Chatbot - No API keys needed!
Works on 8GB RAM with Ollama
"""

from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods
import json
import ollama
from .RAG import create_prompt

# Choose your model (all work on 8GB RAM)
MODEL_NAME = "phi3:mini"  # Recommended
# MODEL_NAME = "llama3.2:3b"  # Best quality
# MODEL_NAME = "gemma:2b"  # Fastest


@csrf_exempt
@require_http_methods(["POST"])
def chat(request):
    """
    Main chat endpoint - 100% local, no API keys!
    """
    try:
        # Parse request
        data = json.loads(request.body)
        user_message = data.get("message", "").strip()
        
        if not user_message:
            return JsonResponse({
                "error": "Empty message"
            }, status=400)
        
        # Step 1: Build RAG prompt with context (local embeddings + Qdrant)
        prompt = create_prompt(user_message)
        
        # Step 2: Generate response with LOCAL Ollama (no API key!)
        response = ollama.chat(
            model=MODEL_NAME,
            messages=[{
                'role': 'user',
                'content': prompt
            }],
            options={
                'temperature': 0.7,  # Creativity level (0-1)
                'num_predict': 512,  # Max tokens in response
            }
        )
        
        # Extract response text
        bot_response = response['message']['content']
        
        return JsonResponse({
            "response": bot_response,
            "model": MODEL_NAME,
            "mode": "local"
        })
        
    except ollama.ResponseError as e:
        # Ollama-specific errors
        if "model not found" in str(e).lower():
            return JsonResponse({
                "error": f"Model '{MODEL_NAME}' not found. Run: ollama pull {MODEL_NAME}"
            }, status=500)
        else:
            return JsonResponse({
                "error": f"Ollama error: {str(e)}"
            }, status=500)
    
    except Exception as e:
        return JsonResponse({
            "error": f"Server error: {str(e)}"
        }, status=500)


@require_http_methods(["GET"])
def health_check(request):
    """
    Check if Ollama is running and model is available
    """
    try:
        # Try to list models
        models = ollama.list()
        model_names = [m['name'] for m in models.get('models', [])]
        
        is_ready = MODEL_NAME in model_names or any(MODEL_NAME in name for name in model_names)
        
        return JsonResponse({
            "status": "healthy" if is_ready else "model_missing",
            "ollama_running": True,
            "model_configured": MODEL_NAME,
            "model_available": is_ready,
            "available_models": model_names
        })
        
    except Exception as e:
        return JsonResponse({
            "status": "unhealthy",
            "ollama_running": False,
            "error": str(e),
            "hint": "Is Ollama running? Try: ollama serve"
        }, status=500)


# Optional: Streaming response for real-time chat
@csrf_exempt
@require_http_methods(["POST"])
def chat_stream(request):
    """
    Streaming chat endpoint - shows response as it's generated
    """
    from django.http import StreamingHttpResponse
    
    try:
        data = json.loads(request.body)
        user_message = data.get("message", "").strip()
        
        if not user_message:
            return JsonResponse({"error": "Empty message"}, status=400)
        
        prompt = create_prompt(user_message)
        
        def generate():
            """Generator for streaming response"""
            try:
                stream = ollama.chat(
                    model=MODEL_NAME,
                    messages=[{'role': 'user', 'content': prompt}],
                    stream=True,
                    options={'temperature': 0.7}
                )
                
                for chunk in stream:
                    content = chunk['message']['content']
                    yield f"data: {json.dumps({'chunk': content})}\n\n"
                
                yield f"data: {json.dumps({'done': True})}\n\n"
                
            except Exception as e:
                yield f"data: {json.dumps({'error': str(e)})}\n\n"
        
        return StreamingHttpResponse(
            generate(),
            content_type='text/event-stream'
        )
        
    except Exception as e:
        return JsonResponse({"error": str(e)}, status=500)
# chat/views.py
import json
import datetime
from decimal import Decimal, InvalidOperation

from django.http import JsonResponse, HttpResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods
from chat.temp import get_response
from django.contrib.auth.hashers import make_password, check_password
from django.contrib.auth import logout
from django.http import FileResponse, Http404
from django.conf import settings
import os
import mimetypes
import jwt
import random
import secrets
from django.core.mail import send_mail
from django.utils import timezone
from datetime import timedelta
import traceback
from django.db import transaction

from .temp import get_response
from .models import ProfileUser
from .models import Diary
from .models import EmailOTP
import re



@csrf_exempt
@require_http_methods(["POST"])
def chat_view(request):
    """
    Main chat endpoint.
    Accepts POST requests with user message and returns bot response.
    
    Expected JSON body:
    {
        "message": "user's question here"
    }
    
    Returns:
    {
        "response": "bot's answer",
        "status": "success"
    }
    """
    try:
        # Parse request body
        body = json.loads(request.body.decode('utf-8'))
        # Accept multiple common keys from various clients (message, query, text)
        raw_msg = body.get('message') or body.get('query') or body.get('text') or ''
        user_message = raw_msg.strip() if isinstance(raw_msg, str) else ''
        
        # Validate input
        if not user_message:
            # Help client debugging by returning which keys were received (development only)
            received = list(body.keys()) if isinstance(body, dict) else []
            return JsonResponse({
                'error': 'Message cannot be empty',
                'status': 'error',
                'received_keys': received,
                'hint': "Send JSON with key 'message' (or 'query'/'text')"
            }, status=400)
        
        # Get bot response using RAG + Gemini
        bot_response = get_response(user_message)
        
        # Return success response
        return JsonResponse({
            'response': bot_response,
            'status': 'success'
        }, status=200)
    
    except json.JSONDecodeError:
        return JsonResponse({
            'error': 'Invalid JSON in request body',
            'status': 'error'
        }, status=400)
    
    except Exception as e:
        print(f"Error in chat_view: {str(e)}")
        return JsonResponse({
            'error': 'Internal server error',
            'status': 'error',
            'details': str(e)
        }, status=500)

@require_http_methods(["GET"])
def show_hello(request):
    """
    Test endpoint to verify API is working.
    """
    return JsonResponse({
        'message': 'Hello! Chatbot API is running.',
        'endpoints': {
            'chat': '/chat/ (POST)',
            'test': '/muneeb/ (GET)'
        },
        'status': 'success'
    })


@csrf_exempt
@require_http_methods(["POST"])
def chat_stream_view(request):
    """
    Streaming chat endpoint (optional, for real-time responses).
    This is more advanced and requires additional setup.
    """
    try:
        from django.http import StreamingHttpResponse
        from chat.temp import get_response_streaming
        
        body = json.loads(request.body.decode('utf-8'))
        user_message = body.get('message', '').strip()
        
        if not user_message:
            return JsonResponse({
                'error': 'Message cannot be empty'
            }, status=400)
        
        def response_generator():
            for chunk in get_response_streaming(user_message):
                yield f"data: {json.dumps({'chunk': chunk})}\n\n"
        
        return StreamingHttpResponse(
            response_generator(),
            content_type='text/event-stream'
        )
    
    except Exception as e:
        return JsonResponse({
            'error': str(e)
        }, status=500)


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

    # Also set a client-visible cookie so browser frontends can pick up session state
    try:
        resp = JsonResponse({"token": token, "user": user_data})
        # Allow JavaScript access for quick test flows; consider HttpOnly=True in production
        resp.set_cookie('auth_token', token, max_age=30*24*3600, samesite='Lax', httponly=False)
        resp.set_cookie('auth_user', json.dumps(user_data), max_age=30*24*3600, samesite='Lax', httponly=False)
        return resp
    except Exception:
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
def send_forgot_password_otp(request):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    # Accept JSON or form-encoded POSTs for flexibility
    try:
        body = json.loads(request.body.decode("utf-8")) if request.body else {}
    except Exception:
        body = {}

    # Debug: log incoming request details
    try:
        if getattr(settings, "DEBUG", False):
            remote = request.META.get('REMOTE_ADDR') or request.META.get('HTTP_X_FORWARDED_FOR')
            print(f"[OTP-SEND] Request from={remote} body={body}")
    except Exception:
        pass

    email = request.POST.get("email") or body.get("email")
    # optional strict mode: if true, return error when email not found
    strict_raw = request.POST.get("strict") or body.get("strict")
    strict = False
    if strict_raw is not None:
        if isinstance(strict_raw, bool):
            strict = strict_raw
        else:
            strict = str(strict_raw).lower() in ("1", "true", "yes")
    if not email:
        return JsonResponse({"error": "Missing 'email'"}, status=400)

    try:
        user = ProfileUser.objects.get(email=email)
    except ProfileUser.DoesNotExist:
        if strict:
            return JsonResponse({"error": "User with this email does not exist"}, status=404)
        # For non-strict mode, do not reveal whether the email exists.
        return JsonResponse({"message": "If the email exists, an OTP has been sent."})

    # Resend cooldown: check latest unused OTP for this user
    last_otp = EmailOTP.objects.filter(user=user, is_used=False).order_by('-created_at').first()
    if last_otp and not last_otp.is_expired():
        # remaining seconds until expiry
        remaining = int((last_otp.created_at + timedelta(seconds=60) - timezone.now()).total_seconds())
        if remaining < 0:
            remaining = 0
        resp = {"message": "OTP already sent. Try again later.", "retry_after_seconds": remaining}
        try:
            if getattr(settings, "DEBUG", False):
                resp["otp"] = last_otp.otp
                print(f"[OTP-SEND] Reusing recent OTP id={last_otp.id} otp={last_otp.otp} remaining={remaining}s")
        except Exception:
            pass
        return JsonResponse(resp, status=429)

    # generate 6-digit otp using the `secrets` module for cryptographic randomness
    otp = f"{secrets.randbelow(900000) + 100000:06d}"

    otp_obj = EmailOTP.objects.create(user=user, otp=otp)

    from_email = getattr(settings, "DEFAULT_FROM_EMAIL", "noreply@diabuddy.com")
    try:
        send_mail(
            subject="DiaBuddy Diary - OTP Verification",
            message=f"Your OTP is {otp}. It is valid for 60 seconds.",
            from_email=from_email,
            recipient_list=[email],
            fail_silently=False,
        )
    except Exception as e:
        # Log but don't expose internal error to client
        print(f"Failed to send OTP email: {e}")

    # Always log OTP on the server for debugging (include DB id)
    try:
        print(f"[OTP DEBUG] Created EmailOTP id={getattr(otp_obj, 'id', 'unknown')} for {email}: {otp}")
    except Exception:
        pass

    # In development, return the OTP in the response to make testing easier
    if getattr(settings, "DEBUG", False):
        return JsonResponse({"message": "OTP sent", "otp": otp})

    return JsonResponse({"message": "If the email exists, an OTP has been sent."})


@require_http_methods(["GET"])
def forgot_password_debug_page(request):
    """Simple debug HTML page to POST email and show result (uses fetch to POST JSON)."""
    html = """
    <!doctype html>
    <html>
    <head><meta charset="utf-8"><title>Forgot Password - Debug</title></head>
    <body>
        <h2>Forgot Password - Send OTP (Debug)</h2>
        <label>Email: <input id="email" type="email" value=""/></label>
        <label><input id="strict" type="checkbox"/> Strict (return error if email not found)</label>
        <button id="send">Send OTP</button>
        <pre id="out"></pre>
        <script>
            document.getElementById('send').onclick = async function(){
                const email = document.getElementById('email').value;
                const out = document.getElementById('out');
                out.textContent = 'Sending...';
                try{
                    const strict = document.getElementById('strict').checked;
                    const res = await fetch('/api/auth/forgot-password/send-otp/', {
                        method: 'POST',
                        headers: {'Content-Type': 'application/json'},
                        body: JSON.stringify({email, strict})
                    });
                    const j = await res.json();
                    out.textContent = JSON.stringify(j, null, 2);
                }catch(err){
                    out.textContent = String(err);
                }
            };
        </script>
    </body>
    </html>
    """
    return HttpResponse(html, content_type='text/html')


@require_http_methods(["GET"])
def get_latest_otp_debug(request):
    """Debug-only endpoint to return the latest unused OTP for an email.

    Usage (development only): /api/auth/forgot-password/latest-otp/?email=you@example.com
    Returns JSON {"otp": "123456"} when DEBUG=True and an unused OTP exists.
    """
    if not getattr(settings, "DEBUG", False):
        return JsonResponse({"error": "Not available"}, status=404)

    email = request.GET.get("email")
    if not email:
        return JsonResponse({"error": "Missing 'email' query parameter"}, status=400)

    try:
        user = ProfileUser.objects.get(email=email)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    otp_obj = EmailOTP.objects.filter(user=user, is_used=False).order_by('-created_at').first()
    if not otp_obj:
        return JsonResponse({"message": "No unused OTP found"}, status=404)

    return JsonResponse({"otp": otp_obj.otp, "id": otp_obj.id, "is_used": otp_obj.is_used, "created_at": otp_obj.created_at.isoformat()})


@csrf_exempt
def verify_forgot_password_otp(request):
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)
    # Accept JSON or form-encoded POSTs
    try:
        body = json.loads(request.body.decode("utf-8")) if request.body else {}
    except Exception:
        body = {}

    email = request.POST.get("email") or body.get("email")
    otp = request.POST.get("otp") or body.get("otp")
    # normalize otp to string (clients may send int)
    if otp is not None:
        otp = str(otp).strip()
    if not email or not otp:
        return JsonResponse({"error": "Missing 'email' or 'otp'"}, status=400)

    try:
        user = ProfileUser.objects.get(email=email)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "Invalid email or OTP"}, status=400)

    # Debug logging to help diagnose verification issues
    try:
        if getattr(settings, "DEBUG", False):
            print(f"[OTP-VERIFY] Received verify request for email={email} otp={otp}")
    except Exception:
        pass

    # Look up the most recent matching unused OTP deterministically
    otp_obj = EmailOTP.objects.filter(user=user, otp=otp, is_used=False).order_by('-created_at').first()
    if otp_obj:
        try:
            print(f"[OTP-VERIFY] Found OTP obj id={otp_obj.id} created_at={otp_obj.created_at} is_used={otp_obj.is_used}")
        except Exception:
            pass
    else:
        # Not found as unused — provide extra debug info when DEBUG=True
        try:
            recent = EmailOTP.objects.filter(user=user).order_by('-created_at')[:10]
            print(f"[OTP-VERIFY] No matching UNUSED OTP found for email={email} value={otp}. Recent OTPs:")
            for o in recent:
                print(f"   id={o.id} otp={o.otp} is_used={o.is_used} created_at={o.created_at}")
            if getattr(settings, "DEBUG", False):
                # also check if there is a matching OTP that was already used or expired
                match = EmailOTP.objects.filter(user=user, otp=otp).order_by('-created_at').first()
                if match:
                    status = 'used' if match.is_used else 'unused'
                    expired = match.is_expired()
                    print(f"[OTP-VERIFY] Matching OTP found (id={match.id}) status={status} expired={expired}")
                    if match.is_used:
                        return JsonResponse({"error": "OTP already used"}, status=400)
                    if expired:
                        return JsonResponse({"error": "OTP expired"}, status=400)
        except Exception:
            pass
        return JsonResponse({"error": "Invalid OTP"}, status=400)

    if otp_obj.is_expired():
        return JsonResponse({"error": "OTP expired"}, status=400)

    otp_obj.mark_used()

    # OTP verified successfully. Issue JWT and return user data (behave like login)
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
    # Also set a client-visible cookie so browser frontends can pick up session state
    try:
        resp = JsonResponse({"token": token, "user": user_data})
        resp.set_cookie('auth_token', token, max_age=30*24*3600, samesite='Lax', httponly=False)
        resp.set_cookie('auth_user', json.dumps(user_data), max_age=30*24*3600, samesite='Lax', httponly=False)
        return resp
    except Exception:
        return JsonResponse({"token": token, "user": user_data})


@csrf_exempt
def reset_password_with_otp(request):
    """Reset password using a token issued after OTP verification.

    Expects POST JSON: { "email": ..., "token": ..., "newPassword": ..., "confirmPassword": ... }
    The token may also be provided in the `Authorization: Bearer <token>` header.
    """
    if request.method != "POST":
        return JsonResponse({"error": "Only POST is allowed"}, status=405)

    try:
        body = json.loads(request.body.decode("utf-8")) if request.body else {}
    except Exception:
        body = {}

    email = request.POST.get("email") or body.get("email")
    new_pw = request.POST.get("newPassword") or body.get("newPassword")
    confirm_pw = request.POST.get("confirmPassword") or body.get("confirmPassword")

    # Token from header or body
    auth_header = request.META.get("HTTP_AUTHORIZATION", "")
    token = None
    if auth_header:
        parts = auth_header.split()
        if len(parts) == 2 and parts[0].lower() == "bearer":
            token = parts[1]
        elif len(parts) == 1:
            token = parts[0]
    if not token:
        token = body.get("token") or request.POST.get("token")

    if not email or not token or not new_pw or not confirm_pw:
        return JsonResponse({"error": "Missing required fields"}, status=400)

    if new_pw != confirm_pw:
        return JsonResponse({"error": "Passwords do not match"}, status=400)

    pw_pattern = r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$'
    if not re.match(pw_pattern, new_pw):
        return JsonResponse({"error": "New password does not meet complexity requirements"}, status=400)

    try:
        payload = jwt.decode(token, settings.SECRET_KEY, algorithms=["HS256"])
    except Exception as e:
        return JsonResponse({"error": "Invalid or expired token"}, status=401)

    user_id = payload.get("user_id") or payload.get("id") or payload.get("sub")
    if not user_id:
        return JsonResponse({"error": "Token does not contain user identifier"}, status=401)

    try:
        user = ProfileUser.objects.get(pk=user_id)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    # Ensure token email matches provided email (extra safety)
    token_email = payload.get("email")
    if token_email and token_email != email:
        return JsonResponse({"error": "Token does not match email"}, status=401)

    # Update password
    try:
        old_username = user.username
        old_email = user.email
        user.password = make_password(new_pw)
        user.save()
        # mark any unused OTPs as used
        EmailOTP.objects.filter(user=user, is_used=False).update(is_used=True)

        # generate fresh JWT to return and set cookie
        payload = {
            "user_id": user.id,
            "username": user.username,
            "email": user.email,
            "exp": datetime.datetime.utcnow() + datetime.timedelta(days=30),
            "iat": datetime.datetime.utcnow(),
        }
        new_token = jwt.encode(payload, settings.SECRET_KEY, algorithm="HS256")

        # Send confirmation email (includes username/email and new password per request)
        try:
            from_email = getattr(settings, "DEFAULT_FROM_EMAIL", "noreply@diabuddy.com")
            send_mail(
                subject="DiaBuddy Diary - Password Changed",
                message=(f"Your password has been changed for account:\n\n"
                         f"Username: {old_username}\n"
                         f"Email: {old_email}\n\n"
                         f"New password: {new_pw}\n\n"
                         f"If you did not request this change, contact support immediately."),
                from_email=from_email,
                recipient_list=[old_email],
                fail_silently=True,
            )
        except Exception:
            pass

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

        try:
            resp = JsonResponse({"message": "Password changed successfully", "token": new_token, "user": user_data})
            resp.set_cookie('auth_token', new_token, max_age=30*24*3600, samesite='Lax', httponly=False)
            resp.set_cookie('auth_user', json.dumps(user_data), max_age=30*24*3600, samesite='Lax', httponly=False)
            return resp
        except Exception:
            return JsonResponse({"message": "Password changed successfully", "token": new_token, "user": user_data})

    except Exception as e:
        return JsonResponse({"error": f"Failed to update password: {str(e)}"}, status=500)
    # Also set a client-visible cookie so browser frontends can pick up session state
    try:
        resp = JsonResponse({"token": token, "user": user_data})
        resp.set_cookie('auth_token', token, max_age=30*24*3600, samesite='Lax', httponly=False)
        resp.set_cookie('auth_user', json.dumps(user_data), max_age=30*24*3600, samesite='Lax', httponly=False)
        return resp
    except Exception:
        return JsonResponse({"token": token, "user": user_data})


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

    # Dev-only debug: log raw incoming body for POSTs to help trace client payloads
    try:
        raw_body = request.body.decode('utf-8')
    except Exception:
        raw_body = '<could not decode body>'
    print(f"[DIARY POST] username={username} raw_body={raw_body}")

    # --- Diary create/update logic moved here (was accidentally nested inside _format_datetime_for_client) ---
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

    # Always create a new diary entry on POST so each save becomes a separate row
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

    # Dev-only debug: confirm what was created/updated in server logs
    try:
        print(f"[DIARY CREATED] id={diary.id} user={diary.user.username} date={diary.date} created={created} created_at={diary.created_at} updated_at={diary.updated_at}")
    except Exception:
        pass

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
        # If client provided tz offset (minutes), include client-local ISO timestamps
        "created_at_local": _format_datetime_for_client(diary.created_at, request, data) if diary.created_at else None,
        "updated_at_local": _format_datetime_for_client(diary.updated_at, request, data) if diary.updated_at else None,
    }

    # Also include current diaries list so frontend can refresh from POST response
    try:
        diaries_qs = Diary.objects.filter(user=user).order_by('-date', '-created_at')
        diaries_out = []
        for d in diaries_qs:
            diaries_out.append({
                "id": d.id,
                "user": d.user.username,
                "date": d.date.isoformat(),
                "glucose_level": str(d.glucose_level) if d.glucose_level is not None else None,
                "glucose_unit": d.glucose_unit,
                "systolic": d.systolic,
                "diastolic": d.diastolic,
                "pulse_rate": d.pulse_rate,
                "weight": str(d.weight) if d.weight is not None else None,
                "weight_unit": d.weight_unit,
                "body_fat_percentage": str(d.body_fat_percentage) if d.body_fat_percentage is not None else None,
                "diet": d.diet,
                "medication": d.medication,
                "exercise_steps": d.exercise_steps,
                "exercise_time_minutes": d.exercise_time_minutes,
                "notes": d.notes,
                "created_at": d.created_at.isoformat() if d.created_at else None,
                "updated_at": d.updated_at.isoformat() if d.updated_at else None,
                "created_at_local": _format_datetime_for_client(d.created_at, request, data) if d.created_at else None,
                "updated_at_local": _format_datetime_for_client(d.updated_at, request, data) if d.updated_at else None,
            })
    except Exception:
        diaries_out = []

    status_code = 201 if created else 200
    return JsonResponse({"diary": result, "created": created, "diaries": diaries_out}, status=status_code)

def _format_datetime_for_client(dt_obj, request, body_data=None):
    """Format an aware datetime to client local time if client provides an offset in minutes.

    Checks, in order:
      - HTTP header `X-TZ-Offset-Minutes` (signed integer minutes)
      - JSON body key `tz_offset` (minutes)
      - Query param `tz_offset` (minutes)

    If no offset provided, returns the original ISO timestamp (UTC-aware).
    """
    if not dt_obj:
        return None
    # prefer header
    offset = None
    try:
        hdr = request.META.get('HTTP_X_TZ_OFFSET_MINUTES')
        if hdr is not None:
            offset = int(hdr)
    except Exception:
        offset = None

    if offset is None and body_data is not None:
        try:
            v = body_data.get('tz_offset')
            if v is not None:
                offset = int(v)
        except Exception:
            offset = None

    if offset is None:
        try:
            qp = request.GET.get('tz_offset')
            if qp is not None:
                offset = int(qp)
        except Exception:
            offset = None

    # Return UTC ISO if no client offset provided
    if offset is None:
        return dt_obj.isoformat()

    # Build tzinfo from offset minutes and convert
    try:
        tzinfo = datetime.timezone(datetime.timedelta(minutes=offset))
        local_dt = dt_obj.astimezone(tzinfo)
        return local_dt.isoformat()
    except Exception:
        return dt_obj.isoformat()

    # (Removed misplaced diary-handling code from inside this helper)

def get_diary(request, username: str):
    """Fetch a diary entry for a user. Optionally accepts `date` as query param (YYYY-MM-DD). If not provided, returns latest entry for user.

    This wrapper adds robust error logging and returns JSON error payloads instead of Django's HTML error pages.
    """
    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    try:
        date_str = request.GET.get("date")
        if date_str:
            try:
                date_val = datetime.datetime.strptime(date_str, "%Y-%m-%d").date()
            except Exception:
                return JsonResponse({"error": "Invalid date format. Use YYYY-MM-DD."}, status=400)
            # show newest first for the requested date
            diaries = Diary.objects.filter(user=user, date=date_val).order_by('-created_at')
        else:
            # order by date desc, then newest created first so recent entries appear at top
            diaries = Diary.objects.filter(user=user).order_by('-date', '-created_at')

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
                "created_at_local": _format_datetime_for_client(diary.created_at, request) if diary.created_at else None,
                "updated_at_local": _format_datetime_for_client(diary.updated_at, request) if diary.updated_at else None,
            })

        return JsonResponse({"diaries": out})
    except Exception as e:
        # Log full traceback to server console to aid debugging and return JSON error
        traceback.print_exc()
        return JsonResponse({"error": "Internal server error", "details": str(e)}, status=500)


def classify_glucose(value):
    """Classify glucose level into Good, Moderate, or Poor"""
    if value < 80 or value > 180:
        return "Poor"
    elif 131 <= value <= 180:
        return "Moderate"
    else:  # 80-130
        return "Good"


def classify_blood_pressure(systolic, diastolic):
    """Classify blood pressure into Good, Moderate, or Poor (considering both systolic and diastolic)"""
    if systolic is None and diastolic is None:
        return "Unknown"
    
    # Poor: if either systolic >= 140 or diastolic >= 90
    if (systolic is not None and systolic >= 140) or (diastolic is not None and diastolic >= 90):
        return "Poor"
    # Moderate: if either systolic 120-139 or diastolic 80-89
    elif (systolic is not None and 120 <= systolic <= 139) or (diastolic is not None and 80 <= diastolic <= 89):
        return "Moderate"
    # Good: both systolic < 120 and diastolic < 80
    else:
        return "Good"


def classify_heart_rate(value):
    """Classify heart rate into Good, Moderate, or Poor"""
    if value < 60 or value > 110:
        return "Poor"
    elif 91 <= value <= 110:
        return "Moderate"
    else:  # 60-90
        return "Good"


def classify_steps(value):
    """Classify steps into Good, Moderate, or Poor"""
    if value < 5000:
        return "Poor"
    elif 5000 <= value <= 9999:
        return "Moderate"
    else:  # 10000+
        return "Good"


def classify_exercise(value):
    """Classify exercise time into Good, Moderate, or Poor"""
    if value < 15:
        return "Poor"
    elif 15 <= value <= 30:
        return "Moderate"
    else:  # > 30
        return "Good"


def get_metrics(request, username: str):
    """Fetch time-series metric data for a user.

    Query params:
      metrics: comma-separated list (glucose,pressure,heart_rate,steps,exercise)
      start: YYYY-MM-DD (inclusive)
      end: YYYY-MM-DD (inclusive)
    """
    try:
        user = ProfileUser.objects.get(username=username)
    except ProfileUser.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

    metrics_param = request.GET.get("metrics", "glucose,pressure,heart_rate,steps,exercise")
    metrics = [m.strip().lower() for m in metrics_param.split(",") if m.strip()]

    start_str = request.GET.get("start")
    end_str = request.GET.get("end")
    try:
        start_date = datetime.datetime.strptime(start_str, "%Y-%m-%d").date() if start_str else None
        end_date = datetime.datetime.strptime(end_str, "%Y-%m-%d").date() if end_str else None
    except Exception:
        return JsonResponse({"error": "Invalid date format for start/end. Use YYYY-MM-DD."}, status=400)

    qs = Diary.objects.filter(user=user)
    if start_date:
        qs = qs.filter(date__gte=start_date)
    if end_date:
        qs = qs.filter(date__lte=end_date)
    qs = qs.order_by("date")

    result = {"metrics": {}}

    if "glucose" in metrics:
        arr = []
        for d in qs:
            if d.glucose_level is not None:
                try:
                    val = float(d.glucose_level)
                except Exception:
                    continue
                category = classify_glucose(val)
                arr.append({
                    "date": d.date.isoformat(),
                    "value": val,
                    "unit": d.glucose_unit or "mg/dL",
                    "category": category
                })
        result["metrics"]["glucose"] = arr

    if "pressure" in metrics:
        arr = []
        for d in qs:
            if d.systolic is not None or d.diastolic is not None:
                category = classify_blood_pressure(d.systolic, d.diastolic)
                arr.append({
                    "date": d.date.isoformat(),
                    "systolic": d.systolic,
                    "diastolic": d.diastolic,
                    "unit": "mmHg",
                    "category": category
                })
        result["metrics"]["pressure"] = arr

    if "heart_rate" in metrics or "heartrate" in metrics:
        arr = []
        for d in qs:
            if d.pulse_rate is not None:
                category = classify_heart_rate(d.pulse_rate)
                arr.append({
                    "date": d.date.isoformat(),
                    "value": d.pulse_rate,
                    "unit": "bpm",
                    "category": category
                })
        result["metrics"]["heart_rate"] = arr

    if "steps" in metrics:
        arr = []
        for d in qs:
            if d.exercise_steps is not None:
                category = classify_steps(d.exercise_steps)
                arr.append({
                    "date": d.date.isoformat(),
                    "value": d.exercise_steps,
                    "unit": "steps",
                    "category": category
                })
        result["metrics"]["steps"] = arr

    if "exercise" in metrics:
        arr = []
        for d in qs:
            if d.exercise_time_minutes is not None:
                category = classify_exercise(d.exercise_time_minutes)
                arr.append({
                    "date": d.date.isoformat(),
                    "value": d.exercise_time_minutes,
                    "unit": "min",
                    "category": category
                })
        result["metrics"]["exercise"] = arr

    return JsonResponse(result)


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