
install.packages("faraway")
library(faraway)


g <- lm(sr ~ .,savings)
summary(g)

g <- update(g, . ~ . - pop15)
summary(g)

pa <- 100-savings$pop15-savings$pop75
g <- lm(sr ~ pa + pop15 + pop75 + dpi + ddpi, data=savings)
summary(g)
x <- as.matrix(cbind(1,pa,savings[,-1]))
dimnames(x) <- list(row.names(savings),c("int","pa","p15","p75","dpi","ddpi"))
e <- eigen(t(x) %*% x)
signif(e$values,3)
signif(e$vectors,3)

pae <- pa +0.001*(runif(50)-0.5)
ge <- lm(sr ~ pae+pop15+pop75+dpi+ddpi,savings)
summary(ge)

x0 <- data.frame(pop15=32,pop75=3,dpi=700,ddpi=3)
g <- lm(sr ~ pop15 + pop75 + dpi + ddpi, data=savings)
g2 <- lm(sr ~ pop75 + dpi + ddpi, data=savings)
g3 <- lm(sr ~ pop75 + ddpi, data=savings)
g4 <- lm(sr ~ pop75, data=savings)

predict(g,x0)
predict(g2,x0)
predict(g3,x0)
predict(g4,x0)

grid <- seq(0,10,0.1)
p <- predict(g4,data.frame(pop75=grid),se=T)
cv <- qt(0.975,48)
matplot(grid,cbind(p$fit,p$fit-cv*p$se,p$fit+cv*p$se),lty=c(1,2,2),
          type="l",xlab="pop75",ylab="Saving")
rug(savings$pop75)

x <- 10*runif(50)
y <- x+rnorm(50)
gx <- lm(y ~ x)
summary(gx)

z <- x + rnorm(50)
gz <- lm(y ~ z)
summary(gz)

z2 <- x+5*rnorm(50)
gz2 <- lm(y ~ z2)
summary(gz2)

matplot(cbind(x,z,z2),y,xlab="x",ylab="y")
abline(gx,lty=1)
abline(gz,lty=2)
abline(gz2,lty=5)

bc <- numeric(1000)
for(i in 1:1000){
   y <- x + rnorm(50)
   z <- x + 5*rnorm(50)
   g <- lm(y ~ z)
   bc[i] <- g$coef[2]
}
summary(bc)

data(longley)
g <- lm(Employed ~ GNP + Population, data=longley)
summary(g,cor=T)

cor1 <- cbind.data.frame(1,longley$GNP, longley$Population)
cor(cor1) 

cor(g$res[-1],g$res[-16])

x <- model.matrix(g)
Sigma <- diag(16)
Sigma <- 0.31041^abs(row(Sigma)-col(Sigma))
Sigi <- solve(Sigma)
xtxi <- solve(t(x) %*% Sigi %*% x)
beta <- xtxi %*% t(x) %*% Sigi %*% longley$Empl
beta

res <- longley$Empl - x %*% beta
sig <- sqrt(sum(res^2)/g$df)
sqrt(diag(xtxi))*sig

sm <- chol(Sigma)
smi <- solve(t(sm))
sx <- smi %*% x
sy <- smi %*% longley$Empl
lm(sy ~ sx-1)$coef
cor(res[-1],res[-16])

library(nlme)
g <- gls(Employed ~ GNP + Population,
           correlation=corAR1(form= ~Year), data=longley)
summary(g)
intervals(g)

data(strongx)
strongx
g <- lm(crossx ~ energy, strongx, weights=sd^-2)
summary(g)

gu <- lm(crossx ~ energy, strongx)
summary(gu)

plot(crossx ~ energy, data=strongx)
abline(g)
abline(gu,lty=2)

data(strongx)
g <- lm(crossx ~ energy, weights=sd^-2, strongx)
plot(strongx$energy,strongx$crossx,xlab="Energy",ylab="Crossection")
abline(g$coef)
1.66^2*8
1-pchisq(22.045,8)

g2 <- lm(crossx ~ energy + I(energy^2), weights=sd^-2, strongx)
summary(g2)
0.679^2*7
1-pchisq(3.32273,7)
x <- seq(0.05,0.35,by=0.01)
lines(x,g2$coef[1]+g2$coef[2]*x+g2$coef[3]*x^2,lty=2)

data(corrosion)
corrosion
g <- lm(loss ~ Fe, data=corrosion)
summary(g)
plot(corrosion$Fe,corrosion$loss,xlab="Iron content",ylab="Weight loss")
abline(g$coef)

ga <- lm(loss ~ factor(Fe), data=corrosion)
points(corrosion$Fe,ga$fit,pch=18)
anova(g,ga)

gp <- lm(loss ~ Fe+I(Fe^2)+I(Fe^3)+I(Fe^4)+I(Fe^5)+I(Fe^6),corrosion)
plot(loss ~ Fe, data=corrosion,ylim=c(60,130))
points(corrosion$Fe,ga$fit,pch=18)
grid <- seq(0,2,len=50)
lines(grid,predict(gp,data.frame(Fe=grid)))






