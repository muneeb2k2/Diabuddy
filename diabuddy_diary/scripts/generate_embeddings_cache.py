from pathlib import Path
import numpy as np
import pandas as pd
from sentence_transformers import SentenceTransformer

# Config
project_root = Path(__file__).resolve().parent.parent
xlsx_path = project_root / "chat" / "data" / "dataset.xlsx"
embeddings_path = project_root / "embeddings.npy"
model_name = "all-MiniLM-L6-v2"
batch_size = 256

if not xlsx_path.exists():
    print("Dataset not found at", xlsx_path)
    raise SystemExit(1)

print("Loading dataset...")
df = pd.read_excel(xlsx_path)
df["Question"] = df["Question"].astype(str).str.strip()
df["Answer"] = df["Answer"].astype(str).str.strip()
texts = ("Q: " + df["Question"] + "\nA: " + df["Answer"]).tolist()

print(f"Loaded {len(texts)} rows. Loading model '{model_name}'...")
model = SentenceTransformer(model_name)

# Encode in batches to avoid OOM
vectors = []
for i in range(0, len(texts), batch_size):
    batch = texts[i : i + batch_size]
    emb = model.encode(batch, show_progress_bar=False, convert_to_numpy=True)
    vectors.append(emb.astype(np.float32))
    print(f"Encoded {min(i+batch_size, len(texts))}/{len(texts)}")

arr = np.vstack(vectors)
print("Saving embeddings to", embeddings_path)
np.save(embeddings_path, arr)
print("Done. Saved shape:", arr.shape)
