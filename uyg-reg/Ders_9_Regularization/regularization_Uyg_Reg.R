


install.packages("MASS")
library(MASS)

install.packages("lars")
library(lars)

install.packages("elasticnet")
library(elasticnet)

install.packages("plsgenomics")
library(plsgenomics)

data(leukemia)

# how many samples and how many genes ?
dim(leukemia$X)
# how many samples of class 1 and 2, respectively ?
sum(leukemia$Y==1)
sum(leukemia$Y==2)

# multicollinearity X3=X1+X2
# show that ridge regression beats OLS in the multilinearity case

library(MASS)
n = 500
z = rnorm(n, 0, 1)
y = z + 0.2 * rnorm(n, 0, 1)
x1 = z + rnorm(n, 0, 1)
x2 = z + rnorm(n, 0, 1)
x3 = x1 + x2
d = data.frame(y = y, x1 = x1, x2 = x2, x3 = x3)

head(d, 6)

# examine correlations
install.packages("PerformanceAnalytics")
library("PerformanceAnalytics")
chart.Correlation(d, histogram=TRUE, pch=20)

# OLS

ols.model = lm(y ~ . - 1, d)
summary(ols.model)
anova(ols.model)

# OLS fail to calculate coefficient for x3
coef(ols.model)

# Ridge Regression
# choose tuning parameter
ridge.model = lm.ridge(y ~ . - 1, d, lambda = seq(0, 10, 0.1))
lambda.opt = ridge.model$lambda[which.min(ridge.model$GCV)]
lambda.opt

summary(ridge.model)
ridge.model$lambda
plot(ridge.model)
select(ridge.model)
ridge.model$GCV
# ridge regression (shrink coefficients)
coef(lm.ridge(y ~ . - 1, d, lambda = lambda.opt))

# Approximately multicollinear
# show that ridge regreesion correct coefficient signs and reduce mean squared error

x3 = x1 + x2 + 0.05 * rnorm(n, 0, 1)
d = data.frame(y = y, x1 = x1, x2 = x2, x3 = x3)
d.train = d[1:400, ]
d.test = d[401:500, ]

# OLS
ols.train = lm(y ~ . - 1, d.train)
coef(ols.train)
anova(ols.train)
summary(ols.train)


# prediction errors
sum((d.test$y - predict(ols.train, newdata = d.test))^2)

# Ridge Regression

# choose tuning parameter for ridge regression
ridge.train = lm.ridge(y ~ . - 1, d.train, lambda = seq(0, 10, 0.1))
lambda.opt = ridge.train$lambda[which.min(ridge.train$GCV)]
lambda.opt
ridge.model = lm.ridge(y ~ . - 1, d.train, lambda = lambda.opt)
coef(ridge.model) # correct signs

coefs = coef(ridge.model)
coefs
matrix(coefs, 3, 1)
sum((d.test$y - as.matrix(d.test[, -1]) %*% matrix(coefs, 3, 1))^2)

# LASSO
# parsimonious model
library(MASS)
n = 20
# beta is sparse
beta = matrix(c(3, 1.5, 0, 0, 2, 0, 0, 0), 8, 1)
beta
p = length(beta)
p
rho = 0.3
corr = matrix(0, p, p)
corr
for (i in seq(p)) {
  for (j in seq(p)) {
    corr[i, j] = rho^abs(i - j)
  }
}
corr
X = mvrnorm(n, mu = rep(0, p), Sigma = corr)
y = X %*% beta + 3 * rnorm(n, 0, 1)
y
d = as.data.frame(cbind(y, X))
colnames(d) = c("y", paste0("x", seq(p)))
d

# OLS
n.sim = 100
mse = rep(0, n.sim)
mse
for (i in seq(n.sim)) {
  X = mvrnorm(n, mu = rep(0, p), Sigma = corr)
  y = X %*% beta + 3 * rnorm(n, 0, 1)
  d = as.data.frame(cbind(y, X))
  colnames(d) = c("y", paste0("x", seq(p)))
  # fit OLS without intercept
  ols.model = lm(y ~ . - 1, d)
  mse[i] = sum((coef(ols.model) - beta)^2)
}
median(mse)

# Ridge Regression
n.sim = 100
mse = rep(0, n.sim)
for (i in seq(n.sim)) {
  X = mvrnorm(n, mu = rep(0, p), Sigma = corr)
  y = X %*% beta + 3 * rnorm(n, 0, 1)
  d = as.data.frame(cbind(y, X))
  colnames(d) = c("y", paste0("x", seq(p)))
  ridge.cv = lm.ridge(y ~ . - 1, d, lambda = seq(0, 10, 0.1))
  lambda.opt = ridge.cv$lambda[which.min(ridge.cv$GCV)]
  # fit ridge regression without intercept
  ridge.model = lm.ridge(y ~ . - 1, d, lambda = lambda.opt)
  mse[i] = sum((coef(ridge.model) - beta)^2)
}
median(mse)

# LASSO
library(MASS)
install.packages("elasticnet")
library(elasticnet)
n.sim = 100
mse = rep(0, n.sim)
for (i in seq(n.sim)) {
  X = mvrnorm(n, mu = rep(0, p), Sigma = corr)
  y = X %*% beta + 3 * rnorm(n, 0, 1)
  obj.cv = cv.enet(X, y, lambda = 0, s = seq(0.1, 1, length = 100), plot.it = FALSE,
                   mode = "fraction", trace = FALSE, max.steps = 80)
  s.opt = obj.cv$s[which.min(obj.cv$cv)]
  lasso.model = enet(X, y, lambda = 0, intercept = FALSE)
  coefs = predict(lasso.model, s = s.opt, type = "coefficients", mode = "fraction")
  mse[i] = sum((coefs$coefficients - beta)^2)
}
median(mse)

# LASSO vs Elastic Net
# Construct a data set with grouped effects to show that Elastic Net outperform LASSO in grouped selection
# response y
# 6 predictors fall into two group, x1, x2, x3,as dominant factors, x4, x5, x6 as minor factors
# we would like to shrink to zero

# Two independent "hidden" factors z1 and z2
# y = z1 + 0.1 * z2 + N(0,1)
# Correlated grouped covariates
# x1=z1+e1, x2=-z1+e2, x3=z1+e3
# x4=z2+e4, x5=-z2+e5, x6=z2+e6
# X=(x1,x2,x3,x4,x5,x6)

# Simulated data
N = 100
z1 = runif(N, min = 0, max = 20)
z2 = runif(N, min = 0, max = 20)
y = z1 + 0.1 * z2 + rnorm(N)
X = cbind(z1 %*% matrix(c(1, -1, 1), 1, 3), z2 %*% matrix(c(1, -1, 1), 1, 3))
X = X + matrix(rnorm(N * 6), N, 6)

# LASSO path
library(elasticnet)
obj.lasso = enet(X, y, lambda = 0)
plot(obj.lasso, use.color = TRUE)

# Elastic Net
library(elasticnet)
obj.enet = enet(X, y, lambda = 0.5)
plot(obj.enet, use.color = TRUE)

# How to choose tuning parameter
# For a sequence oflambda, find the s that minimizer of the CV prediction error and then find the
# lambda which minimize the CV prediction error
library(elasticnet)
obj.cv = cv.enet(X, y, lambda = 0.5, s = seq(0, 1, length = 100), mode = "fraction",
                 trace = FALSE, max.steps = 80)

# example
# https://www.datacamp.com/community/tutorials/tutorial-ridge-lasso-elastic-net

# Load libraries, get data & set seed for reproducibility ---------------------
set.seed(123)    # seef for reproducibility
install.packages("glmnet")
library(glmnet)  # for ridge regression
install.packages("psych")
library(psych)
install.packages("dplyr")
library(dplyr)   # for data cleaning
library(psych)   # for function tr() to compute trace of a matrix

data("mtcars")
mtcars
# Center y, X will be standardized in the modelling function
y <- mtcars %>% select(mpg) %>% scale(center = TRUE, scale = FALSE) %>% as.matrix()
mean(y)
sd(y)
X <- mtcars %>% select(-mpg) %>% as.matrix()
# Perform 10-fold cross-validation to select lambda ---------------------------
lambdas_to_try <- 10^seq(-3, 5, length.out = 100)
lambdas_to_try
# Setting alpha = 0 implements ridge regression
ridge_cv <- cv.glmnet(X, y, alpha = 0, lambda = lambdas_to_try,
                      standardize = TRUE, nfolds = 10)
# Plot cross-validation results
plot(ridge_cv)


# Best cross-validated lambda
lambda_cv <- ridge_cv$lambda.min
lambda_cv
# Fit final model, get its sum of squared residuals and multiple R-squared
model_cv <- glmnet(X, y, alpha = 0, lambda = lambda_cv, standardize = TRUE)
y_hat_cv <- predict(model_cv, X)
ssr_cv <- t(y - y_hat_cv) %*% (y - y_hat_cv)
rsq_ridge_cv <- cor(y, y_hat_cv)^2


# Use information criteria to select lambda -----------------------------------
X_scaled <- scale(X)
aic <- c()
bic <- c()
for (lambda in seq(lambdas_to_try)) {
  # Run model
  model <- glmnet(X, y, alpha = 0, lambda = lambdas_to_try[lambda], standardize = TRUE)
  # Extract coefficients and residuals (remove first row for the intercept)
  betas <- as.vector((as.matrix(coef(model))[-1, ]))
  resid <- y - (X_scaled %*% betas)
  # Compute hat-matrix and degrees of freedom
  ld <- lambdas_to_try[lambda] * diag(ncol(X_scaled))
  H <- X_scaled %*% solve(t(X_scaled) %*% X_scaled + ld) %*% t(X_scaled)
  df <- tr(H)
  # Compute information criteria
  aic[lambda] <- nrow(X_scaled) * log(t(resid) %*% resid) + 2 * df
  bic[lambda] <- nrow(X_scaled) * log(t(resid) %*% resid) + 2 * df * log(nrow(X_scaled))
}

# Plot information criteria against tried values of lambdas
plot(log(lambdas_to_try), aic, col = "orange", type = "l",
     ylim = c(190, 260), ylab = "Information Criterion")
lines(log(lambdas_to_try), bic, col = "skyblue3")
legend("bottomright", lwd = 1, col = c("orange", "skyblue3"), legend = c("AIC", "BIC"))

# Fit final model, get its sum of squared residuals and multiple R-squared
model_cv <- glmnet(X, y, alpha = 0, lambda = lambda_cv, standardize = TRUE)
y_hat_cv <- predict(model_cv, X)
ssr_cv <- t(y - y_hat_cv) %*% (y - y_hat_cv)
rsq_ridge_cv <- cor(y, y_hat_cv)^2


# Use information criteria to select lambda -----------------------------------
X_scaled <- scale(X)
aic <- c()
bic <- c()
for (lambda in seq(lambdas_to_try)) {
  # Run model
  model <- glmnet(X, y, alpha = 0, lambda = lambdas_to_try[lambda], standardize = TRUE)
  # Extract coefficients and residuals (remove first row for the intercept)
  betas <- as.vector((as.matrix(coef(model))[-1, ]))
  resid <- y - (X_scaled %*% betas)
  # Compute hat-matrix and degrees of freedom
  ld <- lambdas_to_try[lambda] * diag(ncol(X_scaled))
  H <- X_scaled %*% solve(t(X_scaled) %*% X_scaled + ld) %*% t(X_scaled)
  df <- tr(H)
  # Compute information criteria
  aic[lambda] <- nrow(X_scaled) * log(t(resid) %*% resid) + 2 * df
  bic[lambda] <- nrow(X_scaled) * log(t(resid) %*% resid) + 2 * df * log(nrow(X_scaled))
}

# Plot information criteria against tried values of lambdas
plot(log(lambdas_to_try), aic, col = "orange", type = "l",
     ylim = c(190, 260), ylab = "Information Criterion")
lines(log(lambdas_to_try), bic, col = "skyblue3")
legend("bottomright", lwd = 1, col = c("orange", "skyblue3"), legend = c("AIC", "BIC"))


# Optimal lambdas according to both criteria
lambda_aic <- lambdas_to_try[which.min(aic)]
lambda_bic <- lambdas_to_try[which.min(bic)]

# Fit final models, get their sum of squared residuals and multiple R-squared
model_aic <- glmnet(X, y, alpha = 0, lambda = lambda_aic, standardize = TRUE)
y_hat_aic <- predict(model_aic, X)
ssr_aic <- t(y - y_hat_aic) %*% (y - y_hat_aic)
rsq_ridge_aic <- cor(y, y_hat_aic)^2

model_bic <- glmnet(X, y, alpha = 0, lambda = lambda_bic, standardize = TRUE)
y_hat_bic <- predict(model_bic, X)
ssr_bic <- t(y - y_hat_bic) %*% (y - y_hat_bic)
rsq_ridge_bic <- cor(y, y_hat_bic)^2


# See how increasing lambda shrinks the coefficients --------------------------
# Each line shows coefficients for one variables, for different lambdas.
# The higher the lambda, the more the coefficients are shrinked towards zero.
res <- glmnet(X, y, alpha = 0, lambda = lambdas_to_try, standardize = FALSE)
plot(res, xvar = "lambda")
legend("bottomright", lwd = 1, col = 1:6, legend = colnames(X), cex = .7)

# Lasso Regression
# Perform 10-fold cross-validation to select lambda ---------------------------
lambdas_to_try <- 10^seq(-3, 5, length.out = 100)
# Setting alpha = 1 implements lasso regression
lasso_cv <- cv.glmnet(X, y, alpha = 1, lambda = lambdas_to_try,
                      standardize = TRUE, nfolds = 10)
# Plot cross-validation results
plot(lasso_cv)

# Best cross-validated lambda
lambda_cv <- lasso_cv$lambda.min
# Fit final model, get its sum of squared residuals and multiple R-squared
model_cv <- glmnet(X, y, alpha = 1, lambda = lambda_cv, standardize = TRUE)
y_hat_cv <- predict(model_cv, X)
ssr_cv <- t(y - y_hat_cv) %*% (y - y_hat_cv)
rsq_lasso_cv <- cor(y, y_hat_cv)^2


# See how increasing lambda shrinks the coefficients --------------------------
# Each line shows coefficients for one variables, for different lambdas.
# The higher the lambda, the more the coefficients are shrinked towards zero.
res <- glmnet(X, y, alpha = 1, lambda = lambdas_to_try, standardize = FALSE)
plot(res, xvar = "lambda")
legend("bottomright", lwd = 1, col = 1:6, legend = colnames(X), cex = .7)

# Ridge vs. Lasso
# compare the multiple R-squared of various models we have estimated

rsq <- cbind("R-squared" = c(rsq_ridge_cv, rsq_ridge_aic, rsq_ridge_bic,  rsq_lasso_cv))
rownames(rsq) <- c("ridge cross-validated", "ridge AIC", "ridge BIC", "lasso cross_validated")
print(rsq)

# Elastic Net
install.packages("caret")
library(caret)

# Set training control
train_control <- trainControl(method = "repeatedcv",
                              number = 5,
                              repeats = 5,
                              search = "random",
                              verboseIter = TRUE)

# Train the model
elastic_net_model <- train(mpg ~ .,
                           data = cbind(y, X),
                           method = "glmnet",
                           preProcess = c("center", "scale"),
                           tuneLength = 25,
                           trControl = train_control)

# Check multiple R-squared
y_hat_enet <- predict(elastic_net_model, X)
rsq_enet <- cor(y, y_hat_enet)^2
