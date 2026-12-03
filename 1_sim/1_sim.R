
## This file generates results of Tables 1, 2 and 3 in the main article, and Web Tables 1 and 2 in the Supplementary Material. 
## The variable n.cluster specifies the number of clusters for parallel computing. The default value is 8.
## The variable n.itt specifies number of simulation iterations. The default value is 10^5. 

## relative folder path
# setwd("C:/Users/zhantx/OneDrive - AbbVie Inc (O365)/TZ/code/CDF/1_code/Code_Repro/1_sim/")
setwd("~/1_doc/Research/AbbVie/CDF/1_code/Code_Repro/1_sim/")

## load R packages
library(splines)
library(doParallel)
library(e1071)
library(grf)
library(glmnet)
library(xgboost)
library(xtable)

time.start = Sys.time()

## number of clusters for parallel computing:
n.cluster = 8 

## number of simulation iterations:
n.itt = 10^5

## number of scenarios
n.scen = 16
final.out.mat = matrix(NA, nrow=n.scen, ncol = 3+16+12)

for (scen.ind in c(1:16)){

  print(scen.ind)

## Specify parameters settings for different scenarios
if (scen.ind==1){n.ph3.ind=1; mean.ph3.ind=1; target.true.ind=1}  
if (scen.ind==2){n.ph3.ind=1; mean.ph3.ind=1; target.true.ind=2}  
if (scen.ind==3){n.ph3.ind=1; mean.ph3.ind=1; target.true.ind=3}  
if (scen.ind==4){n.ph3.ind=1; mean.ph3.ind=1; target.true.ind=4}  

if (scen.ind==5){n.ph3.ind=1; mean.ph3.ind=2; target.true.ind=1}  
if (scen.ind==6){n.ph3.ind=1; mean.ph3.ind=2; target.true.ind=2}  
if (scen.ind==7){n.ph3.ind=1; mean.ph3.ind=2; target.true.ind=3} 
if (scen.ind==8){n.ph3.ind=1; mean.ph3.ind=2; target.true.ind=4} 

if (scen.ind==9){n.ph3.ind=2; mean.ph3.ind=1; target.true.ind=1}  
if (scen.ind==10){n.ph3.ind=2; mean.ph3.ind=1; target.true.ind=2}  
if (scen.ind==11){n.ph3.ind=2; mean.ph3.ind=1; target.true.ind=3} 
if (scen.ind==12){n.ph3.ind=2; mean.ph3.ind=1; target.true.ind=4} 

if (scen.ind==13){n.ph3.ind=2; mean.ph3.ind=2; target.true.ind=1}  
if (scen.ind==14){n.ph3.ind=2; mean.ph3.ind=2; target.true.ind=2}  
if (scen.ind==15){n.ph3.ind=2; mean.ph3.ind=2; target.true.ind=3}  
if (scen.ind==16){n.ph3.ind=2; mean.ph3.ind=2; target.true.ind=4}  

## sample size for the Phase 3 trial
n.ph3 = 200

## sample size for the Phase 2 trial
if (n.ph3.ind==1){
  n.ph2 = 80
} else{
  n.ph2 = 120
}

## mean of the Phase 3 trial
mean.ph3 = 0

## mean of the Phase 2 trial
if (mean.ph3.ind==1){
  mean.ph2 = 0  
} else {
  mean.ph2 = 0.5
}

## specify functio forms of c(x) with input of covariate x and output as c(x)
target.true.1.func = function(x.in){
  -0.1*x.in + 1
}

target.true.2.func = function(x.in){
  (sin(x.in*4) + 1)/2
}

target.true.3.func = function(x.in){
  1/(1+exp(-x.in*10))
}

target.true.4.func = function(x.in){
  pnorm(x.in*4)
}

if (target.true.ind==1){
  target.true.func = target.true.1.func
} else if (target.true.ind==2){
  target.true.func = target.true.2.func
} else if (target.true.ind==3){
  target.true.func = target.true.3.func
} else {
  target.true.func = target.true.4.func
}

## compute the true marginal mean
true.x = rnorm(10^7, mean = mean.ph3, sd = 1)
true.y.data = target.true.func(true.x)
true.y = mean(true.y.data)

## the value of x to evaluate the conditional mean
cond.x.vec = c(-0.5, 1)
cond.y.true.vec = target.true.func(cond.x.vec)

####################################################################
cl = makeCluster(n.cluster)
registerDoParallel(cl)
out.mat.temp = foreach(itt = 1:n.itt) %dopar% {

  library(splines)
  library(e1071)
  library(grf)
  library(glmnet)
  library(xgboost)
  
  ## set random seed
  set.seed(itt + scen.ind*n.itt)
  
  ## simulate ph2 data
  data.ph2.x = rnorm(n.ph2, mean.ph2, 1)
  data.ph2.y = target.true.func(data.ph2.x) + rnorm(n.ph2, 0, 0.1*true.y)
  data.ph2 = data.frame("x" = data.ph2.x,
                        "y" = data.ph2.y)
  
  ##########################################################
  ### implement the proposed method with splines to estimate conditional effect
  k.cv = 5
  sp.cv.mat = matrix(NA, nrow = k.cv, ncol = 4)
  for (k.cv.ind in 1:k.cv){
    val.ind = (1:(n.ph2/k.cv))+(k.cv.ind-1)*(n.ph2/k.cv)
    train.ind = (1:n.ph2)[-val.ind]
    data.ph2.temp = data.ph2[train.ind, ]
    
    sp.fit.1 = lm(y ~ bs(x, df = 16, degree = 5), data = data.ph2.temp)
    sp.fit.2 = lm(y ~ bs(x, df = 26, degree = 5), data = data.ph2.temp)
    sp.fit.3 = lm(y ~ bs(x, df = 14, degree = 3), data = data.ph2.temp)
    sp.fit.4 = lm(y ~ bs(x, df = 24, degree = 3), data = data.ph2.temp)
    
    sp.cv.mat[k.cv.ind, ] = c(
      mean((data.ph2.y[val.ind] - predict(sp.fit.1, 
              newdata = data.frame("x" = data.ph2.x[val.ind])))^2),
      mean((data.ph2.y[val.ind] - predict(sp.fit.2, 
                  newdata = data.frame("x" = data.ph2.x[val.ind])))^2),
      mean((data.ph2.y[val.ind] - predict(sp.fit.3, 
                newdata = data.frame("x" = data.ph2.x[val.ind])))^2),
      mean((data.ph2.y[val.ind] - predict(sp.fit.4, 
              newdata = data.frame("x" = data.ph2.x[val.ind])))^2)
    )
    
  }
  
  sp.cv.vec = apply(sp.cv.mat, 2, mean)
  sp.cv.ind = which.min(sp.cv.vec)
  
  if (sp.cv.ind==1){
    spline_model = lm(y ~ bs(x, df = 16, degree = 5), data = data.ph2)
  } else if (sp.cv.ind==2){
    spline_model = lm(y ~ bs(x, df = 26, degree = 5), data = data.ph2)
  } else if (sp.cv.ind==3){
    spline_model = lm(y ~ bs(x, df = 14, degree = 3), data = data.ph2)
  } else if (sp.cv.ind==4){
    spline_model = lm(y ~ bs(x, df = 24, degree = 3), data = data.ph2)
  }
  
  sp.y.est.vec = predict(spline_model, 
                         newdata = data.frame("x" = cond.x.vec))
  
  ## SLR with simple linear regression
  lm.fit = lm(y ~ x, data = data.ph2)
  lm.y.est.vec = predict(lm.fit, 
                         newdata = data.frame("x" = cond.x.vec))
  
  ## SVM
  cost.val.cv = c(1, 2)
  gamma.val.vec = c(1, 2)
  svm.cv = tune(svm, y~x,
                data = data.ph2,
                kernel ="radial",
                ranges = list(cost = cost.val.cv, gamma = gamma.val.vec)
                )
  
  svm.fit =svm(y~x, data=data.ph2, kernel ="radial",
               cost = as.numeric(svm.cv$best.parameters[1]),
               gamma = as.numeric(svm.cv$best.parameters[2]))
  svm.y.est.vec = predict(svm.fit, 
                         newdata = data.frame("x" = cond.x.vec))
  
  ## generalized regression forest
  x.rf = data.frame("x" = data.ph2[, "x"])
  rf.fit = regression_forest(X = x.rf, 
                             Y = data.ph2[, "y"], 
                             seed=1)
  rf.pred = predict(rf.fit, data.frame("x" = cond.x.vec))$predictions
  
  ## glmnet
  x.glmnet = data.frame("x0" = 0,
                        "x1" = data.ph2[, "x"])
  
  cv.glmnet = cv.glmnet(x = as.matrix(x.glmnet), y = data.ph2[, "y"])
  
  glmnet.fit = glmnet(x = x.glmnet, y = data.ph2[, "y"],
                      lambda = cv.glmnet$lambda.min)
  glmnet.pred = as.numeric(predict(glmnet.fit, type = "response",
                        newx = as.matrix(cbind(c(0, 0), 
                                   cond.x.vec))))
  
  ## xgboost
  xg.fit = xgboost(as.matrix(x.rf), 
                   as.numeric(data.ph2[, "y"]),  nrounds = 100,
                   verbose=FALSE)
  xg.pred = predict(xg.fit, as.matrix(cond.x.vec), validate_features = TRUE)
  
  ############################################################
  ## implement the proposed method to estimate the marginal mean; output: c(x), input: covariate
  target.func = function(x.in){
    # (sin(x.in*4) + 1)/2
    pmax(0.01+min(data.ph2.y), 
         pmin(max(data.ph2.y)-0.01,predict(spline_model, 
                                 newdata = data.frame("x" = x.in))))
  }
  
  ## simulate Ph3 data
  sample.a = rnorm(n.ph3, mean = mean.ph3, sd = 1) ## target population
  
  ## implement DS 
  sample.ds = sample.a
  den.a = density(sample.a)
  a.den.1 = with(den.a, approxfun(x, y, rule=2))

  ## implement IS in the proposed method
  norm.const.data = seq(from = -10, to = 10, length.out = 10^3)
  norm.const = sum(abs(target.func(norm.const.data))*a.den.1(norm.const.data)*
                     (20/10^3))
  
  ## compute output PDF with input as covariate
  pdf.b.func = function(x.pdf){
    abs(target.func(x.pdf))*a.den.1(x.pdf)/norm.const
  }
  
  samp.x = seq(from = -10, to = 10, length.out = 10^4)
  samp.y = pdf.b.func(samp.x)
  
  cumsum.y = cumsum(samp.y)/sum(samp.y)
  
  sample.b.temp = runif(n.ph3)
  sample.b = approx(
    c(0, cumsum.y, 1),
    c(-10, samp.x, 10),
    sample.b.temp
  )$y
  
  ## report DS results
  out.a = mean(target.func(sample.ds))
  
  ## report IS results
  out.b = mean(target.func(sample.b)*a.den.1(sample.b)/
                 (pdf.b.func(sample.b))
  )
  
  
  return(c(out.a - true.y, ## DS of the marginal mean
           out.b - true.y, ## IS of the marginal mean
           sp.y.est.vec - cond.y.true.vec, ## the proposed method
           lm.y.est.vec - cond.y.true.vec, ## linear regression
           svm.y.est.vec - cond.y.true.vec, ## svm
           rf.pred - cond.y.true.vec, ## regression forest
           glmnet.pred - cond.y.true.vec, ## glmnet
           xg.pred - cond.y.true.vec ## xgboost
           ))
}

stopCluster(cl)

out.mat = matrix(unlist(out.mat.temp),
                    nrow = n.itt, ncol = 14, byrow = TRUE)

## write parallel computing results to table
final.out.mat[scen.ind, ] = c(
  n.ph2, mean.ph2, target.true.ind,
  apply(out.mat, 2, mean),
  apply(out.mat, 2, 
        function(x){mean(x^2)})
)

}

colnames(final.out.mat) = c("n_ph2", "mean_ph2", "fun_ind",
                            "bias_M1", "bias_M2",
                            "bias_sp_D1", "bias_sp_D2",
                            "bias_lm_D1", "bias_lm_D2",
                            "bias_svm_D1", "bias_svm_D2",
                            "bias_rf_D1", "bias_rf_D2",
                            "bias_glmnet_D1", "bias_glmnet_D2",
                            "bias_xg_D1", "bias_xg_D2",
                            "MSE_M1", "MSE_M2",
                            "MSE_sp_D1", "MSE_sp_D2",
                            "MSE_lm_D1", "MSE_lm_D2",
                            "MSE_svm_D1", "MSE_svm_D2",
                            "MSE_rf_D1", "MSE_rf_D2",
                            "MSE_glmnet_D1", "MSE_glmnet_D2",
                            "MSE_xg_D1", "MSE_xg_D2"
                            )

final.out.mat = data.frame(final.out.mat)
final.out.mat$MSE_r_marginal = final.out.mat$MSE_M1/final.out.mat$MSE_M2

## write all results to file
write.csv(final.out.mat, "results/0_sim_all_results.csv")

time.diff = difftime(Sys.time(), time.start, units = "mins")
print(time.diff)

#######################################################################
## export simulation results in the main article
final.out.mat = read.csv("results/0_sim_all_results.csv")[,-1]

final.out.mat$fun_ind[final.out.mat$fun_ind==1] = "M1"
final.out.mat$fun_ind[final.out.mat$fun_ind==2] = "M2"
final.out.mat$fun_ind[final.out.mat$fun_ind==3] = "M3"
final.out.mat$fun_ind[final.out.mat$fun_ind==4] = "M4"

## sim table 1 of cond bias
table.sim.1 = data.frame(
  "n_ph2" = final.out.mat$n_ph2,
  "mean_ph2" = final.out.mat$mean_ph2,
  "fun_ind" = final.out.mat$fun_ind,
  "D1_sp" = sprintf('%.2f', final.out.mat$bias_sp_D1),
  "D1_lm" = sprintf('%.2f', final.out.mat$bias_lm_D1),
  "D1_svm" = sprintf('%.2f', final.out.mat$bias_svm_D1),
  "D2_sp" = sprintf('%.2f', final.out.mat$bias_sp_D2),
  "D2_lm" = sprintf('%.2f', final.out.mat$bias_lm_D2),
  "D2_svm" = sprintf('%.2f', final.out.mat$bias_svm_D2)
)

table.sim.1[table.sim.1=="0.00"] = "|b|<0.01"
table.sim.1[table.sim.1=="-0.00"] = "|b|<0.01"

table.sim.1$n_ph2[c(2:8, 10:16)] = ""
table.sim.1$mean_ph2[c(2:4, 6:8, 10:12, 14:16)] = ""

write.csv(table.sim.1, "results/1_sim_Table_1.csv")
print(xtable(table.sim.1), include.rownames = FALSE)

## sim table 2 of cond MSE
table.sim.2 = data.frame(
  "n_ph2" = final.out.mat$n_ph2,
  "mean_ph2" = final.out.mat$mean_ph2,
  "fun_ind" = final.out.mat$fun_ind,
  "D1_sp" = sprintf('%.4f', final.out.mat$MSE_sp_D1),
  "D1_lm" = sprintf('%.4f', final.out.mat$MSE_lm_D1),
  "D1_svm" = sprintf('%.4f', final.out.mat$MSE_svm_D1),
  "D2_sp" = sprintf('%.4f', final.out.mat$MSE_sp_D2),
  "D2_lm" = sprintf('%.4f', final.out.mat$MSE_lm_D2),
  "D2_svm" = sprintf('%.4f', final.out.mat$MSE_svm_D2)
)

table.sim.2[table.sim.2=="0.0000"] = "<0.0001"

table.sim.2$n_ph2[c(2:8, 10:16)] = ""
table.sim.2$mean_ph2[c(2:4, 6:8, 10:12, 14:16)] = ""

write.csv(table.sim.2, "results/2_sim_Table_2.csv")
print(xtable(table.sim.2), include.rownames = FALSE)

## sim 3 of marginal effect
table.sim.3 = data.frame(
  "n_ph2" = final.out.mat$n_ph2,
  "mean_ph2" = final.out.mat$mean_ph2,
  "fun_ind" = final.out.mat$fun_ind,
  "sp" = sprintf('%.3f', final.out.mat$bias_M2),
  "M1" = sprintf('%.3f', final.out.mat$bias_M1),
  "MSE_ratio" = sprintf('%.2f', final.out.mat$MSE_r_marginal)
)

table.sim.3[table.sim.3=="0.000"] = "|b|<0.001"
table.sim.3[table.sim.3=="-0.000"] = "|b|<0.001"

table.sim.3$n_ph2[c(2:8, 10:16)] = ""
table.sim.3$mean_ph2[c(2:4, 6:8, 10:12, 14:16)] = ""

write.csv(table.sim.3, "results/3_sim_Table_3.csv")
print(xtable(table.sim.3), include.rownames = FALSE)

#######################################################################
## export simulation results in the supp material

## supp web table 1 of cond bias
table.sim.4 = data.frame(
  "n_ph2" = final.out.mat$n_ph2,
  "mean_ph2" = final.out.mat$mean_ph2,
  "fun_ind" = final.out.mat$fun_ind,
  "D1_sp" = sprintf('%.2f', final.out.mat$bias_sp_D1),
  "D1_rf" = sprintf('%.2f', final.out.mat$bias_rf_D1),
  "D1_glmnet" = sprintf('%.2f', final.out.mat$bias_glmnet_D1),
  "D1_xg" = sprintf('%.2f', final.out.mat$bias_xg_D1),
  
  "D2_sp" = sprintf('%.2f', final.out.mat$bias_sp_D2),
  "D2_rf" = sprintf('%.2f', final.out.mat$bias_rf_D2),
  "D2_glmnet" = sprintf('%.2f', final.out.mat$bias_glmnet_D2),
  "D2_xg" = sprintf('%.2f', final.out.mat$bias_xg_D2)
)

table.sim.4[table.sim.4=="0.00"] = "|b|<0.01"
table.sim.4[table.sim.4=="-0.00"] = "|b|<0.01"

table.sim.4$n_ph2[c(2:8, 10:16)] = ""
table.sim.4$mean_ph2[c(2:4, 6:8, 10:12, 14:16)] = ""

write.csv(table.sim.4, "results/4_sim_Web_Table_1.csv")
print(xtable(table.sim.4), include.rownames = FALSE)

## supp web table 2 of cond MSE
table.sim.5 = data.frame(
  "n_ph2" = final.out.mat$n_ph2,
  "mean_ph2" = final.out.mat$mean_ph2,
  "fun_ind" = final.out.mat$fun_ind,
  "D1_sp" = sprintf('%.4f', final.out.mat$MSE_sp_D1),
  "D1_rf" = sprintf('%.4f', final.out.mat$MSE_rf_D1),
  "D1_glm" = sprintf('%.4f', final.out.mat$MSE_glmnet_D1),
  "D1_xg" = sprintf('%.4f', final.out.mat$MSE_xg_D1),

  "D2_sp" = sprintf('%.4f', final.out.mat$MSE_sp_D2),
  "D2_rf" = sprintf('%.4f', final.out.mat$MSE_rf_D2),
  "D2_glm" = sprintf('%.4f', final.out.mat$MSE_glmnet_D2),
  "D2_xg" = sprintf('%.4f', final.out.mat$MSE_xg_D2)
)

table.sim.5[table.sim.5=="0.0000"] = "<0.0001"

table.sim.5$n_ph2[c(2:8, 10:16)] = ""
table.sim.5$mean_ph2[c(2:4, 6:8, 10:12, 14:16)] = ""

write.csv(table.sim.5, "results/5_sim_Web_Table_2.csv")
print(xtable(table.sim.5), include.rownames = FALSE)

##########################################################################




