# chat/temp.py
import os
from google import genai
from chat.rag import create_prompt

GEMINI_API_KEY = "AIzaSyBQGEtqNWD8et1togqStVRK_tr1OV_Ld-Y"

if not GEMINI_API_KEY:
    raise RuntimeError("GEMINI_API_KEY is not set in environment variables")

client = genai.Client(api_key=GEMINI_API_KEY)

def get_response(user_input: str) -> str:
    prompt = create_prompt(user_input)  # <-- RAG happens here
    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=prompt,
    )
    return response.text


