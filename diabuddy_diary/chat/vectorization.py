"""
Optimized vectorization script - processes all 6,500 rows efficiently
No API rate limits since it uses local embeddings only
"""

import os
import time
from pathlib import Path
from dotenv import load_dotenv

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "diabuddy_diary.settings")
try:
    import django
    django.setup()
except Exception:
    pass

import pandas as pd
from tqdm import tqdm
from sentence_transformers import SentenceTransformer
import numpy as np
from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams, PointStruct

# ---- Configuration ----
project_root = Path(__file__).resolve().parent.parent
env_path = project_root / ".env"
if env_path.exists():
    load_dotenv(env_path)

XLSX_PATH = "chat/data/dataset.xlsx"
COLLECTION_NAME = "chatbot_qa"
QDRANT_URL = "http://localhost:6333"

# Local embedding model (free, unlimited)
EMBED_MODEL = "all-MiniLM-L6-v2"  # Fast, 384 dimensions
EMBED_DIMS = 384

# Optimized batch settings - NO DELAYS needed for local embeddings!
BATCH_SIZE = 100  # Increased from 50
QDRANT_UPLOAD_DELAY = 0.1  # Minimal delay for Qdrant uploads

# Cache files
CHECKPOINT_FILE = project_root / ".vector_checkpoint"
EMBEDDINGS_CACHE = project_root / "embeddings.npy"

print("🔁 Loading local embedding model...")
local_embed_model = SentenceTransformer(EMBED_MODEL)
print(f"✅ Model loaded: {EMBED_MODEL} ({EMBED_DIMS} dimensions)")

def embed_documents_batch(texts: list[str]) -> np.ndarray:
    """
    Embeds multiple texts at once using local model.
    Much faster than one-by-one embedding.
    Returns numpy array of shape (n, EMBED_DIMS)
    """
    if not texts:
        return np.array([])
    
    # Batch encode - very fast with local model
    embeddings = local_embed_model.encode(
        texts, 
        batch_size=32,  # Process 32 at a time for efficiency
        show_progress_bar=False,
        convert_to_numpy=True
    )
    return embeddings.astype(np.float32)


def main():
    qdrant_client = QdrantClient(url=QDRANT_URL)

    print(f"📖 Loading data from {XLSX_PATH}...")
    df = pd.read_excel(XLSX_PATH)
    
    # Cleaning
    df["Question"] = df["Question"].astype(str).str.strip()
    df["Answer"] = df["Answer"].astype(str).str.strip()
    df["text"] = "Q: " + df["Question"] + "\nA: " + df["Answer"]
    texts = df["text"].tolist()
    
    print(f"✅ Loaded {len(texts)} rows")
    print(f"⏱️  Estimated time: ~{len(texts)/1000:.1f} minutes (no API limits!)")

    # ---- Load or Create Embeddings Cache ----
    embeddings = None
    if EMBEDDINGS_CACHE.exists():
        try:
            cached = np.load(EMBEDDINGS_CACHE)
            if cached.shape == (len(texts), EMBED_DIMS):
                embeddings = cached
                print(f"✅ Loaded complete embeddings cache ({len(texts)} vectors)")
            elif cached.shape[0] == len(texts) and cached.shape[1] == EMBED_DIMS:
                embeddings = cached
                print(f"✅ Loaded embeddings cache")
            else:
                print(f"⚠️  Cache shape mismatch: {cached.shape} vs expected ({len(texts)}, {EMBED_DIMS})")
                embeddings = None
        except Exception as e:
            print(f"⚠️  Failed to load cache: {e}")
            embeddings = None
    
    # Generate embeddings if not cached
    if embeddings is None:
        print("🔄 Generating embeddings (this will take a few minutes)...")
        
        # Process in larger chunks for progress display
        chunk_size = 500
        all_embeddings = []
        
        for i in tqdm(range(0, len(texts), chunk_size), desc="Embedding chunks"):
            chunk_texts = texts[i:i+chunk_size]
            chunk_embeddings = embed_documents_batch(chunk_texts)
            all_embeddings.append(chunk_embeddings)
        
        embeddings = np.vstack(all_embeddings)
        
        # Save cache
        print("💾 Saving embeddings cache...")
        np.save(EMBEDDINGS_CACHE, embeddings)
        print(f"✅ Saved {embeddings.shape[0]} embeddings to cache")

    # ---- Setup Qdrant Collection ----
    print(f"🗄️  Setting up Qdrant collection: {COLLECTION_NAME}")
    
    recreate = os.getenv("RECREATE_QDRANT_COLLECTION", "false").lower() in ("1", "true", "yes")
    
    if qdrant_client.collection_exists(COLLECTION_NAME):
        if recreate:
            print("🔁 Recreating collection...")
            qdrant_client.delete_collection(COLLECTION_NAME)
            qdrant_client.create_collection(
                collection_name=COLLECTION_NAME,
                vectors_config=VectorParams(size=EMBED_DIMS, distance=Distance.COSINE)
            )
        else:
            print("ℹ️  Using existing collection")
    else:
        print("🆕 Creating new collection...")
        qdrant_client.create_collection(
            collection_name=COLLECTION_NAME,
            vectors_config=VectorParams(size=EMBED_DIMS, distance=Distance.COSINE)
        )

    # ---- Determine Starting Point ----
    start_index = 0
    if CHECKPOINT_FILE.exists():
        try:
            start_index = int(CHECKPOINT_FILE.read_text().strip())
            print(f"🔁 Resuming from row {start_index}")
        except Exception:
            start_index = 0
    
    if start_index == 0:
        try:
            resp = qdrant_client.count(collection_name=COLLECTION_NAME)
            existing_count = int(getattr(resp, "count", resp))
            if existing_count > 0:
                start_index = existing_count
                print(f"🔁 Found {existing_count} existing points, resuming from there")
        except Exception:
            pass

    # ---- Upload to Qdrant ----
    print(f"📤 Uploading vectors to Qdrant (starting from {start_index})...")
    point_id = start_index
    
    for start in tqdm(range(start_index, len(texts), BATCH_SIZE), desc="Uploading batches"):
        end = min(start + BATCH_SIZE, len(texts))
        batch_texts = texts[start:end]
        batch_embeddings = embeddings[start:end]
        
        points = []
        for i, (text, embedding) in enumerate(zip(batch_texts, batch_embeddings)):
            row_idx = start + i
            points.append(
                PointStruct(
                    id=point_id,
                    vector=embedding.tolist(),
                    payload={
                        "text": text,
                        "question": df.at[row_idx, "Question"],
                        "answer": df.at[row_idx, "Answer"],
                    }
                )
            )
            point_id += 1
        
        try:
            qdrant_client.upsert(collection_name=COLLECTION_NAME, points=points)
            
            # Update checkpoint
            CHECKPOINT_FILE.write_text(str(end))
            
            # Minimal delay to avoid overwhelming Qdrant
            time.sleep(QDRANT_UPLOAD_DELAY)
            
        except Exception as e:
            print(f"\n❌ Error at batch {start}: {e}")
            print("Checkpoint saved. Run again to resume.")
            break
    
    print(f"\n✅ COMPLETE! Uploaded {point_id} points to Qdrant")
    print(f"📊 Collection: {COLLECTION_NAME}")
    print(f"🎯 Embedding dimension: {EMBED_DIMS}")

if __name__ == "__main__":
    main()