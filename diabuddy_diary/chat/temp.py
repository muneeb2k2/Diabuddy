# chat/ai.py
import os
from google import genai

GEMINI_API_KEY = "AIzaSyBQGEtqNWD8et1togqStVRK_tr1OV_Ld-Y"

if not GEMINI_API_KEY:
    raise RuntimeError("GEMINI_API_KEY is not set in environment variables")

client = genai.Client(api_key=GEMINI_API_KEY)

def get_response(prompt: str) -> str:
    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=prompt,
    )
    # Adjust if the library returns content differently
    return response.text
