
install.packages("faraway")
library(faraway)

data(savings)

g <- lm(sr ~ pop15+pop75+dpi+ddpi,savings)
summary(g)

g <- lm(sr ~ pop15+pop75+I(dpi/1000)+ddpi,savings)
summary(g)

scsav <- data.frame(scale(savings))
g <- lm(sr ~ ., scsav)
summary(g)

data(longley)
x <- as.matrix(longley[,-7])
e <- eigen(t(x) %*% x)
dimnames(e$vectors)[[2]] <- paste("EV",1:6)
dimnames(e$vectors)[[1]] <- paste(colnames(longley[,-7]))
round(e$vec,3)
x

e <- eigen(cor(x))
e$values
dimnames(e$vectors)[[2]] <- paste("EV",1:6)
dimnames(e$vectors)[[1]] <- paste(colnames(longley[,-7]))
round(e$vec,3)

plot(e$values,type="l",xlab="EV no.")

nx <- scale(x)
enx <- nx %*% e$vec
g <- lm(longley$Emp ~ enx)
summary(g)

round(summary(g)$cov.unscaled,2)

g2 <- lm(longley$Emp ~ enx[,1:2]) # ilk 2 ozvektor bagimsiz degisken
summary(g2)


par(mfrow=c(3,2))
for(i in 1:6) plot(longley[,6],longley[,i],xlab="Year",
                     ylab=names(longley)[i])

summary(lm(Employed ~ Year + I(Unemployed-Armed.Forces),longley))

# partial least squares

x <- as.matrix(longley[,-7])
y <- longley$Emp
cx <- sweep(x,2,apply(x,2,mean))
cy <- y -mean(y)

# or centering by scale function
cx <- scale(x, center=TRUE, scale=FALSE)
cy <- scale(y, center=TRUE, scale=FALSE)

#PCR via mva package (more direct way), pca scores=XZ

install.packages("mva")
library(mva)
ex <- princomp(cx)
g <- lm(cy ~ ex$scores -1)
summary(g)

# we have the regression on just first PC
g <- lm(cy ~ ex$scores[,1] -1)
summary(g)

# we compute the first component T1 of the partial least squares regression

b1 <- numeric(6)
for(i in 1:6){
  b1[i] <- crossprod(cx[,i],cy)/crossprod(cx[,i],cx[,i])
  }
b1
ncx <- sweep(cx,2,b1,"*")
t1 <- apply(ncx,1,mean)

gpls1 <- lm(cy ~ t1 -1)
summary(gpls1)

#An alternative weighting scheme assigns the weights proportional 
# to the variances of the variables

varx <- apply(cx,2,var)
vncx <- sweep(ncx,2,varx,"*")
t1a <- apply(vncx,1,sum)/sum(varx)
gpls1a <- lm(cy ~ t1a -1)
summary(gpls1a)

# we compute the second component of the PLS
cx2 <- matrix(0,16,6)
for(i in 1:6){
  cx2[,i] <- lm(cx[,i] ~ t1-1)$res
  }
cy2 <- lm(cy ~ t1 -1)$res
b2 <- numeric(6)
for(i in 1:6){
  b2[i] <- crossprod(cx2[,i],cy2)/crossprod(cx2[,i],cx2[,i])
  }
ncx2 <- sweep(cx2,2,b2,"*")
t2 <- apply(ncx2,1,mean)

# correlation of the components
cor(t1,t2)

# add t2 to the regression
gpls2 <- lm(cy ~ t1+t2 -1)
summary(gpls2)

# Compare the coefficient of t1 with that above. 
# Now compare this fit to the two component PCR
g <- lm(cy ~ ex$scores[,1:2] -1)
summary(g)

# using pls package
install.packages("tidyverse")
install.packages("caret")
install.packages("pls")

library(tidyverse)
library(caret)
library(pls)

set.seed(123)
pcr_fit = pcr(Employed~., data = longley, scale = TRUE)
summary(pcr_fit)
#let first 2 eigenvectors are predicors
DENEME= lm(Employed~pcr_fit$scores[,1:2], data=longley)
summary(DENEME)

#10 fold cross-validation
set.seed(1)
pcr_fit = pcr(Employed~., data = longley, scale = TRUE, validation = "CV")
summary(pcr_fit)
par(mfrow=c(1,1))
validationplot(pcr_fit, val.type = "MSEP")

pcr_fit2 = pcr(Employed~., data = longley, scale = TRUE, ncomp = 3)
summary(pcr_fit2)

# Partial Least Squares
pls_fit = plsr(Employed~., data = longley, scale = TRUE, validation = "CV")
summary(pls_fit)
par(mfrow=c(1,1))
validationplot(pls_fit, val.type = "MSEP")
pls_fit2 = plsr(Employed~., data = longley, scale = TRUE, ncomp = 3)
summary(pls_fit2)


