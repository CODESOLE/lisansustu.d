from itertools import combinations
import numpy as np
from scipy import stats

# ==== SORU 1 ===============================================================
print("======= SORU-1 =============================")

# Aynı 33 noktadan Ağustos 2024 ve Ağustos 2025'te alınan ölçümler eşleştirilmiştir (bağımlı iki örneklem) - Tek Yön - Wilcoxon İşaret Testi.
# Agustos 2024
X1 = np.array([4.32, 13.39, 16.36, 7.10, 0.07, 2.02, 0.10, 0.52, 0.64, 2.15,
               3.70, 4.80, 0.85, 0.61, 0.26, 0.61, 0.52, 3.64, 1.72, 2.58,
               0.15, 0.47, 0.62, 0.99, 2.43, 4.02, 16.13, 7.30, 7.98, 24.37,
               12.03, 9.05, 0.25])

# Agustos 2025
X2 = np.array([13.60, 9.10, 16.36, 7.80, 1.97, 3.81, 0.10, 0.47, 0.21, 2.23,
               2.82, 5.05, 0.86, 0.86, 0.96, 0.06, 1.23, 2.42, 3.18, 1.06,
               1.74, 2.76, 0.93, 0.81, 3.09, 5.44, 15.13, 5.25, 4.27, 23.37,
               18.22, 7.80, 9.86])

stat_w, p_val = stats.wilcoxon(X2, X1, alternative="greater", mode="approx",
                     correction=False)
print("H0:X2 <= X1 (2025 yılında deniz suyunda ağır metal bakımından artış OLMAMIŞTIR:.)")
print("H1:X2 > X1 (2025 yılında deniz suyunda ağır metal bakımından artış OLMUŞTUR.)")
# Pozitif ve negatif işaretli sıra toplamları

diff = X2 - X1
sifir_haric = diff[diff != 0]

ranks = stats.rankdata(np.abs(sifir_haric))
w_pos = ranks[sifir_haric > 0].sum()
w_neg = ranks[sifir_haric < 0].sum()

print("Toplam çift: %d, Farkları Sıfır olanlar sayısı: %d, Geçerli fark (Sıfır olmayanlar): %d" % (len(X1), np.sum(diff == 0), len(sifir_haric)))
print("Artış sayısı (+): %d, Azalış sayısı (-): %d" % (np.sum(sifir_haric > 0), np.sum(sifir_haric < 0)))
print("W+ (pozitif sıra toplamı): %.1f, W- (negatif sıra toplamı): %.1f" % (w_pos, w_neg))
print("Wilcoxon istatistiği: %.1f, Tek yönlü p-değeri: %.6f" % (stat_w, p_val))
print("p > 0.01 olduğundan H0 reddedilemedi. 2025 yılında deniz suyunda ağır metal artışı olduğuna dair yeteri konut yoktur.")


# ==== SORU 2 ===============================================================
print("======= SORU-2 =============================")

# 4 bağımsız grup (budama yöntemleri), küçük örneklem, tek-yön anova' nın parametrik olmayan alternatifi olan Kruskal-Wallis.
print("H0: Tüm yöntemler aynı ağırlık dağılımına sahiptir (Budamanın herhangi bir etkisi yoktur). m_a = m_b = m_c = m_d")
print("H1: En az bir yöntem farklı etkiye sahiptir.")

A = np.array([790, 810, 800, 815, 805, 825])
B = np.array([820, 815, 810, 820, 815, 805])
C = np.array([770, 785, 765, 780, 800, 770])
D = np.array([760, 770, 750, 770, 760, 765])

H2, p2 = stats.kruskal(A, B, C, D)
print("Kruskal-Wallis: H = %.4f,  p = %.5f" % (H2, p2))
print("Kritik Ki-Kare tablo (df=3, alfa=0.05) = %.4f" % stats.chi2.ppf(0.95, 3))
print("p < 0.05 olduğundan H0 reddedildi. En az bir yöntem farklıdır.")

# ==== SORU 3 ===============================================================
print("======= SORU-3 =============================")

def dunn(groups, labels, alpha=0.05):
    """Dunn çoklu karşılaştırma (Bonferroni düzeltmeli)."""
    allv = np.concatenate(groups)
    N, ns = len(allv), [len(g) for g in groups]
    ranks = stats.rankdata(allv)
    Rbar, i0 = [], 0
    for g in groups:                      # grup ortalama sıraları
        Rbar.append(ranks[i0:i0 + len(g)].mean()); i0 += len(g)
    m = len(labels) * (len(labels) - 1) // 2   # karşılaştırma sayısı
    print("  Ortalama sıralar:", dict(zip(labels, Rbar)))
    for i, j in combinations(range(len(groups)), 2):
        z = (Rbar[i] - Rbar[j]) / np.sqrt(
            (N * (N + 1) / 12) * (1 / ns[i] + 1 / ns[j]))
        pb = min(1.0, 2 * (1 - stats.norm.cdf(abs(z))) * m)
        sonuc = "FARKLI" if pb < alpha else "farklı değil"
        print("    %s-%s: z=%+.3f  p_Bonf=%.4f  -> %s"
              % (labels[i], labels[j], z, pb, sonuc))

print("H0: Tüm sınıflandırma algoritmaları veri setleri üzerinde aynı çalışma sürelerine sahiptir. Ta1=Ta2=Ta3=Ta4=Ta5")
print("H1: En az bir sınıflandırma algoritması veri setleri üzerinde farklı çalışma süresine sahiptir.")
A1 = np.array([6.5, 8.7, 7.3, 7.9]);  A2 = np.array([7.5, 6.9, 8.3, 8.1])
A3 = np.array([5.9, 7.8, 6.7, 6.2]);  A4 = np.array([9.4, 8.9, 8.0, 8.8])
A5 = np.array([9.8, 9.9, 9.6, 9.8])
H3, p3 = stats.kruskal(A1, A2, A3, A4, A5)
print("Kruskal-Wallis: H = %.4f,  p = %.5f" % (H3, p3))
print("Kritik Ki-Kare tablo (df=4, alfa=0.05) = %.4f" % stats.chi2.ppf(0.95, 4))
print("p < 0.05 olduğundan H0 reddedildi. En az bir sınıflandırma algoritmasının çalışma süresi farklıdır.")
dunn([A1, A2, A3, A4, A5], ["A1", "A2", "A3", "A4", "A5"])
print("Tek anlamlı fark A3-A5 arasındadır")

# ==== SORU 4 ===============================================================
print("======= SORU-4 =============================")

# Tek örneklem Run (koşu) Testi

print("H0: Nar tanelerinin pH değerleri rastlantısaldır.")
print("H1: Nar tanelerinin pH değerleri rastlantısal DEĞİLDİR.")

pH = np.array([3.8, 3.6, 4.3, 5.1, 4.4, 3.2, 4.1, 3.6, 3.6, 4.3, 5.5,
               3.3, 4.5, 3.8, 3.4, 4.8])
med = np.median(pH)
signs = np.where(pH > med, "+", "-")
n1, n2 = (signs == "+").sum(), (signs == "-").sum()
R = 1 + (signs[1:] != signs[:-1]).sum()      # run (koşu) sayısı
muR = 2 * n1 * n2 / (n1 + n2) + 1
sigmaR = np.sqrt(2 * n1 * n2 * (2 * n1 * n2 - n1 - n2)
                 / ((n1 + n2) ** 2 * (n1 + n2 - 1)))
z4 = (R - muR) / sigmaR
print("Run-Testi: medyan = %.2f, n+ = %d, n- = %d, R = %d" % (med, n1, n2, R))
print("E(R) = %.1f, sd = %.3f, z = %.3f" % (muR, sigmaR, z4))
print("p (iki yönlü) = %.4f" % (2 * (1 - stats.norm.cdf(abs(z4)))))
print("p > 0.05 olduğundan H0 reddedilemedi. Rastlantısallık reddedilemedi.")
