README for Reproducing the Results in the Article Titled “MME-IS: Marginal mean estimation via importance sampling’’

Section 1. Table of Contents (ToC):

Within the relative root folder “Code_Repro”, there are three subfolders:
•	“1_sim”: To reproduce results of Tables 1, 2 and 3 in the main article and Web Tables 1 and 2 in the Supplementary Material, with a number of simulation iterations of 10^5.

•	“2_sim_light”: To reproduce results of Web Tables 3, 4, 5, 6 and 7 in the Supplementary Material, with a reduced number of simulation iterations of 10^3. The objective is to provide a set of results that can be reproduced in a relatively short time (approximately 10 minutes). 

•	“3_case_dummy”: To reproduce results of Web Figures 1 and 2 in the Supplementary Material based on dummy data for the case study in Section 5 of the main article. The actual data for Section 5 of the main article need to be obtained separately with details in the “Data Availability” section of the main article. 

Section 2. Folder “1_sim”:

•	Run the R code file “1_sim.R” to generate results of Tables 1, 2 and 3 in the main article, and Web Tables 1 and 2 in the Supplementary Material. Since the computation for 5 tables may take ~10 hours, we provide results with a reduced number of simulation iterations in the next section. 

•	In the subfolder “results”, all intermediate results are saved as follows:
o	“0_sim_all_results.csv”: all simulation results.
o	“1_sim_Table_1.csv”: results of Table 1 in the main article.
o	“2_sim_Table_2.csv”: results of Table 2 in the main article.
o	“3_sim_Table_3.csv”: results of Table 3 in the main article.
o	“4_sim_Web_Table_1.csv”: results of Web Table 1 in the supp material.
o	“5_sim_Web_Table_2.csv”: results of Web Table 2 in the supp material.

•	Run time and hardware: ~12 hours on a MacBook Pro with 32GB of memory and 10 cores. 

•	Parallel computing: Set “n.cluster = 8” in the code to enable parallel computing. 

•	Version information of the software with R command “sessionInfo()”:
-> sessionInfo()

R version 4.3.2 (2023-10-31)
Platform: aarch64-apple-darwin20 (64-bit)
Running under: macOS 26.6.2

Matrix products: default
BLAS:   /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib
LAPACK: /Library/Frameworks/R.framework/Versions/4.3-arm64/Resources/lib/libRlapack.dylib;  LAPACK version 3.11.0

locale:
[1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8

time zone: America/Chicago
tzcode source: internal

attached base packages:
[1] parallel  splines   stats     graphics  grDevices utils     datasets  methods  
[9] base    

other attached packages:
[1] xtable_1.8-4      xgboost_1.7.6.1   glmnet_4.1-8      Matrix_1.6-1.1  
[5] grf_2.4.0         e1071_1.7-14      doParallel_1.0.17 iterators_1.0.14
[9] foreach_1.5.2    

loaded via a namespace (and not attached):
 [1] codetools_0.2-19   shape_1.4.6        lattice_0.21-9     grid_4.3.2        
 [5] data.table_1.14.10 proxy_0.4-27       class_7.3-22       compiler_4.3.2    
 [9] tools_4.3.2        survival_3.5-7     Rcpp_1.0.12        jsonlite_1.8.8    
Section 3. Folder “2_sim_light”:

•	Run the R code file “2_sim_light.R” to generate results of Web Tables 3, 4, 5, 6 and 7 in the Supplementary Material. These 5 tables used a reduced number of simulation iterations. 

•	In the subfolder “results”, all intermediate results are saved as follows:
o	“0_sim_light_all_results”: all simulation results.
o	“1_sim_Web_Table_3”: results of Web Table 3 in the supp material.
o	“2_sim_Web_Table_4”: results of Web Table 4 in the supp material.
o	“3_sim_Web_Table_5”: results of Web Table 5 in the supp material.
o	“4_sim_Web_Table_6”: results of Web Table 6 in the supp material.
o	“5_sim_Web_Table_7”: results of Web Table 7 in the supp material.

•	Run time and hardware: ~8 minutes on a MacBook Pro with 32GB of memory and 10 cores. 

•	Parallel computing: Set “n.cluster = 8” in the code to enable parallel computing.

•	Version information of the software with R command “sessionInfo()”: Same as in Section 2 for the folder “1_sim”.

Section 4. Folder “3_case_dummy”:

•	Run the R code file “3_case_dummy.R” to generate results of Web Figures 1 and 2 in the Supplementary Material. These two figures are based on dummy data of the case study in Section 5 of the main article. The actual data for Section 5 of the main article need to be obtained separately with details in the “Data Availability” section of the main article.

•	In the subfolder “results”, all intermediate results are saved as follows:
o	“0_case_dummy_all_results”: all simulation results.
o	“1_Web_Figure_1”: results of Web Figure 1 in the supp material.
o	“2_Web_Figure_2”: results of Web Figure 2 in the supp material.

•	Run time and hardware: ~30 minutes on a MacBook Pro with 32GB of memory and 10 cores. 

•	Parallel computing: Not used. 

•	Version information of the software with R command “sessionInfo()”:

-> sessionInfo()
R version 4.3.2 (2023-10-31)
Platform: aarch64-apple-darwin20 (64-bit)
Running under: macOS 26.6.2

Matrix products: default
BLAS:   /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib
LAPACK: /Library/Frameworks/R.framework/Versions/4.3-arm64/Resources/lib/libRlapack.dylib;  LAPACK version 3.11.0

locale:
[1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8

time zone: America/Chicago
tzcode source: internal

attached base packages:
[1] parallel  splines   stats     graphics  grDevices utils     datasets  methods  
[9] base    

other attached packages:
 [1] latex2exp_0.9.6     ggplot2_3.5.2       betareg_3.2-3       pracma_2.4.4      
 [5] numDeriv_2016.8-1.1 xtable_1.8-4        xgboost_1.7.6.1     glmnet_4.1-8      
 [9] Matrix_1.6-1.1      grf_2.4.0           e1071_1.7-14        doParallel_1.0.17  
[13] iterators_1.0.14    foreach_1.5.2      

loaded via a namespace (and not attached):
 [1] sandwich_3.1-1     generics_0.1.3     class_7.3-22       shape_1.4.6      
 [5] stringi_1.8.3      lattice_0.21-9     magrittr_2.0.3     grid_4.3.2        
 [9] RColorBrewer_1.1-3 jsonlite_1.8.8     nnet_7.3-19        Formula_1.2-5    
[13] survival_3.5-7     scales_1.4.0       codetools_0.2-19   modeltools_0.2-24
[17] cli_3.6.5          crayon_1.5.2       rlang_1.1.6        withr_3.0.2      
[21] tools_4.3.2        flexmix_2.3-20     dplyr_1.1.4        vctrs_0.6.5      
[25] R6_2.6.1           stats4_4.3.2       zoo_1.8-12         proxy_0.4-27      
[29] lifecycle_1.0.4    stringr_1.5.1      pkgconfig_2.0.3    pillar_1.11.0    
[33] gtable_0.3.6       data.table_1.14.10 glue_1.8.0         Rcpp_1.0.12      
[37] tibble_3.3.0       lmtest_0.9-40      tidyselect_1.2.1   rstudioapi_0.15.0
[41] farver_2.1.2       compiler_4.3.2  

