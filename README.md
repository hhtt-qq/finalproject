# finalproject

**BST260 Final Project | Harvard T.H. Chan School of Public Health | Fall 2026**

This project investigates two public health research questions using R: the association between body mass index (BMI) and systolic blood pressure, and seasonal differences in waterborne disease outbreak size.

Both studies use publicly available health data and apply data cleaning, visualization, statistical inference, regression modeling, and sensitivity analyses. The findings highlight meaningful patterns in public health data while acknowledging the limitations of observational analyses.

## Study 1: BMI and Systolic Blood Pressure

Using NHANES data, this study examined 4,353 complete sample records from adults aged 40 years and older.

After adjusting for age, sex, and race, each one-unit increase in BMI was associated with an estimated **0.178 mmHg increase in systolic blood pressure** (cluster-robust 95% CI: 0.050–0.305).

The association was positive but relatively small. Sensitivity analyses supported the overall finding, although the observational design does not establish causality.

![Association between BMI and systolic blood pressure](https://hhtt-qq.github.io/finalproject/articles/nhanes_analysis_files/figure-html/unnamed-chunk-10-1.png)

**[Read the full NHANES analysis](https://hhtt-qq.github.io/finalproject/articles/nhanes_analysis.html)**

## Study 2: Seasonal Differences in Waterborne Disease Outbreak Size

Using 3,106 reported waterborne outbreaks from CDC data covering 1971–2023, this study investigated whether outbreak size varied across seasons.

Summer had the highest median outbreak size (**12 illnesses**, compared with **6 in winter**). After adjusting for calendar year and water exposure type, the estimated geometric mean outbreak size in summer was **50.8% higher than in winter** (robust 95% CI for the ratio: 1.301–1.747).

These findings suggest seasonal differences in reported outbreak severity, although reporting limitations and the observational design restrict causal interpretation.

![Waterborne disease outbreak size by season](https://hhtt-qq.github.io/finalproject/articles/waterborne_analysis_files/figure-html/unnamed-chunk-16-1.png)

**[Read the full CDC Waterborne analysis](https://hhtt-qq.github.io/finalproject/articles/waterborne_analysis.html)**

## Project Pages

- [Project Homepage](https://hhtt-qq.github.io/finalproject/)
- [Research Proposal](https://hhtt-qq.github.io/finalproject/articles/proposal.html)
- [Study 1: NHANES Analysis](https://hhtt-qq.github.io/finalproject/articles/nhanes_analysis.html)
- [Study 2: Waterborne Analysis](https://hhtt-qq.github.io/finalproject/articles/waterborne_analysis.html)

## Installation

```r
remotes::install_github("hhtt-qq/finalproject")
```

## Package Function

The package provides a reusable function for converting month numbers into seasons.

```r
library(finalproject)

get_season(1:12)
```

## Author

Shengtian Huang

## Course Resources

- [Project Instructions](https://vjcitn.github.io/bst260project-template/articles/instructions.html)
- [Project Suggestions](https://vjcitn.github.io/bst260project-template/articles/stubs.html)

## AI Use Disclosure

#### AI Model:*OpenAI ChatGPT (GPT-6.2)
#### Representative Prompts and Requests:
1. Please help me improve the wording and clarity of this explanation.
2. This command returned an error. Could you explain the cause and suggest a solution?
3. Please provide some ideas on how to structure a data analysis report.
#### Role of AI:
With the assistance of AI, I improved my English expression and gained a better understanding of how to organize a scientific data analysis report. Since this was my first time developing a report of this kind, AI provided helpful guidance throughout the process. 
