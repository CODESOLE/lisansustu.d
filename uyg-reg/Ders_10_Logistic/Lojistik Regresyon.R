x1 <- c(131,125,131,119,136,138,139,125,131,134,129,134,126,132,141,131,135,132,139,132,126,135,134,128,130,138,128,127,131,124,
        137,129,132,130,134,140,138,136,136,126,137,137,136,137,129,135,129,134,138,136,132,133,138,130,136,134,136,133,138,138,
        137,136,128,130,138,126,136,126,132,139,143,141,145,137,142,139,138,137,133,145,138,131,143,134,132,137,129,140,147,136)

x2 <- c(138,131,132,132,143,137,130,136,134,134,138,121,129,136,140,134,137,133,136,131,133,135,124,134,130,135,132,129,136,138,
        141,133,138,134,134,133,138,145,131,136,129,139,126,133,142,138,135,125,134,135,130,131,137,127,133,123,137,131,133,133,
        123,131,126,134,127,138,138,126,132,135,120,136,135,134,135,134,125,135,125,129,136,129,126,124,127,125,128,135,129,133)

x3 <- c(89,92,99,96,100,89,108,93,102,99,95,95,109,100,100,97,103,93,96,101,102,103,93,103,104,100,93,106,114,101,
        96,93,87,106,96,98,95,99,92,95,100,97,101,90,104,102,92,90,96,94,91,100,94,99,91,95,101,100,100,91,
        91,95,91,92,86,101,97,92,99,92,95,101,95,93,96,95,99,96,95,89,92,97,88,91,97,85,81,103,87,97)

x4 <- c(49,48,50,54,54,56,48,48,51,51,50,53,51,50,51,54,50,53,50,49,51,47,53,50,49,55,53,48,54,46,
        52,47,48,50,45,50,47,55,46,56,53,50,50,49,47,55,50,60,51,53,52,50,51,45,49,52,54,55,55,46,
        50,49,57,52,47,52,58,45,55,54,51,54,56,53,52,47,51,54,50,47,46,44,54,55,52,57,52,48,48,51)

donem <- c(1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
           2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,
           0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0)

data <- data.frame(x1,x2,x3,x4,donem)
data$donem <- as.factor(data$donem)
str(data)


boxplot(x1~donem, data=data,
        names=c("MÖ 4000","MÖ 1850","MS 150"),
        ylab="Kafatasýnýn Geniþliði (mm)",
        xlab="Ait Olunan Dönem",
        col=c("orange","yellow","pink"),border="brown")

boxplot(x2~donem, data=data,
        names=c("MÖ 4000","MÖ 1850","MS 150"),
        ylab="Kafatasý Ýle Bregma Arasýndaki Yükseklik (mm)",
        xlab="Ait Olunan Dönem",
        col=c("orange","yellow","pink"),border="brown")

boxplot(x3~donem, data=data,
        names=c("MÖ 4000","MÖ 1850","MS 150"),
        ylab="Kafatasý Ýle Elveo Arasýndaki Uzunluk (mm)",
        xlab="Ait Olunan Dönem",
        col=c("orange","yellow","pink"),border="brown")

boxplot(x4~donem, data=data,
        names=c("MÖ 4000","MÖ 1850","MS 150"),
        ylab="Burun Yüksekliði (mm)",
        xlab="Ait Olunan Dönem",
        col=c("orange","yellow","pink"),border="brown")


c <- cor(data[,-5]) 
c
library(corrplot)
corrplot(c,method = "circle",type = "upper")

##çok kategorili model
library(nnet)
data$donem2 <- relevel(data$donem, ref = "0")
model <- multinom(donem2 ~ x1 + x2 + x3 + x4, data = data, model=T)
summary(model)
BIC(model)

##katsayýlarýn anlamlýlýðý için wald testi 
ztest <- summary(model)$coefficients/summary(model)$standard.errors
ztest
ztablo <- abs(qnorm(0.025))
ztablo

##tüm olasýlý alt kümeler için bilgi kriterleri
summary(multinom(donem2 ~ x1 + x2 + x3 , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1 + x2 + x3 , data = data, model=T))

summary(multinom(donem2 ~ x1 + x2 + x4 , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1 + x2 + x4 , data = data, model=T))

summary(multinom(donem2 ~ x1 + x3 + x4 , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1 + x3 + x4 , data = data, model=T))

summary(multinom(donem2 ~ x2 + x3 + x4 , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x2 + x3 + x4 , data = data, model=T))

summary(multinom(donem2 ~ x1 + x2  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1 + x2  , data = data, model=T))

summary(multinom(donem2 ~ x1 + x3  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1 + x3  , data = data, model=T))

summary(multinom(donem2 ~ x1 + x4  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1 + x4  , data = data, model=T))

summary(multinom(donem2 ~ x2 + x3  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x2 + x3  , data = data, model=T))

summary(multinom(donem2 ~ x2 + x4  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x2 + x4  , data = data, model=T))

summary(multinom(donem2 ~ x3 + x4  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x3 + x4  , data = data, model=T))

summary(multinom(donem2 ~ x1  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x1  , data = data, model=T))

summary(multinom(donem2 ~ x2  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x2  , data = data, model=T))

summary(multinom(donem2 ~ x3  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x3  , data = data, model=T))

summary(multinom(donem2 ~ x4  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ x4  , data = data, model=T))

summary(multinom(donem2 ~ 1  , data = data, model=T))$AIC
BIC(multinom(donem2 ~ 1  , data = data, model=T))


##x1,x2,x3 deðiþkenleri ile model
model1 <- multinom(donem2 ~ x1 + x2 + x3 , data = data, model=T)
summary(model1)
BIC(model1)

y<-donem
I<-numeric()
for(i in 1:dim(data)[1]){I[i]<-1}

fit_value1 <- numeric()
for(i in 1:dim(data)[1]){
  fit_value1[i]<-max(model1[["fitted.values"]][i,])
}
fit_value1
#model1 için log-olabilirlik deðeri
ll_model1<-numeric()
for(i in 1:dim(data)[1]){
  ll_model1[i]<-y[i]*(log(fit_value1,base=exp(1))[i])+(1-y[i])*(log(I-fit_value1,base=exp(1))[i])
}
sum(ll_model1)


##sadece sabit terim ile model
model_bos <- multinom(donem2 ~ 1 , data = data, model=T)

fit_value_none <- numeric()
for(i in 1:dim(data)[1]){
  fit_value_none[i]<-max(model_bos[["fitted.values"]][i,])}
fit_value_none
#model_bos için log-olabilirlik deðeri
ll_none<-numeric()
for(i in 1:dim(data)[1]){
  ll_none[i]<-y[i]*(log(fit_value_none,base=exp(1))[i])+(1-y[i])*(log(I-fit_value_none,base=exp(1))[i])
}
sum(ll_none)

#olabilirlik oraný test istatistiði
LR <- (-2)*(sum(ll_none)-sum(ll_model1))
LR

#kikare tablo deðeri
qchisq(.95, df=3)


##x1,x3 deðiþkenleri ile model
model2 <- multinom(donem2 ~ x1 + x3 , data = data, model=T)

fit_value2 <- numeric()
for(i in 1:dim(data)[1]){
  fit_value2[i]<-max(model2[["fitted.values"]][i,])
}
ll_model2<-numeric()
#model2 için log-olabilirlik deðeri
for(i in 1:dim(data)[1]){
  ll_model2[i]<-y[i]*(log(fit_value2,base=exp(1))[i])+(1-y[i])*(log(I-fit_value2,base=exp(1))[i])
}
sum(ll_model2)

#olabilirlik oraný test istatistiði
LR_2 <- (-2)*(sum(ll_none)-sum(ll_model2))
LR_2

#kikare tablo deðeri
qchisq(.95, df=2)


##model1 ve model2 karþýlaþtýrýlmasý
LR_3 <- (-2)*(sum(ll_model2)-sum(ll_model1))
LR_3

#kikare tablo deðeri
qchisq(.95, df=1)

##x1,x2,x3 deðiþkenlerinin dönemlere göre daðýlým grafiði
library(rgl)
library(car)
scatter3d(x = x3, y = x2, z = x1, groups = data$donem,
          surface=FALSE, ellipsoid = TRUE,revolutions=3)


##belirleme katsayýlarý
R2_cs <- 1-exp((-2/dim(data)[1])*(sum(ll_model1)-sum(ll_none)))
R2_cs
R2_n <- R2_cs/(1-exp((2*sum(ll_model1)/dim(data)[1])))
R2_n


head(model1[["fitted.values"]])

fit_y <- numeric()
fit <- model1[["fitted.values"]]
for(i in 1:dim(data)[1]){
  if(max(fit[i,])==fit[i,1]){
    fit_y[i]<-0
  }else if(max(fit[i,])==fit[i,2]){
    fit_y[i]<-1
  }else if(max(fit[i,])==fit[i,3]){
    fit_y[i]<-2
  }
}

comparison <- data.frame(y, fit_y)

xtabs(~ fit_y + y, data = comparison)

