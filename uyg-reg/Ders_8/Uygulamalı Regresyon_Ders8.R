
install.packages("faraway")
library(faraway)

g <- lm(Employed ~ ., longley)
summary(g)
round(cor(longley[,-7]),3)

x <- as.matrix(longley[,-7])
e <- eigen(t(x) %*% x)
e$val

sqrt(e$val[1]/e$val)

summary(lm(x[,1] ~ x[,-1]))$r.squared
1/(1-0.99262)

vif(x)
cor(x[,-c(3,4)])
summary(lm(Employed ~ Armed.Forces + Unemployed + Year,longley))
x <- as.matrix(cbind(1,longley[,-7]))
solve(t(x) %*% x) %*% t(x) %*% longley[,7]

# Ridge regression

library(MASS)
gr <- lm.ridge(Employed ~ .,longley,lambda = seq(0,0.1,0.001))
matplot(gr$lambda,t(gr$coef),type="l",xlab=expression(lambda),
          ylab=expression(hat(beta)))
abline(h=0,lwd=2)

select(gr)
abline(v=0.00428)

gr$coef[,gr$lam == 0.03]
gr$coef[,1]

#Stepwise regression

data(state)
statedata <- data.frame(state.x77,row.names=state.abb,check.names=T)
g <- lm(Life.Exp ~ ., data=statedata)
summary(g)

g <- update(g, . ~ . - Area)
summary(g)

g <- update(g, . ~ . - Illiteracy)
summary(g)

g <- update(g, . ~ . - Income)
summary(g)

# AIC
g <- lm(Life.Exp ~ ., data=statedata)
step(g)

#Cp
install.packages("leaps")
library(leaps)
x <- model.matrix(g)[,-1]
y <- statedata$Life
g <- leaps(x,y)
par(mfrow=c(1,1))
Cpplot(g)

#AdjR
adjr <- leaps(x,y,method="adjr2")
maxadjr(adjr,8)

h <- hat(x)
names(h) <- state.abb
rev(sort(h))
l <- leaps(x[-2,],y[-2],method="adjr2")
maxadjr(l)

par(mfrow=c(3,3))
for(i in 1:8) boxplot(state.x77[,i],main=dimnames(state.x77)[[2]][i])
nx <- cbind(log(x[,1]),x[,2],log(x[,3]),x[,4:6],log(x[,7]))
par(mfrow=c(3,3))
apply(nx,2,boxplot)

a <- leaps(nx,y,method="adjr2")
maxadjr(a)








