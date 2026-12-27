import warnings

import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.ticker import MaxNLocator
from sklearn.cross_decomposition import PLSRegression
from sklearn.decomposition import PCA
from sklearn.exceptions import ConvergenceWarning
from sklearn.linear_model import ElasticNetCV, LassoCV, LinearRegression, RidgeCV
from sklearn.metrics import mean_squared_error
from sklearn.model_selection import KFold, cross_val_score, train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

warnings.filterwarnings("ignore", category=ConvergenceWarning)

RANDOM_STATE = 42
TEST_SIZE = 0.1
N_FOLDS = 10
INNER_FOLDS = 5
MAX_COMPONENTS = 95
N_JOBS = -1

RIDGE_ALPHAS = np.logspace(-3, 5, 60)
ENET_L1_RATIOS = [0.1, 0.3, 0.5, 0.7, 0.9, 0.95, 0.99]
MAX_ITER = 50_000

OUTPUT_PNG = "mse_vs_components2.png"
RESIDUALS_PNG = "e_vs_y_hat.png"

def load_data():
    df = pd.read_csv('datasets/tecator/tecator.csv')
    X = df[[f"absorbance_{i}" for i in range(1, 101)]]
    y = df["fat"].astype(float)
    return X, y


# ------------------------------ modeller -------------------------------------
def build_models(k):
    inner_cv = KFold(INNER_FOLDS, shuffle=True, random_state=RANDOM_STATE)
    return {
        "PCR": make_pipeline(
            PCA(n_components=k), LinearRegression()
        ),
        "PCR + Ridge": make_pipeline(
            PCA(n_components=k), RidgeCV(alphas=RIDGE_ALPHAS)
        ),
        "PCR + Lasso": make_pipeline(
            PCA(n_components=k),
            LassoCV(cv=inner_cv, max_iter=MAX_ITER),
        ),
        "PCR + ElasticNet": make_pipeline(
            PCA(n_components=k),
            ElasticNetCV(l1_ratio=ENET_L1_RATIOS, cv=inner_cv, max_iter=MAX_ITER),
        ),
        "PLSR": make_pipeline(
            PLSRegression(n_components=k, scale=False)
        ),
    }


# --------------------------- residual grafigi --------------------------------
def plot_residuals(results, y_train, y_test):
    fig, axes = plt.subplots(2, 3, figsize=(15, 9), sharex=True, sharey=True)

    for i, (ax, r) in enumerate(zip(axes.ravel(), results.values())):
        color = f"C{i}"  # same colors as the MSE-vs-components plot
        ax.scatter(r["train_pred"], y_train - r["train_pred"], s=14,
                   color="gray", alpha=0.25, label="egitim")
        ax.scatter(r["test_pred"], y_test - r["test_pred"], s=24,
                   color=color, alpha=0.85, label="test")
        ax.axhline(0, color="black", linewidth=1, linestyle="--")
        ax.set_title(f"{r['label']}\ntest MSE = {r['test_mse']:.0f}")
        ax.grid(alpha=0.3)

    for ax in axes[1]:
        ax.set_xlabel("Tahmin Edilen Deger (y_hat)")
    for ax in axes[:, 0]:
        ax.set_ylabel("Kalinti (Hata)")
    axes[0, 0].legend(loc="upper left")

    fig.suptitle("Kalinti vs Tahmin Deger (her model en iyi k degeri ile tekrardan uyduruldu.)",
                 fontsize=14)
    fig.tight_layout()
    fig.savefig(RESIDUALS_PNG, dpi=150)
    print(f"Plot saved to {RESIDUALS_PNG}")


# ------------------------------- main --------------------------------------
def main():
    X, y = load_data()
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=TEST_SIZE, random_state=RANDOM_STATE
    )
    n_train, n_features = X_train.shape

    smallest_fold = n_train - int(np.ceil(n_train / N_FOLDS))
    max_k = min(n_features, smallest_fold - 1, MAX_COMPONENTS)
    ks = np.arange(1, max_k + 1)

    outer_cv = KFold(N_FOLDS, shuffle=True, random_state=RANDOM_STATE)
    names = list(build_models(1))
    mean_mse = {name: [] for name in names}
    se_mse = {name: [] for name in names}

    print(f"Egitim seti: {n_train}, oznitelikler: {n_features}, "
          f"test n_components = 1..{max_k}\n")

    for k in ks:
        for name, model in build_models(k).items():
            mse = -cross_val_score(
                model, X_train, y_train, cv=outer_cv,
                scoring="neg_mean_squared_error", n_jobs=N_JOBS,
            )
            mean_mse[name].append(mse.mean())
            se_mse[name].append(mse.std(ddof=1) / np.sqrt(N_FOLDS))
        print(f"  n_components = {k:>2} done")

    # ------------------------------ plot -----------------------------------
    fig, ax = plt.subplots(figsize=(10, 6))
    markers = ["o", "s", "^", "D", "v"]

    for name, marker in zip(names, markers):
        mu = np.array(mean_mse[name])
        se = np.array(se_mse[name])
        (line,) = ax.plot(ks, mu, marker=marker, linewidth=1.8, label=name)
        ax.fill_between(ks, mu - se, mu + se, color=line.get_color(), alpha=0.12)
        best = np.argmin(mu)
        ax.scatter(ks[best], mu[best], s=220, facecolors="none",
                   edgecolors=line.get_color(), linewidths=2, zorder=5)

    ax.set_xlabel("Temel Bilesen Sayisi (k)")
    ax.set_ylabel(f"{N_FOLDS}-fold CV MSE (egitim seti)")
    ax.set_title("CV MSE - k (band = $\pm$1 standard hata, daire = en iyi k)")
    ax.xaxis.set_major_locator(MaxNLocator(integer=True))
    ax.grid(alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig(OUTPUT_PNG, dpi=150)

    results = {}
    for name in names:
        mu = np.array(mean_mse[name])
        k_best = int(ks[np.argmin(mu)])
        model = build_models(k_best)[name].fit(X_train, y_train)
        results[name] = {
            "label": f"{name} (k={k_best})",
            "cv_mse": mu.min(),
            "train_pred": np.ravel(model.predict(X_train)),
            "test_pred": np.ravel(model.predict(X_test)),
        }

    ols = LinearRegression().fit(X_train, y_train)
    ols_cv_mse = -cross_val_score(
        LinearRegression(), X_train, y_train, cv=outer_cv,
        scoring="neg_mean_squared_error",
    ).mean()
    results["OLS"] = {
        "label": f"OLS (all {n_features} features)",
        "cv_mse": ols_cv_mse,
        "train_pred": ols.predict(X_train),
        "test_pred": ols.predict(X_test),
    }

    for r in results.values():
        r["test_mse"] = mean_squared_error(y_test, r["test_pred"])

    print(f"\n{'Method':<28}{'CV MSE':>12}{'Test MSE':>12}")
    print("-" * 52)
    for r in results.values():
        print(f"{r['label']:<28}{r['cv_mse']:>12.2f}{r['test_mse']:>12.2f}")

    plot_residuals(results, y_train, y_test)


    # ---------------- best k / yontem + ayri test MSE ----------------
    print(f"\n{'Method':<18}{'best k':>8}{'CV MSE':>12}{'Test MSE':>12}")
    print("-" * 50)
    for name in names:
        mu = np.array(mean_mse[name])
        k_best = int(ks[np.argmin(mu)])
        model = build_models(k_best)[name].fit(X_train, y_train)
        test_mse = mean_squared_error(y_test, np.ravel(model.predict(X_test)))
        print(f"{name:<18}{k_best:>8}{mu.min():>12.2f}{test_mse:>12.2f}")

    plt.show()


if __name__ == "__main__":
    main()
