import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from sklearn.datasets import fetch_openml
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.decomposition import PCA
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import KFold, cross_val_score
from sklearn.metrics import mean_squared_error

df = pd.read_csv('rapor/datasets/tecator/tecator.csv')
X = df[[f"absorbance_{i}" for i in range(1, 101)]].astype(float).to_numpy()
y = df["fat"].astype(float).to_numpy()

max_components = 95
k_values = np.arange(1, max_components + 1)
kf = KFold(n_splits=10, shuffle=True, random_state=42)

mean_mse = []
for k in k_values:
  pcr_pipeline = make_pipeline(PCA(n_components=k), LinearRegression())
  scores = -cross_val_score(pcr_pipeline, X, y, cv=kf, scoring="neg_mean_squared_error")
  mean_mse.append(np.mean(scores))

mean_mse = np.array(mean_mse)
min_idx = np.argmin(mean_mse)
best_k_min = k_values[min_idx]

print(f"Optimal k (Minimum CV MSE): {best_k_min} (MSE = {mean_mse[min_idx]:.4f})")

plt.figure(figsize=(10, 6))
plt.plot(k_values, mean_mse, "o--r", label="MSE")

plt.axvline(best_k_min, color="crimson", linestyle="--", label=f"Min MSE (k = {best_k_min})",)

plt.title("PCR Capraz-Dogrulama: MSE vs (k)")
plt.xlabel("Temel Bilesen Sayisi (k)")
plt.ylabel("Mean Squared Error (MSE)")
plt.xticks(np.arange(0, max_components + 1, 2))
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()
plt.show()
