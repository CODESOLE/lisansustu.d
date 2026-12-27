
install.packages("faraway")
library(faraway)

data(savings)
g <- lm(sr ~ pop15 + pop75 + dpi + ddpi, savings)
plot(g$res,ylab="Residuals",main="Index plot of residuals")

sort(g$res)[c(1,50)]

x <- model.matrix(g)
lev <- hat(x)
plot(lev,ylab="Leverages",main="Index plot of Leverages")
abline(h=2*5/50)
sum(lev)

countries <- row.names(savings)
names(lev) <- countries
lev[lev > 0.2]

gs <- summary(g)
gs$sig
stud <- g$res/(gs$sig*sqrt(1-lev))
plot(stud,ylab="Studentized Residuals",main="Studentized Residuals")

jack <- rstudent(g)
plot(jack,ylab="Jacknife Residuals",main="Jacknife Residuals")
jack[abs(jack)==max(abs(jack))]
qt(.05/(50*2),44)

data(star)
plot(star$temp,star$light,xlab="log(Temperature)",
       ylab="log(Light Intensity)")

ga <- lm(light ~ temp, data=star)
abline(ga)

range(rstudent(ga))

ga <- lm(light ~ temp, data=star, subset=(temp>3.6))
abline(ga$coef,lty=2)

cook <- cooks.distance(g)
plot(cook,ylab="Cooks distances")

gl <- lm(sr ~ pop15+pop75+dpi+ddpi,savings,subset=(cook < max(cook)))
summary(gl)

summary(g)

ginf <- lm.influence(g)
plot(ginf$coef[,2],ginf$coef[,3],xlab="Change in pop15 coef",
       ylab="Change in pop75 coef")

gj <- lm(sr ~ pop15+pop75+dpi+ddpi,savings,
         subset=(countries != "Japan"))
summary(gj)

g <- lm(sr ~ pop15+pop75+dpi+ddpi,savings)
plot(g$fit,g$res,xlab="Fitted",ylab="Residuals")
abline(h=0)
plot(g$fit,abs(g$res),xlab="Fitted",ylab="|Residuals|")

summary(lm(abs(g$res) ~ g$fit))

par(mfrow=c(3,3))
for(i in 1:9) plot(1:50,rnorm(50))
for(i in 1:9) plot(1:50,(1:50)*rnorm(50))
for(i in 1:9) plot(1:50,sqrt((1:50))*rnorm(50))
for(i in 1:9) plot(1:50,cos((1:50)*pi/25)+rnorm(50))
par(mfrow=c(1,1))

plot(savings$pop15,g$res,xlab="Population under 15",ylab="Residuals")
plot(savings$pop75,g$res,xlab="Population over 75",ylab="Residuals")

var(g$res[savings$pop15 > 35])/var(g$res[savings$pop15 <35])
table(savings$pop15 > 35)
1-pf(2.7851,22,26)

gg <- lm(Species ~ Area + Elevation + Scruz + Nearest + Adjacent, gala)
plot(gg$fit,gg$res,xlab="Fitted",ylab="Residuals",
     main="Untransformed Response")

gs <- lm(sqrt(Species) ~ Area+ Elevation+ Scruz+ Nearest+ Adjacent, gala)
plot(gs$fit,gs$res,xlab="Fitted",ylab="Residuals",
     main="Square root Response")

d <- lm(sr ~ pop75 + dpi + ddpi,savings)$res
m <- lm(pop15 ~ pop75 + dpi + ddpi,savings)$res
plot(m,d,xlab="pop15 residuals",ylab="Saving residuals",
       main="Partial Regression")

lm(d ~ m)$coef
g$coef
abline(0,g$coef['pop15'])

plot(savings$pop15,g$res+g$coef['pop15']*savings$pop15,xlab="pop'n under 15",
     ylab="Saving(adjusted)",main="Partial Residual")
abline(0,g$coef['pop15'])

prplot(g,1)

g1 <- lm(sr ~ pop15+pop75+dpi+ddpi,savings,subset=(pop15 > 35))
g2 <- lm(sr ~ pop15+pop75+dpi+ddpi,savings,subset=(pop15 < 35))
summary(g1)

qqnorm(g$res,ylab="Raw Residuals")
qqline(g$res)

qqnorm(rstudent(g),ylab="Studentized residuals")
abline(0,1)

hist(g$res,10)
boxplot(g$res,main="Boxplot of savings residuals")

oldpar <- par()
par(mfrow=c(3,3))
for(i in 1:9) qqnorm(rnorm(50))
for(i in 1:9) qqnorm(exp(rnorm(50)))
for(i in 1:9) qqnorm(rcauchy(50))
for(i in 1:9) qqnorm(runif(50))
par(oldpar)

halfnorm(lm.influence(g)$hat,labs=countries,ylab="Leverages")
halfnorm(cooks.distance(g),labs=countries,ylab="Cook Statistics")

data(airquality)
airquality

pairs(airquality,panel=panel.smooth)

g <- lm(Ozone ~ Solar.R + Wind + Temp,airquality)
summary(g)
plot(g$fit,g$res,xlab="Fitted",ylab="Residuals",
     main="Untransformed Response")

gl <- lm(log(Ozone) ~ Solar.R + Wind + Temp,airquality)
plot(gl$fit,gl$res,xlab="Fitted",ylab="Residuals",main="Logged Response")

res <- rep(NA,153)
res[as.numeric(row.names(na.omit(airquality)))] <- gl$res

plot(res,ylab="Residuals",main="Index plot of residuals")

plot(res[-153],res[-1],xlab=expression(hat(epsilon)[i]),
     ylab=expression(hat(epsilon)[i+1]))

summary(lm(res[-1] ~ -1+res[-153]))


























