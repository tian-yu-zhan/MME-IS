
## This file generates Web Figures 1 and 2 based on a dummy simulated data for Section 5 of the main article. 
## The variable n.itt specifies number of grid search. The default value is 100. 

## relative folder path
# setwd("C:/Users/zhantx/OneDrive - AbbVie Inc (O365)/TZ/code/CDF/1_code/Code_Repro/3_case_dummy/")
setwd("~/1_doc/Research/AbbVie/CDF/1_code/Code_Repro/3_case_dummy/")

library(splines)
library(numDeriv)
library(pracma)
library(betareg)
library(ggplot2)
library(latex2exp)

## sample size based on the real data
n.sample = 185

## generate dummy data
data.in = data.frame(
  
  ## two covariates after standardization
  "x1" = rnorm(n.sample, 0, 1),
  "x2" = rnorm(n.sample, 0, 1),
  
  ## outcome variable
  "VAL_GLUC" = abs(rnorm(n.sample, mean = 9, sd = 3)),
  
  ## variable to determine group
  "VAL_CRP" = rnorm(n.sample, 10, 1) 
)

## number of grid search
n.itt = 100
cutoff.vec = seq(from = 7, to = 11, length.out = n.itt)

## group indicator based on the variable of CRP
grp.cutoff = median(data.in$VAL_CRP)
data.in$grp = 1
data.in$grp[data.in$VAL_CRP<=grp.cutoff] = 2

## tables to store results
out.DS.mat = out.IS.mat = matrix(NA, nrow = n.itt, ncol = 2)

## group index
for (grp.ind in 1:2){
  
## grid search index
for (itt in 1:n.itt){
  print(itt)
  set.seed(itt)
  cutoff.target = cutoff.vec[itt]

  ## generate data subset of the group grp.ind
  data.in.temp.1 = data.in
  data.in.temp.1$y = as.numeric(data.in$VAL_GLUC<=cutoff.target)
  data.in.temp = data.in.temp.1[data.in$grp==grp.ind, ]
  
  ## implement the proposed method to estimate the conditional mean
  sp.fit = glm(y ~ bs(x1, df = 10, degree = 3)+
                bs(x2, df = 10, degree = 3), 
              data = data.in.temp,
              family = "binomial")

  ## DS to estimate the marginal mean
  x1.sim = rnorm(100, mean = 0.5, sd = 0.8)
  x2.sim = rnorm(100, mean = -0.5, sd = 0.8)
  
  DS.out = mean(predict(sp.fit, type="response", 
                        newdata=data.frame("x1"=x1.sim, 
                                           "x2"=x2.sim)))
  
  ## IS to estimate the marginal mean
  x.norm.const.data.base = seq(from = -5, to = 5, length.out = 10^3)
  x1.norm.const.data = rep(x.norm.const.data.base, 10^3)
  x2.norm.const.data = rep(x.norm.const.data.base, each = 10^3)
  
  norm.const = sum(abs((predict(sp.fit, type="response", 
                                    newdata=data.frame("x1"=x1.norm.const.data, 
                                                       "x2"=x2.norm.const.data))))*
                     dnorm(x1.norm.const.data, mean = 0.5, sd = 0.8)*
                     dnorm(x2.norm.const.data, mean = -0.5, sd = 0.8)*
                     (10*10/10^6))
  
  ## output: PDF from IS; inputs: two covariate values
  pdf.b.func = function(x1.pdf, x2.pdf){
    abs((predict(sp.fit, type="response", 
                     newdata=data.frame("x1"=x1.pdf, 
                                        "x2"=x2.pdf))))*
      dnorm(x1.pdf, mean = 0.5, sd = 0.8)*
      dnorm(x2.pdf, mean = -0.5, sd = 0.8)/norm.const
  }
  
  ## To compute CDF
  n.itt.base = 200
  samp.x.base = seq(from = -5, to = 5, length.out = n.itt.base)
  samp.x1 = rep(samp.x.base, n.itt.base)
  samp.x2 = rep(samp.x.base, each = n.itt.base)
  
  samp.y = pdf.b.func(samp.x1, samp.x2)
  
  cumsum.y = rep(NA, n.itt.base^2)
  
  for (cumsum.ind in 1:(n.itt.base^2)){
    cumsum.y[cumsum.ind] = sum(samp.y[(samp.x1<=samp.x1[cumsum.ind])&
                                        (samp.x2<=samp.x2[cumsum.ind])]*
                                 (10*10/n.itt.base^2))
  }
  
  ## simulate Ph3 data
  n.sam.b = 100
  sample.b.temp = runif(n.sam.b)
  x1.sam.b = x2.sam.b = rep(NA, n.sam.b)
  for (sam.b.ind in 1:n.sam.b){
    sam.ind = which.min(abs(cumsum.y-sample.b.temp[sam.b.ind]))
    x1.sam.b[sam.b.ind] = samp.x1[sam.ind]
    x2.sam.b[sam.b.ind] = samp.x2[sam.ind]
  }
  
  IS.out = mean(predict(sp.fit, type="response", 
                       newdata=data.frame("x1"=x1.sam.b, 
                                          "x2"=x2.sam.b))*
                 dnorm(x1.sam.b, mean = 0.5, sd = 0.8)*
                  dnorm(x2.sam.b, mean = -0.5, sd = 0.8)/
                 (pdf.b.func(x1.sam.b, x2.sam.b))
  )
  
  ## write DS and IS results to table
  out.DS.mat[itt, grp.ind] = DS.out
  out.IS.mat[itt, grp.ind] = IS.out
}
}
  
## mean differences between groups of large v.s. small CRP
out.IS.vec = out.IS.mat[, 1] - out.IS.mat[, 2] 
out.DS.vec = out.DS.mat[, 1] - out.DS.mat[, 2] 

data.beta.1 = data.frame("y" = out.IS.mat[, 1], "x1" = cutoff.vec)
data.beta.2 = data.frame("y" = out.IS.mat[, 2], "x1" = cutoff.vec)

## compute gradient of mu
sp.final.fit.1 = lm(y ~ bs(x1, df = 6, degree = 2),
                         data = data.beta.1)
sp.final.fit.2 = lm(y ~ bs(x1, df = 6, degree = 2),
                         data = data.beta.2)

## output: gradient; input: covariate
grad.func <- function(x) {
  return(as.numeric(predict(sp.final.fit.1, type="response", 
                 newdata = data.frame("x1" = x))-
           predict(sp.final.fit.2, type="response", 
                   newdata = data.frame("x1" = x))))
}

grad.vec = sapply(1:length(cutoff.vec), 
                  function(x.ind){grad(grad.func, x = cutoff.vec[x.ind])})

## write all raw results to file
data.out = data.frame("cutoff" = cutoff.vec,
                      "DS" = out.DS.vec,
                      "IS" = out.IS.vec,
                      "der" = grad.vec)
write.csv(data.out, "results/0_case_dummy_all_results.csv")

###############################################
## generate Web Figures 1 and 2 in the supp material
data.plot.1 = data.frame("x" = cutoff.vec,
                         "y" = grad.func(cutoff.vec))

## optimal covariate value to maximize gradient
opt.x = cutoff.vec[which.max(grad.vec)]

## Web Figure 1
png("results/1_Web_Figure_1.png", width = 1600, height = 1200)
ggplot.fit = ggplot(data.plot.1, aes(x = x, y = y)) +
  # geom_point(size = 8)+
  geom_line( 
            size = 4)+ 
  geom_vline(xintercept = opt.x, linetype = "dashed", size = 2)+
  annotate("text", 
           x = opt.x+0.4, y = 0.05, 
           label = TeX("$\\eta^* = 7.0$"), size = 18)+
  #scale_linetype_manual(values=c("solid",  "dotted", "longdash")) + 
  scale_x_continuous(breaks = c(8, 9, 10, 11))+
  scale_y_continuous(breaks = c(-0.2, 0, 0.2, 0.4, 0.6), 
                     limits = c(-0.2, 0.6))+
  labs(title = "") +
  ylab (TeX("$\\hat{\\mu}(\\eta)$")) + 
  xlab(TeX("$\\eta$")) +
  theme_bw()+
  theme(plot.background = element_rect(fill = "transparent"),
        plot.margin = unit(c(2,1,1,1),units="lines"),
        text = element_text(size=50),
        axis.text.x = element_text(colour="black",size=40,angle=0,hjust=.5,vjust=.5,face="plain"),
        axis.text.y = element_text(colour="black",size=45,angle=0,hjust=1,vjust=0,face="plain"),
        axis.title.x = element_text(colour="black",size=45,angle=0,hjust=.5,vjust=0,face="plain"),
        axis.title.y = element_text(colour="black",size=45,angle=90,hjust=.5,vjust=.5,face="plain"),
        legend.text = element_text(colour="black", size = 45, face = "plain"),
        legend.title = element_text(colour="black", size = 45, face = "plain"),
        legend.key.size = unit(10,"line"),
        legend.position="bottom", plot.title = element_text(hjust = 0.5),
        legend.box="vertical",
        strip.background = element_blank(),
        strip.placement = "outside",
        panel.spacing = unit(10, "lines"))+
  guides(shape=guide_legend(nrow=3,byrow=TRUE),
         linetype=guide_legend(nrow=3,byrow=TRUE),
         color=guide_legend(nrow=3,byrow=TRUE))
print(ggplot.fit)
dev.off()

## Web Figure 2
data.plot.2 = data.frame("x" = cutoff.vec,
                         "y" = grad.vec)
png("results/1_Web_Figure_2.png", width = 1600, height = 1200)
ggplot.fit = ggplot(data.plot.2, aes(x = x, y = y)) +
  # geom_point(size = 8)+
  geom_line( 
    size = 4)+ 
  #scale_linetype_manual(values=c("solid",  "dotted", "longdash")) + 
  scale_x_continuous(breaks = c(7, 8, 9, 10, 11))+
  scale_y_continuous(breaks = c(-1.5, -1, -0.5, 0, 0.5, 1, 1.5), 
                     limits = c(-1.5, 1.5))+
  labs(title = "") +
  geom_vline(xintercept = opt.x, linetype = "dashed", size = 2)+
  annotate("text", 
           x = opt.x+0.4, y = 0.05, 
           label = TeX("$\\eta^* = 7.0$"), size = 18)+
  ylab (TeX("$d\\hat{\\mu}/d\\eta$")) + 
  xlab(TeX("$\\eta$")) +
  theme_bw()+
  theme(plot.background = element_rect(fill = "transparent"),
        plot.margin = unit(c(2,1,1,1),units="lines"),
        text = element_text(size=50),
        axis.text.x = element_text(colour="black",size=40,angle=0,hjust=.5,vjust=.5,face="plain"),
        axis.text.y = element_text(colour="black",size=45,angle=0,hjust=1,vjust=0,face="plain"),
        axis.title.x = element_text(colour="black",size=45,angle=0,hjust=.5,vjust=0,face="plain"),
        axis.title.y = element_text(colour="black",size=45,angle=90,hjust=.5,vjust=.5,face="plain"),
        legend.text = element_text(colour="black", size = 45, face = "plain"),
        legend.title = element_text(colour="black", size = 45, face = "plain"),
        legend.key.size = unit(10,"line"),
        legend.position="bottom", plot.title = element_text(hjust = 0.5),
        legend.box="vertical",
        strip.background = element_blank(),
        strip.placement = "outside",
        panel.spacing = unit(10, "lines"))+
  guides(shape=guide_legend(nrow=3,byrow=TRUE),
         linetype=guide_legend(nrow=3,byrow=TRUE),
         color=guide_legend(nrow=3,byrow=TRUE))
print(ggplot.fit)
dev.off()














