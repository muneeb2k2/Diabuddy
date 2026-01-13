# chat/temp.py
import re
from google import genai
from decouple import config # Use decouple instead of os.getenv
from chat.RAG import create_prompt, get_context, get_embeddings

# Backwards compatibility with primary and fallback keys only
single_key = config("GEMINI_API_KEY", default="").strip()
# explicit fallback key variable
# support either GEMINI_API_KEY2 or GEMINI_API_KEY22 as fallback names
fallback_key = config("GEMINI_API_KEY2", default="").strip() or config("GEMINI_API_KEY22", default="").strip()

_keys = []
if single_key:
    _keys.append(single_key)
if fallback_key and fallback_key != single_key:
    _keys.append(fallback_key)

# Initialize clients for each key (keep order)
clients = []
for key in _keys:
    try:
        c = genai.Client(api_key=key)
        clients.append((key, c))
    except Exception as e:
        print(f"Failed to init Gemini client for key starting {key[:6]}...: {e}")


def _generate_with_clients(prompt: str):
    """Try each initialized Gemini client in order. Return text on first success, None if all fail."""
    for key, c in clients:
        print(f"Trying Gemini key {key[:6]}...")
        try:
            response = c.models.generate_content(
                model="gemini-2.0-flash",
                contents=prompt,
            )

            # Quick success check
            if getattr(response, 'text', None):
                return response.text.strip()

            # If SDK returned an object without `text`, stringify and inspect for errors
            resp_str = str(response)
            if 'RESOURCE_EXHAUSTED' in resp_str or '429' in resp_str or 'quota' in resp_str.lower():
                print(f"Gemini key {key[:6]}... reported quota/limit: {resp_str}")
                continue

            # no usable text found; try next key
            print(f"Gemini key {key[:6]}... returned no text; trying next key")

        except Exception as e:
            # If an exception indicates quota or limits, try next key
            err = str(e)
            print(f"Gemini key {key[:6]}... generation exception: {err}")
            if 'RESOURCE_EXHAUSTED' in err or '429' in err or 'quota' in err.lower():
                print(f"Quota/limit detected for key {key[:6]}..., switching to next key if available")
                continue
            # for other exceptions, also continue to next key but log
            continue
    return None


def _fallback_answer_from_context(user_input: str) -> str:
    """Return a simple answer assembled from the top context items if no model is available."""
    try:
        vec = get_embeddings(user_input)
        contexts = get_context(vec)
        if not contexts:
            return "I don't have enough information in the knowledge base to answer that."

        # Prefer the top answer; if multiple, join them concisely
        top_answers = [c.get("answer") or c.get("text") for c in contexts[:3]]
        top_answers = [t for t in top_answers if t]
        if not top_answers:
            return "No answer available in the retrieved context."
        # Return the most relevant answer (first) and mention it's from knowledge base
        return f"Based on my knowledge base: {top_answers[0]}"
    except Exception as e:
        print(f"Fallback context error: {e}")
        return "I couldn't retrieve an answer right now. Please try again later."


def get_response(user_input: str) -> str:
    try:
        prompt = create_prompt(user_input)

        # If any Gemini clients are configured, try them in order
        if clients:
            generated = _generate_with_clients(prompt)
            if generated is not None:
                return generated

        # Fallback: return a concise answer from the retrieved context
        return _fallback_answer_from_context(user_input)

    except Exception as e:
        print(f"Error in get_response: {str(e)}")
        return "I encountered an error. Please try again later."