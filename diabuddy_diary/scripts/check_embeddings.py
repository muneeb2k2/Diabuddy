from pathlib import Path
import numpy as np

project_root = Path(__file__).resolve().parent.parent
p = project_root / "embeddings.npy"
print("Checking:", p)
print("exists", p.exists())
if p.exists():
    a = np.load(p)
    print("shape", a.shape)
    # count rows with any NaN
    nan_rows = int(np.isnan(a).any(axis=1).sum())
    print("rows with missing vectors:", nan_rows)
    print("first vector (first 6 dims):", a[0][:6])
else:
    print("embeddings.npy not found. Run: python chat/vectorization.py to create it.")
