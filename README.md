
# finalproject

This project was completed as part of BST260 at the Harvard T.H. Chan School of Public Health in Fall 2026.

## Project Overview

This project investigates two public health research questions using R. Both analyses include data preparation, descriptive statistics, visualization, statistical inference, regression modeling, and sensitivity analyses.

## Study 1: BMI and Systolic Blood Pressure

This study examines the association between BMI and systolic blood pressure among adults aged 40 years and older using NHANES data.

After adjusting for age, sex, and race, higher BMI was associated with slightly higher systolic blood pressure. The positive association remained consistent across sensitivity analyses.

## Study 2: Seasonal Differences in Waterborne Disease Outbreak Size

This study examines seasonal differences in the size of reported waterborne disease outbreaks using CDC data from 1971 to 2023.

After adjusting for calendar year and water exposure type, the geometric mean outbreak size was approximately 50.8% higher in summer than in winter. This finding remained consistent across sensitivity analyses.

## Project Website

- [Project Homepage](https://hhtt-qq.github.io/finalproject/)
- [Project Proposal](https://hhtt-qq.github.io/finalproject/articles/proposal.html)
- [NHANES Analysis](https://hhtt-qq.github.io/finalproject/articles/nhanes_analysis.html)
- [CDC Waterborne Analysis](https://hhtt-qq.github.io/finalproject/articles/waterborne_analysis.html)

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
