# chat/rag.py
from __future__ import annotations

import json
import os
from typing import Any, Dict, List, Optional

import requests
from google import genai
from google.genai import types


# ----------------------------
# Configuration (env-driven)
# ----------------------------
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY") or os.getenv("GOOGLE_API_KEY")
EMBED_MODEL = os.getenv("GEMINI_EMBED_MODEL", "gemini-embedding-001")
# Gemini embedding model supports output_dimensionality; recommended: 768/1536/3072. :contentReference[oaicite:2]{index=2}
EMBED_DIM = int(os.getenv("GEMINI_EMBED_DIM", "768"))

# Qdrant
QDRANT_URL = os.getenv("QDRANT_URL", "http://localhost:6333").rstrip("/")
QDRANT_API_KEY = os.getenv("QDRANT_API_KEY", "")
QDRANT_COLLECTION = os.getenv("QDRANT_COLLECTION", "default")
QDRANT_TOP_K = int(os.getenv("QDRANT_TOP_K", "5"))
QDRANT_SCORE_THRESHOLD = float(os.getenv("QDRANT_SCORE_THRESHOLD", "0.0"))

# Payload extraction
QDRANT_TEXT_KEY = os.getenv("QDRANT_TEXT_KEY", "text")
QDRANT_SOURCE_KEY = os.getenv("QDRANT_SOURCE_KEY", "source")

# Prompt formatting
RAG_MAX_CONTEXT_CHARS = int(os.getenv("RAG_MAX_CONTEXT_CHARS", "8000"))


def _gemini_client() -> genai.Client:
    """
    Creates a Gemini Developer API client.
    The Google Gen AI SDK reads GEMINI_API_KEY/GOOGLE_API_KEY from env too,
    but we pass it explicitly for clarity.
    """
    if not GEMINI_API_KEY:
        raise RuntimeError(
            "Missing GEMINI_API_KEY (or GOOGLE_API_KEY). Set it in environment variables."
        )
    return genai.Client(api_key=GEMINI_API_KEY)


def _qdrant_headers() -> Dict[str, str]:
    headers = {"Content-Type": "application/json"}
    # Qdrant uses `api-key` header for API key auth. :contentReference[oaicite:3]{index=3}
    if QDRANT_API_KEY:
        headers["api-key"] = QDRANT_API_KEY
    return headers


def _safe_json_loads(maybe_json: str) -> Optional[dict]:
    try:
        return json.loads(maybe_json)
    except Exception:
        return None


def get_embeddings(prompt: str) -> list:
    """
    Returns a single embedding vector (list[float]) for the given prompt.
    Uses task_type=RETRIEVAL_QUERY for best retrieval performance. :contentReference[oaicite:4]{index=4}
    """
    client = _gemini_client()

    resp = client.models.embed_content(
        model=EMBED_MODEL,
        contents=prompt,
        config=types.EmbedContentConfig(
            task_type="RETRIEVAL_QUERY",
            output_dimensionality=EMBED_DIM,
        ),
    )

    # resp.embeddings is a list; each embedding object has `.values`. :contentReference[oaicite:5]{index=5}
    if not getattr(resp, "embeddings", None):
        raise RuntimeError("Gemini embed_content returned no embeddings")

    emb_obj = resp.embeddings[0]
    values = getattr(emb_obj, "values", None)
    if values is None:
        # Fallback if SDK shape changes
        if isinstance(emb_obj, dict) and "values" in emb_obj:
            values = emb_obj["values"]
        else:
            raise RuntimeError(f"Unexpected embedding object shape: {type(emb_obj)}")

    return list(values)


def get_context(vector: list) -> list:
    """
    Queries Qdrant for the nearest neighbors of the given vector.
    Returns a list of context strings (top-k), extracted from payload.
    Uses /collections/{collection}/points/search. :contentReference[oaicite:6]{index=6}
    """
    url = f"{QDRANT_URL}/collections/{QDRANT_COLLECTION}/points/search"
    body: Dict[str, Any] = {
        "vector": vector,
        "limit": QDRANT_TOP_K,
        "with_payload": True,
        "with_vectors": False,
    }

    r = requests.post(url, headers=_qdrant_headers(), json=body, timeout=30)
    r.raise_for_status()
    data = r.json()

    results = data.get("result") or []
    contexts: List[str] = []

    for item in results:
        score = item.get("score", 0.0)
        if score < QDRANT_SCORE_THRESHOLD:
            continue

        payload = item.get("payload") or {}

        # Preferred: payload[QDRANT_TEXT_KEY]
        text_val = payload.get(QDRANT_TEXT_KEY)
        source_val = payload.get(QDRANT_SOURCE_KEY)

        chunk = ""
        if isinstance(text_val, str) and text_val.strip():
            chunk = text_val.strip()
        else:
            # Fallback: stringify payload (but avoid huge dumps)
            # If payload contains a JSON string, try to parse it.
            if isinstance(payload, str):
                parsed = _safe_json_loads(payload)
                payload = parsed if parsed is not None else {"payload": payload}

            # Try common fields
            for k in ("content", "chunk", "document", "page_content", "body"):
                if isinstance(payload, dict) and isinstance(payload.get(k), str) and payload[k].strip():
                    chunk = payload[k].strip()
                    break

            if not chunk and isinstance(payload, dict):
                # last resort: compact JSON
                chunk = json.dumps(payload, ensure_ascii=False)[:2000]

        if source_val:
            chunk = f"[source: {source_val}]\n{chunk}"

        if chunk:
            contexts.append(chunk)

    return contexts


def create_prompt(user_input: str) -> str:
    """
    1) embeds user_input
    2) retrieves relevant context from Qdrant
    3) builds a single prompt string to send to Gemini generate_content
    """
    query_vector = get_embeddings(user_input)
    context_chunks = get_context(query_vector)

    # Trim context to a safe size (character-based).
    joined_context = ""
    if context_chunks:
        parts: List[str] = []
        running = 0
        for i, c in enumerate(context_chunks, start=1):
            block = f"### Context {i}\n{c}\n"
            if running + len(block) > RAG_MAX_CONTEXT_CHARS:
                break
            parts.append(block)
            running += len(block)
        joined_context = "\n".join(parts)

    system_instructions = (
        "You are a helpful assistant.\n"
        "Use the provided context to answer the user's question.\n"
        "If the context does not contain the answer, say you don't know and ask a brief follow-up question.\n"
        "Do not invent citations or sources.\n"
    )

    if joined_context:
        final_prompt = (
            f"{system_instructions}\n"
            f"## Retrieved context\n{joined_context}\n"
            f"## User question\n{user_input}\n"
        )
    else:
        final_prompt = (
            f"{system_instructions}\n"
            f"## User question\n{user_input}\n"
        )

    return final_prompt
