"""
Optimized RAG module - uses local embeddings to avoid API quota limits
"""

import os
import requests
from typing import List, Dict, Any
from decouple import config
from sentence_transformers import SentenceTransformer
import numpy as np

# ---- Configuration ----
# Gemini for generation only (not embeddings)
GEMINI_API_KEY = config("GEMINI_API_KEY", default="")
GEMINI_API_KEY2 = config("GEMINI_API_KEY2", default="")

# Local embedding model (same as vectorization.py - CRITICAL!)
LOCAL_EMBED_MODEL = config("LOCAL_EMBED_MODEL", default="all-MiniLM-L6-v2")
EMBED_DIM = 384  # Must match vectorization.py

# Qdrant config
QDRANT_URL = config("QDRANT_URL", default="http://localhost:6333").rstrip("/")
QDRANT_COLLECTION = config("QDRANT_COLLECTION", default="chatbot_qa")
QDRANT_API_KEY = config("QDRANT_API_KEY", default="")
QDRANT_TOP_K = config("QDRANT_TOP_K", default=5, cast=int)
QDRANT_SCORE_THRESHOLD = config("QDRANT_SCORE_THRESHOLD", default=0.3, cast=float)

# Payload keys
QDRANT_TEXT_KEY = config("QDRANT_TEXT_KEY", default="text")
QDRANT_QUESTION_KEY = config("QDRANT_QUESTION_KEY", default="question")
QDRANT_ANSWER_KEY = config("QDRANT_ANSWER_KEY", default="answer")

# Context limits
RAG_MAX_CONTEXT_CHARS = config("RAG_MAX_CONTEXT_CHARS", default=8000, cast=int)

# ---- Global Model Instance ----
# Load once on import to avoid reloading for each query
print(f"🔁 Loading local embedding model for RAG: {LOCAL_EMBED_MODEL}")
_local_embed_model = SentenceTransformer(LOCAL_EMBED_MODEL)
print("✅ Local embedding model ready")


def get_embeddings(text: str) -> List[float]:
    """
    Returns an embedding vector using LOCAL model only.
    This avoids ALL API quota issues.
    
    NOTE: Must use the SAME model as vectorization.py!
    """
    try:
        # Use the pre-loaded local model
        vec = _local_embed_model.encode(
            [text], 
            convert_to_numpy=True,
            show_progress_bar=False
        )
        return vec[0].astype(float).tolist()
    except Exception as e:
        raise RuntimeError(f"Error generating local embeddings: {str(e)}")


def _qdrant_headers() -> Dict[str, str]:
    """Returns headers for Qdrant API requests."""
    headers = {"Content-Type": "application/json"}
    if QDRANT_API_KEY:
        headers["api-key"] = QDRANT_API_KEY
    return headers


def get_context(vector: List[float]) -> List[Dict[str, Any]]:
    """
    Queries Qdrant for similar vectors and returns matching contexts.
    Returns list of dicts with 'score', 'question', 'answer', and 'text'.
    """
    url = f"{QDRANT_URL}/collections/{QDRANT_COLLECTION}/points/search"
    
    body = {
        "vector": vector,
        "limit": QDRANT_TOP_K,
        "with_payload": True,
        "with_vectors": False,
    }
    
    try:
        response = requests.post(
            url, 
            headers=_qdrant_headers(), 
            json=body, 
            timeout=30
        )
        response.raise_for_status()
        data = response.json()
    except requests.exceptions.RequestException as e:
        raise RuntimeError(f"Error querying Qdrant: {str(e)}")
    
    results = data.get("result", [])
    contexts = []
    
    for item in results:
        score = item.get("score", 0.0)
        
        # Filter by score threshold
        if score < QDRANT_SCORE_THRESHOLD:
            continue
        
        payload = item.get("payload", {})
        
        context_item = {
            "score": score,
            "question": payload.get(QDRANT_QUESTION_KEY, ""),
            "answer": payload.get(QDRANT_ANSWER_KEY, ""),
            "text": payload.get(QDRANT_TEXT_KEY, ""),
        }
        
        contexts.append(context_item)
    
    return contexts


def create_prompt(user_input: str) -> str:
    """
    Main RAG function:
    1. Embeds the user's question (LOCAL - no API quota!)
    2. Retrieves relevant context from Qdrant
    3. Constructs a prompt with context
    
    Returns: Complete prompt string ready for LLM
    """
    # Step 1: Get embedding using LOCAL model (no quota limits!)
    try:
        query_vector = get_embeddings(user_input)
    except Exception as e:
        print(f"Warning: Could not generate embeddings: {e}")
        return _build_prompt_without_context(user_input)
    
    # Step 2: Retrieve relevant contexts from Qdrant
    try:
        context_items = get_context(query_vector)
    except Exception as e:
        print(f"Warning: Could not retrieve context: {e}")
        context_items = []
    
    # Step 3: Build the final prompt
    if context_items:
        return _build_prompt_with_context(user_input, context_items)
    else:
        return _build_prompt_without_context(user_input)


def _build_prompt_with_context(user_input: str, context_items: List[Dict[str, Any]]) -> str:
    """Builds a prompt that includes retrieved context."""
    
    system_instructions = (
        "You are a helpful medical assistant chatbot specialized in diabetes care.\n"
        "Use the provided context from your knowledge base to answer the user's question.\n"
        "If the context contains relevant information, use it to provide an accurate answer.\n"
        "If the context doesn't contain the answer, politely say you don't have that information "
        "and suggest the user consult a healthcare professional.\n"
        "Be concise, clear, empathetic, and provide actionable advice when appropriate.\n"
    )
    
    # Format context with character limit
    context_blocks = []
    running_chars = 0
    
    for idx, item in enumerate(context_items, 1):
        # Show question and answer with relevance score
        block = (
            f"### Context {idx} (Relevance: {item['score']:.2f})\n"
            f"Q: {item['question']}\n"
            f"A: {item['answer']}\n"
        )
        
        # Check if adding this block exceeds limit
        if running_chars + len(block) > RAG_MAX_CONTEXT_CHARS:
            break
        
        context_blocks.append(block)
        running_chars += len(block)
    
    joined_context = "\n".join(context_blocks)
    
    final_prompt = (
        f"{system_instructions}\n"
        f"## Retrieved Context from Knowledge Base\n"
        f"{joined_context}\n"
        f"## User Question\n"
        f"{user_input}\n\n"
        f"Based on the context above, provide a helpful and accurate answer:"
    )
    
    return final_prompt


def _build_prompt_without_context(user_input: str) -> str:
    """Builds a prompt without context (fallback)."""
    
    system_instructions = (
        "You are a helpful medical assistant chatbot specialized in diabetes care.\n"
        "The user has asked a question, but no relevant context was found in the knowledge base.\n"
        "Provide a helpful general response and suggest consulting a healthcare professional "
        "for personalized medical advice.\n"
    )
    
    final_prompt = (
        f"{system_instructions}\n"
        f"## User Question\n"
        f"{user_input}\n\n"
        f"Provide a helpful response:"
    )
    
    return final_prompt


# ---- Testing ----
def test_rag(query: str = "What causes diabetes?"):
    """Test function to verify RAG is working."""
    
    print(f"\n{'='*60}")
    print(f"Testing RAG with query: '{query}'")
    print('='*60)
    
    try:
        # Test embedding generation
        print("\n1️⃣ Generating query embedding...")
        vector = get_embeddings(query)
        print(f"✅ Generated embedding (dim: {len(vector)})")
        
        # Test context retrieval
        print("\n2️⃣ Retrieving context from Qdrant...")
        contexts = get_context(vector)
        print(f"✅ Retrieved {len(contexts)} relevant contexts")
        
        if contexts:
            print("\n📄 Top context:")
            print(f"   Score: {contexts[0]['score']:.3f}")
            print(f"   Q: {contexts[0]['question'][:100]}...")
            print(f"   A: {contexts[0]['answer'][:100]}...")
        
        # Test prompt generation
        print("\n3️⃣ Building prompt...")
        prompt = create_prompt(query)
        print(f"✅ Generated prompt ({len(prompt)} chars)")
        
        print("\n" + "="*60)
        print("Generated Prompt:")
        print("="*60)
        print(prompt)
        print("="*60)
        
        print("\n✅ RAG pipeline is working correctly!")
        print(f"💡 Using LOCAL embeddings - NO API quota issues!")
        
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        traceback.print_exc()


if __name__ == "__main__":
    # Test with a sample query
    test_rag("What causes type 2 diabetes?")