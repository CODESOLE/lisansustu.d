;; -*- lexical-binding: t; -*-

(TeX-add-style-hook
 "file"
 (lambda ()
   (TeX-add-to-alist 'LaTeX-provided-class-options
                     '(("article" "12pt")))
   (TeX-add-to-alist 'LaTeX-provided-package-options
                     '(("natbib" "") ("placeins" "") ("inputenc" "utf8") ("fontenc" "T1") ("table" "") ("geometry" "margin=1in") ("amsmath" "") ("amssymb" "") ("bm" "") ("graphicx" "") ("booktabs" "") ("physics" "") ("hyperref" "hidelinks") ("babel" "turkish") ("tocloft" "" "titles") ("cleveref" "") ("listings" "") ("xcolor" "" "table")))
   (add-to-list 'LaTeX-verbatim-environments-local "lstlisting")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "lstinline")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "href")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "hyperimage")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "hyperbaseurl")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "nolinkurl")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "url")
   (add-to-list 'LaTeX-verbatim-macros-with-braces-local "path")
   (add-to-list 'LaTeX-verbatim-macros-with-delims-local "lstinline")
   (add-to-list 'LaTeX-verbatim-macros-with-delims-local "path")
   (TeX-run-style-hooks
    "latex2e"
    "article"
    "art12"
    "geometry"
    "amsmath"
    "amssymb"
    "bm"
    "graphicx"
    "booktabs"
    "physics"
    "hyperref"
    "babel"
    "tocloft"
    "cleveref"
    "listings"
    "xcolor")
   (LaTeX-add-labels
    "eq_1"
    "fig:pca_center"
    "eq_2"
    "eq_3"
    "eq_4"
    "eq_5"
    "eq_6"
    "eq_7"
    "eq_8"
    "eq_9"
    "eq_10"
    "eq_11"
    "eq_12"
    "eq_13"
    "eq_14"
    "eq_15"
    "eq_16"
    "eq_17"
    "eq_18"
    "eq_19"
    "eq_20"
    "eq_21"
    "eq_22"
    "eq_23"
    "fig:PC"
    "eq_24"
    "eq_25"
    "eq_26"
    "eq_27"
    "eq_28"
    "eq_29"
    "eq_30"
    "eq_31"
    "eq_32"
    "eq_33"
    "eq_35"
    "eq_36"
    "eq_37"
    "eq_38"
    "tab:abs_trans"
    "fig:absorbance_hist"
    "tab:pca_cumvar"
    "fig:scree"
    "fig:mse_k"
    "fig:mse_k_methods"
    "tab:method_comparison"
    "fig:mse_k_methods2"
    "tab:method_comparison2"
    "fig:hata_kalinti"
    "tab_pcr_ols_mse")
   (LaTeX-add-bibitems
    "dataset"
    "jolliffe"
    "nadeau2003inference"))
 :latex)

