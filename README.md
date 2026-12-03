README for Reproducing the Results in the Article Titled “MME-IS: Marginal mean estimation via importance sampling’’

Section 1. Table of Contents (ToC):

Within the relative root folder “Code_Repro”, there are three subfolders:<br>

•	“1_sim”: To reproduce results of Tables 1, 2 and 3 in the main article and Web Tables 1 and 2 in the Supplementary Material, with a number of simulation iterations of 10^5.<br>

•	“2_sim_light”: To reproduce results of Web Tables 3, 4, 5, 6 and 7 in the Supplementary Material, with a reduced number of simulation iterations of 10^3. The objective is to provide a set of results that can be reproduced in a relatively short time (approximately 10 minutes). <br>

•	“3_case_dummy”: To reproduce results of Web Figures 1 and 2 in the Supplementary Material based on dummy data for the case study in Section 5 of the main article. The actual data for Section 5 of the main article need to be obtained separately with details in the “Data Availability” section of the main article. 

Section 2. Folder “1_sim”:

•	Run the R code file “1_sim.R” to generate results of Tables 1, 2 and 3 in the main article, and Web Tables 1 and 2 in the Supplementary Material. Since the computation for 5 tables may take ~10 hours, we provide results with a reduced number of simulation iterations in the next section. 

•	In the subfolder “results”, all intermediate results are saved as follows:<br>
o	“0_sim_all_results.csv”: all simulation results.<br>
o	“1_sim_Table_1.csv”: results of Table 1 in the main article.<br>
o	“2_sim_Table_2.csv”: results of Table 2 in the main article.<br>
o	“3_sim_Table_3.csv”: results of Table 3 in the main article.<br>
o	“4_sim_Web_Table_1.csv”: results of Web Table 1 in the supp material.<br>
o	“5_sim_Web_Table_2.csv”: results of Web Table 2 in the supp material.

•	Run time and hardware: ~12 hours on a MacBook Pro with 32GB of memory and 10 cores. 

•	Parallel computing: Set “n.cluster = 8” in the code to enable parallel computing. 

Section 3. Folder "2_sim_light":

•	Run the R code file “2_sim_light.R” to generate results of Web Tables 3, 4, 5, 6 and 7 in the Supplementary Material. These 5 tables used a reduced number of simulation iterations. 

•	In the subfolder “results”, all intermediate results are saved as follows:
o	“0_sim_light_all_results”: all simulation results.<br>
o	“1_sim_Web_Table_3”: results of Web Table 3 in the supp material.<br>
o	“2_sim_Web_Table_4”: results of Web Table 4 in the supp material.<br>
o	“3_sim_Web_Table_5”: results of Web Table 5 in the supp material.<br>
o	“4_sim_Web_Table_6”: results of Web Table 6 in the supp material.<br>
o	“5_sim_Web_Table_7”: results of Web Table 7 in the supp material.<br>

•	Run time and hardware: ~8 minutes on a MacBook Pro with 32GB of memory and 10 cores. 

•	Parallel computing: Set “n.cluster = 8” in the code to enable parallel computing.

Section 4. Folder “3_case_dummy”:

•	Run the R code file “3_case_dummy.R” to generate results of Web Figures 1 and 2 in the Supplementary Material. These two figures are based on dummy data of the case study in Section 5 of the main article. The actual data for Section 5 of the main article need to be obtained separately with details in the “Data Availability” section of the main article.

•	In the subfolder “results”, all intermediate results are saved as follows:
o	“0_case_dummy_all_results”: all simulation results.<br>
o	“1_Web_Figure_1”: results of Web Figure 1 in the supp material.<br>
o	“2_Web_Figure_2”: results of Web Figure 2 in the supp material.<br>

•	Run time and hardware: ~30 minutes on a MacBook Pro with 32GB of memory and 10 cores. 

•	Parallel computing: Not used. 


