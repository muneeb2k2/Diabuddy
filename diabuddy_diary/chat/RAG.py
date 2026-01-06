from sentence_transformers import SentenceTransformer

# Load once globally (important for performance)
embedding_model = SentenceTransformer("all-MiniLM-L6-v2")

def get_embeddings(prompt: str) -> list:
    """
    Converts input prompt into embedding vector
    """
    embedding = embedding_model.encode(prompt, normalize_embeddings=True)
    return embedding.tolist()
from qdrant_client import QdrantClient
from qdrant_client.models import SearchParams

# Qdrant client
qdrant_client = QdrantClient(
    url="http://localhost:6333"  # or host="localhost", port=6333
)

COLLECTION_NAME = "your_collection_name"

def get_context(vector: list) -> list:
    """
    Retrieves top 3 relevant documents from Qdrant
    """
    search_result = qdrant_client.search(
        collection_name=COLLECTION_NAME,
        query_vector=vector,
        limit=3,
        search_params=SearchParams(hnsw_ef=128)
    )

    # Extract payload text (adjust key if needed)
    context = [
        hit.payload.get("text", "")
        for hit in search_result
    ]

    return context

def create_prompt(user_input: str, context: list) -> str:
    """
    Creates final prompt for the LLM using retrieved context
    """
    context_block = "\n\n".join(
        [f"Context {i+1}: {c}" for i, c in enumerate(context)]
    )

    final_prompt = f"""
You are an intelligent assistant. Use the following context to answer the question.

{context_block}

Question:
{user_input}

Answer:
""".strip()

    return final_prompt
