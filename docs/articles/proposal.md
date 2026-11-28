# Final Project Proposal

**To: BST260 Teaching Team, Fall 2026**

## Project Overview

This project will examine two public health datasets using R. The first
analysis will investigate the association between body mass index and
systolic blood pressure using NHANES data. The second analysis will
examine seasonal differences in the size of reported waterborne disease
outbreaks in the United States.

## Study 1: BMI and Systolic Blood Pressure

### Research Question

How is body mass index associated with systolic blood pressure among
U.S. adults aged 40 years and older?

### Data Source, Population, and Unit of Analysis

The data will be obtained from the NHANES dataset in the R package
NHANES, which is based on the 2009–2010 and 2011–2012 National Health
and Nutrition Examination Survey cycles.

The study population will consist of adults aged 40 years and older. The
unit of analysis will be an individual survey sample record. Repeated
participant IDs resulting from the resampling process of the dataset
will be retained in the primary analysis.

### Exposure Variable

The exposure variable is body mass index (BMI), measured in kg/m². BMI
will be treated as a continuous variable without categorization. Records
with missing BMI values will be excluded from the analysis.

### Outcome Variable

The outcome variable is average systolic blood pressure (BPSysAve),
measured in mmHg. It will be treated as a continuous variable. Records
with missing blood pressure measurements will be excluded.

### Confounders

Age, sex, and race will be included as potential confounders based on
subject-matter reasoning.

Age may be associated with both BMI and blood pressure. Sex-related
differences in body composition and physiology may also influence both
variables. Differences in social and environmental conditions across
racial groups may contribute to differences in BMI and blood pressure.

Age will be treated as a continuous variable, while sex and race will be
treated as categorical variables. Complete-case analysis will be used
for the selected variables.

### Analysis Plan

Descriptive statistics and visualizations will be used to summarize the
variables of interest. Simple linear regression will first examine the
association between BMI and systolic blood pressure. Multiple linear
regression will then be used to adjust for age, sex, and race.

Regression coefficients, confidence intervals, and model diagnostics
will be reported. The limitations of using resampled survey data will be
discussed, and a sensitivity analysis using unique participant IDs will
be considered.

## Study 2: Seasonal Differences in Waterborne Disease Outbreak Size

### Research Question

How does the size of reported waterborne disease outbreaks vary across
seasons in the United States?

### Data Source, Population, and Unit of Analysis

The data will be obtained from the CDC outbreak dataset named
waterborne, provided in the course project template.

The study population will consist of reported outbreaks in the United
States from 1971 to 2023 with water as the primary mode of transmission.
The unit of analysis will be an individual reported outbreak.

### Exposure Variable

The exposure variable is season, derived from the reported outbreak
month. It will be coded as a categorical variable with four levels:

- Spring: March, April, and May
- Summer: June, July, and August
- Fall: September, October, and November
- Winter: December, January, and February

Records with missing or invalid month values will be excluded from the
seasonal analysis.

### Outcome Variable

The outcome variable is outbreak size, measured by the number of
reported illnesses per outbreak (illnesses).

It is a discrete quantitative count variable rather than a categorical
variable. Because outbreak size is expected to be right-skewed, a log
transformation will be considered for regression analysis. Records with
missing illness counts will be excluded.

### Confounders

Calendar year and water exposure type will be included as potential
confounders based on subject-matter reasoning.

Calendar year will account for potential changes in surveillance,
reporting practices, and water safety over time. Water exposure type
will be included because different sources of water exposure may be
associated with both season and outbreak size.

Calendar year will be treated as a numerical variable, while water
exposure type will be treated as a categorical variable. Records with
missing values in these variables will be excluded from the adjusted
regression analysis.

### Analysis Plan

The original nested list will be converted into a tidy data frame.
Descriptive statistics and visualizations will be used to examine
outbreak characteristics and seasonal patterns.

The median and interquartile range of outbreak size will be reported for
each season. A Kruskal-Wallis test will be used to compare outbreak size
distributions across seasons.

A regression model using log-transformed outbreak size will then be used
to examine seasonal differences after adjusting for calendar year and
water exposure type.

## Expected Limitations

Both studies are observational, so the results will be interpreted as
associations rather than causal effects.

The NHANES analysis may be affected by missing data, survey resampling,
and unmeasured confounding. The CDC analysis may be affected by
incomplete outbreak reporting and changes in surveillance practices over
time.
