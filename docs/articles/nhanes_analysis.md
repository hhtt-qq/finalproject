# Association Between BMI and Systolic Blood Pressure

## 1 Abstract

Elevated blood pressure is a major cardiovascular health concern, and
understanding its association with body mass index (BMI) may help
characterize related risk factors. This study used NHANES data to
examine the relationship between BMI and systolic blood pressure among
U.S. adults aged 40 years and older. A total of 4,353 complete sample
records were analyzed using linear regression adjusted for age, sex, and
race. Each one-unit increase in BMI was associated with an estimated
0.178 mmHg higher systolic blood pressure (cluster-robust 95% CI:
0.050–0.305). Sensitivity analyses supported a positive association,
although the estimated effect was small and evidence for differences by
sex was inconclusive. The findings are observational and do not
establish causality.

## 2 Introduction

Body mass index (BMI) is a commonly used measure of body weight relative
to height. Understanding its relationship with blood pressure is
important because elevated blood pressure is a major risk factor for
cardiovascular disease.

This study examines the association between BMI and systolic blood
pressure among U.S. adults aged 40 years and older.

## 3 Research Question

How is body mass index associated with systolic blood pressure among
U.S. adults aged 40 years and older?

The analysis will adjust for age, sex, and race as potential
confounders.

## 4 Data Source

The data are obtained from the National Health and Nutrition Examination
Survey (NHANES), conducted by the National Center for Health Statistics
at the CDC.

This analysis uses the NHANES dataset from version 2.1.4 of the R
package NHANES. The dataset contains resampled observations from the
2009–2010 and 2011–2012 survey cycles.

The resampling procedure accounts for the unequal sampling probabilities
in the original survey. As a result, some participant IDs appear more
than once.

Data sources and documentation:

- [CDC NHANES](https://www.cdc.gov/nchs/nhanes/)
- [NHANES R Package](https://cran.r-project.org/package=NHANES)
- [Dataset
  Documentation](https://search.r-project.org/CRAN/refmans/NHANES/html/NHANES.html)

Code

``` r

library(NHANES)
library(dplyr)
library(ggplot2)

data("NHANES")
dim(NHANES)
```

    [1] 10000    77

## 5 Data Preparation

The analysis is restricted to adults aged 40 years and older. Six
variables are selected for participant identification, exposure,
outcome, and covariate adjustment.

| Variable | Description                            | Type        |
|----------|----------------------------------------|-------------|
| ID       | Participant identifier                 | Identifier  |
| BMI      | Body mass index (kg/m²)                | Continuous  |
| BPSysAve | Average systolic blood pressure (mmHg) | Continuous  |
| Age      | Age in years                           | Continuous  |
| Sex      | Sex                                    | Categorical |
| Race1    | Race and ethnicity                     | Categorical |

Code

``` r

nhanes_sub <- NHANES |>
  filter(Age >= 40) |>
  select(ID, BMI, BPSysAve, Age, Sex, Race1)

dim(nhanes_sub)
```

    [1] 4541    6

### 5.1 Missing Data

Code

``` r

colSums(is.na(nhanes_sub))
```

          ID      BMI BPSysAve      Age      Sex    Race1
           0       49      147        0        0        0 

Complete-case analysis is used to exclude observations with missing
values in the selected variables.

Code

``` r

nhanes_clean <- na.omit(nhanes_sub)

dim(nhanes_clean)
```

    [1] 4353    6

Of the 4,541 eligible sample records, 4,353 remain after excluding
records with missing values. Repeated participant IDs are retained in
the primary analysis because they result from the resampling procedure
used in the NHANES dataset.

## 6 Descriptive Statistics

### 6.1 Continuous Variables

The mean, standard deviation, median, minimum, and maximum are
calculated for age, BMI, and systolic blood pressure.

Code

``` r

nhanes_clean |>
  summarise(
    across(
      c(Age, BMI, BPSysAve),
      list(
        mean = mean,
        sd = sd,
        median = median,
        min = min,
        max = max
      )
    )
  ) |>
  t() |>
  round(2)
```

                      [,1]
    Age_mean         57.58
    Age_sd           11.89
    Age_median       56.00
    Age_min          40.00
    Age_max          80.00
    BMI_mean         29.05
    BMI_sd            6.42
    BMI_median       28.10
    BMI_min          15.02
    BMI_max          81.25
    BPSysAve_mean   124.96
    BPSysAve_sd      18.21
    BPSysAve_median 123.00
    BPSysAve_min     78.00
    BPSysAve_max    226.00

### 6.2 Categorical Variables

The distributions of sex and race are summarized using frequencies and
percentages.

Code

``` r

nhanes_clean |>
  count(Sex) |>
  mutate(percentage = round(100 * n / sum(n), 2))
```

         Sex    n percentage
    1 female 2218      50.95
    2   male 2135      49.05

Code

``` r

nhanes_clean |>
  count(Race1) |>
  mutate(percentage = round(100 * n / sum(n), 2))
```

         Race1    n percentage
    1    Black  442      10.15
    2 Hispanic  203       4.66
    3  Mexican  267       6.13
    4    White 3178      73.01
    5    Other  263       6.04

### 6.3 Summary of Descriptive Statistics

The final analytical dataset contains 4,353 complete sample records. The
mean age is 57.58 years (SD = 11.89), the mean BMI is 29.05 kg/m² (SD =
6.42), and the mean systolic blood pressure is 124.96 mmHg (SD = 18.21).

The distribution of sex is relatively balanced, with 50.95% female and
49.05% male records. White is the largest race and ethnicity category,
accounting for 73.01% of the analytical sample.

Both BMI and systolic blood pressure have mean values slightly higher
than their medians. Their distributions will be examined further through
visualization.

## 7 Data Visualization

### 7.1 Distribution of BMI

Code

``` r

ggplot(nhanes_clean, aes(x = BMI)) +
  geom_histogram(binwidth = 2, fill = "steelblue", color = "white") +
  labs(
    x = "BMI (kg/m²)",
    y = "Count"
  ) +
  theme_minimal()
```

![](nhanes_analysis_files/figure-html/unnamed-chunk-8-1.png)

Distribution of BMI among adults aged 40 years and older.

### 7.2 Distribution of Systolic Blood Pressure

Code

``` r

ggplot(nhanes_clean, aes(x = BPSysAve)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white") +
  labs(
    x = "Systolic Blood Pressure (mmHg)",
    y = "Count"
  ) +
  theme_minimal()
```

![](nhanes_analysis_files/figure-html/unnamed-chunk-9-1.png)

Distribution of average systolic blood pressure.

### 7.3 Association Between BMI and Systolic Blood Pressure

Code

``` r

ggplot(nhanes_clean, aes(x = BMI, y = BPSysAve)) +
  geom_point(alpha = 0.2, color = "steelblue") +
  geom_smooth(method = "lm", formula = y ~ x, color = "darkred") +
  labs(
    x = "BMI (kg/m²)",
    y = "Systolic Blood Pressure (mmHg)"
  ) +
  theme_minimal()
```

![](nhanes_analysis_files/figure-html/unnamed-chunk-10-1.png)

Relationship between BMI and systolic blood pressure.

### 7.4 Association by Sex

Code

``` r

ggplot(nhanes_clean, aes(x = BMI, y = BPSysAve, color = Sex)) +
  geom_point(alpha = 0.15) +
  geom_smooth(method = "lm", formula = y ~ x) +
  labs(
    x = "BMI (kg/m²)",
    y = "Systolic Blood Pressure (mmHg)",
    color = "Sex"
  ) +
  theme_minimal()
```

![](nhanes_analysis_files/figure-html/unnamed-chunk-11-1.png)

Relationship between BMI and systolic blood pressure by sex.

### 7.5 Interpretation of Visualizations

The distribution of BMI is right-skewed, with most observations between
20 and 40 kg/m². Systolic blood pressure also shows a right-skewed
distribution, with the highest concentration around 120 mmHg.

The scatterplot suggests a weak positive association between BMI and
systolic blood pressure. However, substantial variation in blood
pressure is observed across BMI levels.

The sex-specific regression lines suggest a positive association among
females and a nearly flat association among males. This pattern
indicates possible effect modification by sex, which will be examined
further through regression analysis.

Several extreme observations are present. Their potential influence will
be evaluated through model diagnostics.

## 8 Linear Regression

### 8.1 Simple Linear Regression

A simple linear regression model is used to examine the unadjusted
association between BMI and systolic blood pressure.

Code

``` r

model1 <- lm(BPSysAve ~ BMI, data = nhanes_clean)

summary(model1)
```


    Call:
    lm(formula = BPSysAve ~ BMI, data = nhanes_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -46.960 -12.042  -1.942  10.032 100.526

    Coefficients:
                 Estimate Std. Error t value Pr(>|t|)
    (Intercept) 119.86982    1.27769   93.82  < 2e-16 ***
    BMI           0.17523    0.04295    4.08 4.58e-05 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 18.18 on 4351 degrees of freedom
    Multiple R-squared:  0.003811,  Adjusted R-squared:  0.003582
    F-statistic: 16.65 on 1 and 4351 DF,  p-value: 4.583e-05

Code

``` r

confint(model1)
```

                      2.5 %      97.5 %
    (Intercept) 117.3648969 122.3747449
    BMI           0.0910316   0.2594316

### 8.2 Multiple Linear Regression

A multiple linear regression model is fitted to examine the association
between BMI and systolic blood pressure after adjusting for age, sex,
and race.

Code

``` r

model2 <- lm(BPSysAve ~ BMI + Age + Sex + Race1,
             data = nhanes_clean)

summary(model2)
```


    Call:
    lm(formula = BPSysAve ~ BMI + Age + Sex + Race1, data = nhanes_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -55.699 -10.587  -1.157   9.079 101.411

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   92.25850    1.99520  46.240  < 2e-16 ***
    BMI            0.17778    0.04061   4.377 1.23e-05 ***
    Age            0.53486    0.02197  24.343  < 2e-16 ***
    Sexmale        2.10016    0.51796   4.055 5.11e-05 ***
    Race1Hispanic -2.77145    1.44387  -1.919 0.054992 .
    Race1Mexican  -3.20290    1.32282  -2.421 0.015507 *
    Race1White    -5.02454    0.86814  -5.788 7.64e-09 ***
    Race1Other    -4.86021    1.33562  -3.639 0.000277 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 17.01 on 4345 degrees of freedom
    Multiple R-squared:  0.1292,    Adjusted R-squared:  0.1278
    F-statistic: 92.07 on 7 and 4345 DF,  p-value: < 2.2e-16

Code

``` r

confint(model2)
```

                        2.5 %      97.5 %
    (Intercept)   88.34689607 96.17009917
    BMI            0.09815648  0.25739442
    Age            0.49178126  0.57793178
    Sexmale        1.08469646  3.11563317
    Race1Hispanic -5.60218085  0.05927216
    Race1Mexican  -5.79631195 -0.60949597
    Race1White    -6.72653385 -3.32253856
    Race1Other    -7.47870612 -2.24171896

### 8.3 Interaction Between BMI and Sex

The exploratory visualization suggests that the association between BMI
and systolic blood pressure may differ by sex. An interaction term is
therefore included in the regression model.

Code

``` r

model3 <- lm(BPSysAve ~ BMI * Sex + Age + Race1,
             data = nhanes_clean)

summary(model3)
```


    Call:
    lm(formula = BPSysAve ~ BMI * Sex + Age + Race1, data = nhanes_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -55.324 -10.569  -1.089   9.074 101.167

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   90.20437    2.18881  41.212  < 2e-16 ***
    BMI            0.24762    0.05088   4.867 1.17e-06 ***
    Sexmale        7.67300    2.50176   3.067 0.002175 **
    Age            0.53251    0.02199  24.221  < 2e-16 ***
    Race1Hispanic -2.57854    1.44566  -1.784 0.074552 .
    Race1Mexican  -3.08090    1.32327  -2.328 0.019945 *
    Race1White    -4.82165    0.87229  -5.528 3.44e-08 ***
    Race1Other    -4.73745    1.33606  -3.546 0.000396 ***
    BMI:Sexmale   -0.19173    0.08421  -2.277 0.022844 *
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 17 on 4344 degrees of freedom
    Multiple R-squared:  0.1302,    Adjusted R-squared:  0.1286
    F-statistic: 81.29 on 8 and 4344 DF,  p-value: < 2.2e-16

Code

``` r

confint(model3)
```

                       2.5 %      97.5 %
    (Intercept)   85.9131828 94.49556433
    BMI            0.1478713  0.34737235
    Sexmale        2.7682678 12.57773722
    Age            0.4894085  0.57561230
    Race1Hispanic -5.4127748  0.25569889
    Race1Mexican  -5.6751837 -0.48660683
    Race1White    -6.5317746 -3.11152365
    Race1Other    -7.3568154 -2.11807982
    BMI:Sexmale   -0.3568150 -0.02663782

Code

``` r

anova(model2, model3)
```

    Analysis of Variance Table

    Model 1: BPSysAve ~ BMI + Age + Sex + Race1
    Model 2: BPSysAve ~ BMI * Sex + Age + Race1
      Res.Df     RSS Df Sum of Sq     F  Pr(>F)
    1   4345 1256847
    2   4344 1255349  1    1498.1 5.184 0.02284 *
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

### 8.4 Interpretation of Regression Results

In the simple linear regression model, a one-unit increase in BMI was
associated with a 0.175 mmHg higher systolic blood pressure (95% CI:
0.091 to 0.259, p = 0.0000458). However, BMI alone explained only 0.38%
of the variation in systolic blood pressure.

After adjusting for age, sex, and race, the estimated association
remained positive. A one-unit increase in BMI was associated with a
0.178 mmHg higher systolic blood pressure (95% CI: 0.098 to 0.257, p =
0.0000123).

The BMI coefficient changed very little after adjustment. The multiple
regression model explained 12.92% of the variation in systolic blood
pressure, compared with 0.38% in the simple regression model.

The interaction model suggested that the association between BMI and
systolic blood pressure differed by sex. The estimated BMI coefficient
was 0.248 mmHg per unit of BMI among females and 0.056 mmHg among males.

The interaction coefficient was -0.192 (95% CI: -0.357 to -0.027), with
a p-value of 0.0228. However, adding the interaction term only increased
R-squared from 0.1292 to 0.1302.

Overall, the results suggest a positive but small association between
BMI and systolic blood pressure. The association may be stronger among
females than males.

The reported confidence intervals and p-values are based on conventional
linear regression assumptions. Because the dataset contains repeated
participant IDs from resampling, these inference results should be
interpreted cautiously.

## 9 Model Diagnostics

Diagnostic plots are used to evaluate the assumptions of the multiple
linear regression model, including linearity, residual normality,
constant variance, and influential observations.

Code

``` r

par(mfrow = c(2, 2))
plot(model2)
```

![](nhanes_analysis_files/figure-html/unnamed-chunk-15-1.png)

Diagnostic plots for the multiple linear regression model.

Code

``` r

par(mfrow = c(1, 1))
```

### 9.1 Interpretation of Model Diagnostics

The residuals versus fitted values plot shows no strong systematic
curvature, suggesting that the linearity assumption is reasonably
satisfied.

The Q-Q plot shows a noticeable deviation from normality in the upper
tail, indicating the presence of large positive residuals.

The increasing trend in the scale-location plot suggests
heteroscedasticity, with greater residual variability at higher fitted
values.

The residuals versus leverage plot identifies several observations with
large residuals or relatively high leverage. These observations are
retained because there is no evidence at this stage that they represent
data errors.

Overall, the linear regression model provides a useful description of
the association, but the conventional standard errors and confidence
intervals should be interpreted cautiously.

## 10 Sensitivity Analysis

### 10.1 Analysis Using Unique Participant IDs

The primary analysis retains repeated participant IDs because they are
part of the resampling procedure used in the NHANES dataset. As a
sensitivity analysis, the regression models are fitted again using one
record per participant.

Code

``` r

nhanes_unique <- nhanes_clean |>
  distinct(ID, .keep_all = TRUE)

nrow(nhanes_unique)
```

    [1] 2742

Code

``` r

model_unique <- lm(BPSysAve ~ BMI + Age + Sex + Race1,
                   data = nhanes_unique)

summary(model_unique)
```


    Call:
    lm(formula = BPSysAve ~ BMI + Age + Sex + Race1, data = nhanes_unique)

    Residuals:
        Min      1Q  Median      3Q     Max
    -55.870 -11.047  -1.144   9.092 101.459

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   92.37442    2.48941  37.107  < 2e-16 ***
    BMI            0.13178    0.05172   2.548 0.010893 *
    Age            0.55682    0.02757  20.197  < 2e-16 ***
    Sexmale        2.31075    0.66513   3.474 0.000520 ***
    Race1Hispanic -2.67351    1.61984  -1.650 0.098960 .
    Race1Mexican  -2.93684    1.45637  -2.017 0.043840 *
    Race1White    -5.37086    0.97913  -5.485  4.5e-08 ***
    Race1Other    -5.29509    1.51741  -3.490 0.000491 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 17.34 on 2734 degrees of freedom
    Multiple R-squared:  0.1389,    Adjusted R-squared:  0.1367
    F-statistic: 62.98 on 7 and 2734 DF,  p-value: < 2.2e-16

Code

``` r

confint(model_unique)["BMI", ]
```

         2.5 %     97.5 %
    0.03036176 0.23319197 

The interaction model is also fitted using unique participant records to
examine whether the observed sex difference remains consistent.

Code

``` r

model_unique_interaction <- lm(
  BPSysAve ~ BMI * Sex + Age + Race1,
  data = nhanes_unique
)

summary(model_unique_interaction)
```


    Call:
    lm(formula = BPSysAve ~ BMI * Sex + Age + Race1, data = nhanes_unique)

    Residuals:
        Min      1Q  Median      3Q     Max
    -55.408 -11.009  -1.233   9.190 101.212

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   90.14904    2.72151  33.125  < 2e-16 ***
    BMI            0.20773    0.06395   3.249 0.001174 **
    Sexmale        8.64727    3.21001   2.694 0.007107 **
    Age            0.55407    0.02759  20.084  < 2e-16 ***
    Race1Hispanic -2.47769    1.62184  -1.528 0.126702
    Race1Mexican  -2.80898    1.45693  -1.928 0.053956 .
    Race1White    -5.17632    0.98332  -5.264 1.52e-07 ***
    Race1Other    -5.17644    1.51770  -3.411 0.000657 ***
    BMI:Sexmale   -0.21772    0.10790  -2.018 0.043717 *
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 17.33 on 2733 degrees of freedom
    Multiple R-squared:  0.1401,    Adjusted R-squared:  0.1376
    F-statistic: 55.68 on 8 and 2733 DF,  p-value: < 2.2e-16

Code

``` r

anova(model_unique, model_unique_interaction)
```

    Analysis of Variance Table

    Model 1: BPSysAve ~ BMI + Age + Sex + Race1
    Model 2: BPSysAve ~ BMI * Sex + Age + Race1
      Res.Df    RSS Df Sum of Sq      F  Pr(>F)
    1   2734 822017
    2   2733 820794  1    1222.7 4.0712 0.04372 *
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

### 10.2 Cluster-Robust Standard Errors

Cluster-robust standard errors are used to account for
heteroscedasticity and potential dependence among records with the same
participant ID.

Code

``` r

library(sandwich)
library(lmtest)
```

    Loading required package: zoo


    Attaching package: 'zoo'

    The following objects are masked from 'package:base':

        as.Date, as.Date.numeric

Code

``` r

robust_vcov <- vcovCL(model2, cluster = nhanes_clean$ID)

coeftest(model2, vcov. = robust_vcov)
```


    t test of coefficients:

                   Estimate Std. Error t value  Pr(>|t|)
    (Intercept)   92.258498   2.888857 31.9360 < 2.2e-16 ***
    BMI            0.177775   0.065135  2.7294  0.006371 **
    Age            0.534857   0.032697 16.3580 < 2.2e-16 ***
    Sexmale        2.100165   0.744101  2.8224  0.004788 **
    Race1Hispanic -2.771454   1.787919 -1.5501  0.121190
    Race1Mexican  -3.202904   1.491251 -2.1478  0.031785 *
    Race1White    -5.024536   1.123160 -4.4736 7.889e-06 ***
    Race1Other    -4.860213   1.704151 -2.8520  0.004365 **
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Code

``` r

coefci(model2, vcov. = robust_vcov)["BMI", ]
```

         2.5 %     97.5 %
    0.05007831 0.30547259 

Code

``` r

coeftest(
  model3,
  vcov. = vcovCL(model3, cluster = nhanes_clean$ID)
)
```


    t test of coefficients:

                   Estimate Std. Error t value  Pr(>|t|)
    (Intercept)   90.204374   3.120165 28.9101 < 2.2e-16 ***
    BMI            0.247622   0.080233  3.0863  0.002040 **
    Sexmale        7.673003   4.002368  1.9171  0.055289 .
    Age            0.532510   0.032769 16.2506 < 2.2e-16 ***
    Race1Hispanic -2.578538   1.782078 -1.4469  0.147989
    Race1Mexican  -3.080895   1.486093 -2.0732  0.038217 *
    Race1White    -4.821649   1.107721 -4.3528 1.375e-05 ***
    Race1Other    -4.737448   1.703708 -2.7807  0.005448 **
    BMI:Sexmale   -0.191726   0.135520 -1.4147  0.157215
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

### 10.3 Influential Observations

Cook’s distance is used to identify potentially influential
observations. A threshold of 4/n is used as a screening criterion.

Code

``` r

cook <- cooks.distance(model2)

sum(cook > 4 / nrow(nhanes_clean))
```

    [1] 259

Code

``` r

max(cook)
```

    [1] 0.02323536

The adjusted regression model is fitted again after excluding
observations above this threshold to evaluate the sensitivity of the
estimated BMI association.

Code

``` r

model_influence <- lm(
  BPSysAve ~ BMI + Age + Sex + Race1,
  data = nhanes_clean[cook <= 4 / nrow(nhanes_clean), ]
)

summary(model_influence)
```


    Call:
    lm(formula = BPSysAve ~ BMI + Age + Sex + Race1, data = nhanes_clean[cook <=
        4/nrow(nhanes_clean), ])

    Residuals:
        Min      1Q  Median      3Q     Max
    -47.471  -9.235  -0.261   8.700  52.676

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   90.33339    1.72789  52.280  < 2e-16 ***
    BMI            0.21272    0.03611   5.891 4.14e-09 ***
    Age            0.51770    0.01894  27.329  < 2e-16 ***
    Sexmale        1.92615    0.44096   4.368 1.28e-05 ***
    Race1Hispanic -1.61150    1.34246  -1.200 0.230051
    Race1Mexican  -3.55636    1.17041  -3.039 0.002392 **
    Race1White    -3.79291    0.76518  -4.957 7.45e-07 ***
    Race1Other    -4.66996    1.20828  -3.865 0.000113 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 14.03 on 4086 degrees of freedom
    Multiple R-squared:  0.1666,    Adjusted R-squared:  0.1652
    F-statistic: 116.7 on 7 and 4086 DF,  p-value: < 2.2e-16

Code

``` r

confint(model_influence)["BMI", ]
```

        2.5 %    97.5 %
    0.1419261 0.2835079 

### 10.4 Interpretation of Sensitivity Analyses

After removing repeated participant IDs, 2,742 unique participants
remained. The adjusted BMI coefficient decreased from 0.178 to 0.132
mmHg per unit of BMI (95% CI: 0.030 to 0.233, p = 0.0109). The
association remained positive.

Using cluster-robust standard errors increased the standard error of the
BMI coefficient from 0.041 to 0.065. The adjusted association remained
statistically significant (95% CI: 0.050 to 0.305, p = 0.0064).

The interaction between BMI and sex remained statistically significant
in the unique participant analysis under conventional regression
assumptions. However, it was no longer statistically significant when
cluster-robust standard errors were used (p = 0.1572). Therefore, the
evidence for effect modification by sex was not robust across the
different analytical approaches.

Using Cook’s distance, 259 records were identified as potentially
influential. After excluding these records, the adjusted BMI coefficient
increased to 0.213 (95% CI: 0.142 to 0.284). This suggests that the
positive association was not solely driven by influential observations.

Overall, the sensitivity analyses support a positive association between
BMI and systolic blood pressure, although the estimated magnitude varies
across analytical approaches.

### 10.5 Comparison of Regression Results

Code

``` r

results <- data.frame(
  Model = c(
    "Unadjusted",
    "Adjusted",
    "Unique participant IDs",
    "Cluster-robust",
    "Excluding influential records"
  ),
  Estimate = c(
    coef(model1)["BMI"],
    coef(model2)["BMI"],
    coef(model_unique)["BMI"],
    coef(model2)["BMI"],
    coef(model_influence)["BMI"]
  ),
  Lower = c(
    confint(model1)["BMI", 1],
    confint(model2)["BMI", 1],
    confint(model_unique)["BMI", 1],
    coefci(model2, vcov. = robust_vcov)["BMI", 1],
    confint(model_influence)["BMI", 1]
  ),
  Upper = c(
    confint(model1)["BMI", 2],
    confint(model2)["BMI", 2],
    confint(model_unique)["BMI", 2],
    coefci(model2, vcov. = robust_vcov)["BMI", 2],
    confint(model_influence)["BMI", 2]
  )
)

knitr::kable(results, digits = 3,
             caption = "BMI coefficients and 95% confidence intervals.")
```

| Model                         | Estimate | Lower | Upper |
|:------------------------------|---------:|------:|------:|
| Unadjusted                    |    0.175 | 0.091 | 0.259 |
| Adjusted                      |    0.178 | 0.098 | 0.257 |
| Unique participant IDs        |    0.132 | 0.030 | 0.233 |
| Cluster-robust                |    0.178 | 0.050 | 0.305 |
| Excluding influential records |    0.213 | 0.142 | 0.284 |

BMI coefficients and 95% confidence intervals. {.table .caption-top}

Code

``` r

ggplot(results, aes(x = Estimate, y = reorder(Model, Estimate))) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  geom_errorbar(aes(xmin = Lower, xmax = Upper),
                orientation = "y", width = 0.15) +
  geom_point(size = 3, color = "steelblue") +
  labs(
    x = "BMI coefficient (mmHg per kg/m²)",
    y = NULL
  ) +
  theme_minimal()
```

![](nhanes_analysis_files/figure-html/unnamed-chunk-23-1.png)

Comparison of BMI coefficients across analytical approaches.

## 11 Discussion

### 11.1 Main Findings

This study examined the association between BMI and systolic blood
pressure among adults aged 40 years and older using NHANES data.

After adjusting for age, sex, and race, higher BMI was associated with
higher systolic blood pressure. The estimated difference was
approximately 0.178 mmHg per one-unit increase in BMI, with a
cluster-robust 95% confidence interval of 0.050 to 0.305 mmHg.

Although the association was statistically significant, its magnitude
was relatively small. BMI alone explained less than 1% of the variation
in systolic blood pressure, suggesting that other factors also play
important roles.

The exploratory interaction analysis suggested a stronger association
among females than males. However, this interaction was no longer
statistically significant after accounting for heteroscedasticity and
repeated participant IDs. Further investigation would be needed to
determine whether this difference is consistent.

### 11.2 Limitations

First, NHANES is a cross-sectional observational survey. The observed
association does not establish a causal relationship between BMI and
systolic blood pressure.

Second, the NHANES dataset used in this analysis contains repeated
participant IDs due to resampling. Although sensitivity analyses and
cluster-robust standard errors were used, these methods do not fully
account for the original complex survey design.

Third, the regression model adjusted for age, sex, and race, but other
potentially important confounders, such as physical activity, smoking,
medication use, and dietary habits, were not included.

Fourth, complete-case analysis may introduce selection bias if missing
values are related to BMI, blood pressure, or other participant
characteristics.

Finally, model diagnostics indicated heteroscedasticity and departures
from residual normality. These findings limit the reliability of
conventional regression-based inference.

### 11.3 Future Research

Future studies could incorporate the original NHANES survey weights,
additional health-related covariates, and nonlinear models to better
characterize the relationship between BMI and blood pressure.

## 12 Conclusion

Among the NHANES sample records of adults aged 40 years and older,
higher BMI was associated with slightly higher systolic blood pressure
after adjusting for age, sex, and race.

The positive association remained consistent across sensitivity
analyses. However, its magnitude was small, and the evidence for effect
modification by sex was inconclusive.

These findings suggest that BMI is associated with systolic blood
pressure but explains only a limited proportion of its variability.

## 13 AI Use Disclosure

AI Model: OpenAI ChatGPT (GPT-6.2)

Representative Prompts:

1.  Please help me improve and polish the language of this explanation.
2.  This command returned an error. Could you explain the reason and
    suggest how to fix it?
3.  Please provide some ideas and guidance on how to structure a
    scientific data analysis report.

Role of AI:

With the assistance of AI, I improved my English expression and gained a
better understanding of how to organize a scientific data analysis
report. Since this was my first time developing a report of this kind,
AI provided helpful guidance throughout the process.
