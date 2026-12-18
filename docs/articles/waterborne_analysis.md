# Seasonal Differences in Waterborne Disease Outbreak Size

## 1 Abstract

Waterborne disease outbreaks remain an important public health concern,
and understanding their seasonal patterns may help guide prevention
efforts. This study examined seasonal differences in reported outbreak
size using 3,106 waterborne outbreak records from the CDC National
Outbreak Reporting System, covering 1971–2023. Descriptive statistics,
nonparametric tests, and regression models were used to compare outbreak
sizes across seasons. Summer had the highest median outbreak size (12
illnesses), compared with 6 in winter. After adjusting for calendar year
and water exposure type, summer outbreaks had an estimated geometric
mean size 50.8% higher than winter outbreaks (ratio = 1.508; robust 95%
CI: 1.301–1.747). This finding remained consistent across sensitivity
analyses. However, reporting limitations and the observational study
design prevent causal conclusions.

## 2 Introduction

Waterborne disease outbreaks are an important public health concern.
Exposure to contaminated drinking water, recreational water, and other
water sources can lead to illness.

Seasonal changes in human activities and environmental conditions may
influence the occurrence and size of waterborne disease outbreaks.

This study examines seasonal differences in the size of reported
waterborne disease outbreaks in the United States.

## 3 Research Question

How does the size of reported waterborne disease outbreaks vary across
seasons in the United States?

Outbreak size is measured by the number of reported illnesses per
outbreak. The analysis will adjust for calendar year and water exposure
type.

## 4 Data Source

The data are obtained from the National Outbreak Reporting System (NORS)
maintained by the Centers for Disease Control and Prevention (CDC).

NORS collects outbreak reports from public health agencies across the
United States. The dataset includes information on outbreak timing,
location, transmission mode, etiology, and health outcomes.

This analysis uses the waterborne dataset provided in the BST260 project
template and distributed through the finalproject R package. The
original CDC API endpoint was introduced in the September 23, 2026
BST260 lecture.

The analysis uses the packaged dataset rather than downloading a new
version from the CDC API, ensuring that the same data can be used to
reproduce the results.

Data sources and documentation:

- [CDC National Outbreak Reporting System](https://www.cdc.gov/nors/)
- [CDC NORS
  Dataset](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data)
- [Original CDC API
  Endpoint](https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json)
- [BST260 Lecture: Exploring the US CDC
  API](https://vjcitn.github.io/2026vjc/slides/prob/20-sep23-cards-cdc.html)

Code

``` r

library(finalproject)
library(dplyr)
library(ggplot2)

data("waterborne", package = "finalproject")

length(waterborne)
```

    [1] 66713

## 5 Data Preparation

### 5.1 Converting the Nested List

The original dataset is stored as a nested list, with each element
representing an outbreak record. Different records may contain different
sets of variables.

The bind_rows() function combines these records into a tidy data frame,
filling unavailable fields with missing values. This structure makes
filtering, summarization, visualization, and statistical modeling
easier.

Code

``` r

water_df <- bind_rows(waterborne)

dim(water_df)
```

    [1] 66713    23

### 5.2 Selecting Waterborne Outbreaks

Although the dataset is named waterborne, it includes outbreaks
associated with several modes of transmission.

Code

``` r

table(water_df$primary_mode)
```


                                       Animal contact
                                                  655
    Environmental contamination other than food/water
                                                  132
                                                 Food
                                                24729
                                Indeterminate/unknown
                                                 5677
                                     Person-to-person
                                                32414
                                                Water
                                                 3106 

Only outbreaks with water as the primary mode of transmission are
included in this study.

Code

``` r

water_sub <- water_df |>
  filter(primary_mode == "Water") |>
  select(
    outbreak_id = `:id`,
    year,
    month,
    state,
    illnesses,
    water_exposure,
    etiology
  ) |>
  mutate(
    year = as.integer(year),
    month = as.integer(month),
    illnesses = as.numeric(illnesses)
  )

dim(water_sub)
```

    [1] 3106    7

### 5.3 Variables of Interest

| Variable       | Description                        | Type           |
|----------------|------------------------------------|----------------|
| outbreak_id    | Unique outbreak record identifier  | Identifier     |
| year           | Reported outbreak year             | Numerical      |
| month          | Reported outbreak month            | Numerical      |
| state          | Reported outbreak location         | Categorical    |
| illnesses      | Number of reported illnesses       | Discrete count |
| water_exposure | Type of water exposure             | Categorical    |
| etiology       | Reported cause of the outbreak     | Categorical    |
| season         | Season derived from outbreak month | Categorical    |
| date           | Approximate outbreak date          | Date           |

The unit of analysis is an individual reported waterborne disease
outbreak.

### 5.4 Date and Season Conversion

A reusable function is defined to convert month numbers into four
seasonal categories.

The get_season() function developed in the finalproject package is used
to convert month numbers into four seasonal categories. This reusable
function ensures consistent season definitions throughout the analysis.

Because the dataset provides only the year and month, the first day of
each month is used to construct an approximate date. This date
represents the reported month rather than the exact outbreak date.

Code

``` r

water_sub <- water_sub |>
  mutate(
    season = get_season(month),
    date = as.Date(sprintf("%04d-%02d-01", year, month))
  )

head(water_sub)
```

    # A tibble: 6 × 9
      outbreak_id         year month state  illnesses water_exposure etiology season
      <chr>              <int> <int> <chr>      <dbl> <chr>          <chr>    <fct>
    1 row-hyg9-jcdi~yik4  1971     2 Calif…         2 Drinking water Copper   Winter
    2 row-fpay-ixyk~rxc9  1971     6 Alaba…         3 Drinking water Selenium Summer
    3 row-nujn.f7jr~xx8b  1971     6 Arkan…        98 Drinking water Hepatit… Summer
    4 row-vd6g_xag7-e4sg  1971     6 Misso…         2 Drinking water Unknown  Summer
    5 row-g66x~6mng.bsbt  1971     6 Oregon       200 Drinking water Unknown  Summer
    6 row-6gad~jc69_q24a  1971     6 Vermo…         3 Drinking water Unknown  Summer
    # ℹ 1 more variable: date <date>

Code

``` r

table(water_sub$season)
```


    Winter Spring Summer   Fall
       431    663   1487    525 

### 5.5 Missing Data and Duplicate Records

Missing values and duplicate outbreak identifiers are examined before
statistical analysis.

Code

``` r

colSums(is.na(water_sub))
```

       outbreak_id           year          month          state      illnesses
                 0              0              0              0              0
    water_exposure       etiology         season           date
                 0             76              0              0 

Code

``` r

sum(duplicated(water_sub$outbreak_id))
```

    [1] 0

Records with invalid months or missing illness counts are excluded.
Positive illness counts are required because outbreak size will be
log-transformed in the regression analysis.

Code

``` r

water_clean <- water_sub |>
  filter(!is.na(season),
         !is.na(illnesses),
         illnesses > 0)

dim(water_clean)
```

    [1] 3106    9

A separate complete-case dataset is created for regression analysis to
ensure that calendar year and water exposure type are available.

Code

``` r

water_model <- water_clean |>
  filter(!is.na(year),
         !is.na(water_exposure),
         water_exposure != "")

dim(water_model)
```

    [1] 3106    9

### 5.6 Extreme Observations

Code

``` r

water_clean |>
  arrange(desc(illnesses)) |>
  select(year, month, state, etiology, illnesses, water_exposure) |>
  head(5)
```

    # A tibble: 5 × 6
       year month state        etiology               illnesses water_exposure
      <int> <int> <chr>        <chr>                      <dbl> <chr>
    1  1993     3 Wisconsin    Cryptosporidium parvum    403000 Drinking water
    2  1987     1 Georgia      Cryptosporidium parvum     13000 Drinking water
    3  1983     6 Pennsylvania Unknown                    11400 Drinking water
    4  1991     8 Puerto Rico  Unknown                     9847 Drinking water
    5  1980     6 Texas        Unknown                     8000 Drinking water

Large outbreak records will be examined rather than automatically
removed. Their potential influence on the statistical analysis will be
evaluated through sensitivity analysis.

### 5.7 Summary of Data Preparation

Among the 66,713 original outbreak records, 3,106 were identified as
waterborne outbreaks.

No missing values were found in the exposure, outcome, or adjustment
variables. Although 76 records had missing etiology information, these
records were retained because etiology was not included in the
regression model.

No duplicate outbreak identifiers were detected. Therefore, all 3,106
waterborne outbreak records were retained for statistical analysis.

The dataset includes outbreaks reported in U.S. states and territories,
including Puerto Rico.

The largest recorded outbreak occurred in Wisconsin in March 1993, with
403,000 reported illnesses. This observation was retained in the primary
analysis, and its influence will be examined through sensitivity
analysis.

## 6 Descriptive Statistics

### 6.1 Overall Outbreak Characteristics

The distribution of outbreak size is summarized using the mean, standard
deviation, median, quartiles, minimum, and maximum.

Code

``` r

water_clean |>
  summarise(
    n = n(),
    mean = mean(illnesses),
    sd = sd(illnesses),
    median = median(illnesses),
    Q1 = quantile(illnesses, 0.25),
    Q3 = quantile(illnesses, 0.75),
    IQR = IQR(illnesses),
    min = min(illnesses),
    max = max(illnesses)
  ) |>
  t() |>
  round(2)
```

                [,1]
    n        3106.00
    mean      210.75
    sd       7246.62
    median      9.00
    Q1          3.00
    Q3         31.00
    IQR        28.00
    min         2.00
    max    403000.00

### 6.2 Seasonal Differences in Outbreak Size

Outbreak frequency and size are summarized separately for each season.
The median and interquartile range are particularly useful because the
distribution of outbreak size is highly skewed.

Code

``` r

season_summary <- water_clean |>
  group_by(season) |>
  summarise(
    Outbreaks = n(),
    Mean = mean(illnesses),
    SD = sd(illnesses),
    Median = median(illnesses),
    Q1 = quantile(illnesses, 0.25),
    Q3 = quantile(illnesses, 0.75),
    IQR = IQR(illnesses),
    Max = max(illnesses)
  )

knitr::kable(
  season_summary,
  digits = 2,
  caption = "Descriptive statistics of outbreak size by season."
)
```

| season | Outbreaks |   Mean |       SD | Median |  Q1 |  Q3 | IQR |    Max |
|:-------|----------:|-------:|---------:|-------:|----:|----:|----:|-------:|
| Winter |       431 |  79.50 |   658.21 |      6 |   3 |  20 |  17 |  13000 |
| Spring |       663 | 677.04 | 15652.38 |      7 |   3 |  30 |  27 | 403000 |
| Summer |      1487 |  92.92 |   535.82 |     12 |   4 |  39 |  35 |  11400 |
| Fall   |       525 |  63.38 |   365.20 |      6 |   3 |  22 |  19 |   5000 |

Descriptive statistics of outbreak size by season. {.table .caption-top}

### 6.3 Water Exposure Type

The frequency and size of outbreaks are summarized by water exposure
type.

Code

``` r

water_clean |>
  group_by(water_exposure) |>
  summarise(
    Outbreaks = n(),
    Mean = mean(illnesses),
    Median = median(illnesses),
    IQR = IQR(illnesses)
  ) |>
  mutate(
    Percentage = 100 * Outbreaks / sum(Outbreaks)
  ) |>
  arrange(desc(Outbreaks)) |>
  knitr::kable(
    digits = 2,
    caption = "Outbreak characteristics by water exposure type."
  )
```

| water_exposure | Outbreaks | Mean | Median | IQR | Percentage |
|:---|---:|---:|---:|---:|---:|
| Drinking water | 1256 | 467.21 | 14 | 57.00 | 40.44 |
| Recreational water – treated | 1085 | 44.50 | 8 | 19.00 | 34.93 |
| Recreational water – untreated | 361 | 40.91 | 10 | 29.00 | 11.62 |
| Undetermined water | 192 | 7.97 | 3 | 5.00 | 6.18 |
| Other/Environmental water | 180 | 17.02 | 7 | 15.25 | 5.80 |
| Drinking water;Recreational water – treated | 14 | 2.36 | 2 | 0.75 | 0.45 |
| Drinking water;Other/Environmental water | 11 | 2.45 | 2 | 1.00 | 0.35 |
| Drinking water;Undetermined water | 5 | 6.00 | 4 | 5.00 | 0.16 |
| Other/Environmental water;Recreational water – treated | 1 | 15.00 | 15 | 0.00 | 0.03 |
| Recreational water – treated;Recreational water – untreated | 1 | 19.00 | 19 | 0.00 | 0.03 |

Outbreak characteristics by water exposure type. {.table .caption-top
style="width:100%;"}

### 6.4 Calendar Year

The distribution of outbreak years is summarized to describe the
temporal coverage of the dataset.

Code

``` r

summary(water_clean$year)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
       1971    1990    2007    2003    2016    2023 

### 6.5 Summary of Descriptive Statistics

The analytical dataset contains 3,106 waterborne outbreak records from
1971 to 2023. The mean outbreak size is 210.75 illnesses, while the
median is only 9, with an interquartile range of 3 to 31 illnesses.

The large difference between the mean and median indicates a highly
right-skewed distribution. Therefore, the median and interquartile range
are more informative measures of typical outbreak size.

Summer has the highest number of reported outbreaks (1,487) and the
largest median outbreak size (12 illnesses). Winter and fall both have a
median outbreak size of 6 illnesses.

Spring has the highest mean outbreak size, largely influenced by the
extremely large Wisconsin outbreak in 1993.

Drinking water is the most common water exposure category, accounting
for 40.44% of the records, followed by treated recreational water at
34.93%.

Differences in outbreak size across water exposure categories suggest
that water exposure type should be considered in the adjusted analysis.

## 7 Data Visualization

### 7.1 Distribution of Outbreak Size

Code

``` r

ggplot(water_clean, aes(x = illnesses)) +
  geom_histogram(bins = 50, fill = "steelblue", color = "white") +
  labs(
    x = "Number of Illnesses",
    y = "Number of Outbreaks"
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-14-1.png)

Distribution of reported illnesses per outbreak.

### 7.2 Distribution of Log-Transformed Outbreak Size

A log transformation is applied to reduce the influence of extremely
large outbreak sizes and improve the visualization of the distribution.

Code

``` r

ggplot(water_clean, aes(x = log(illnesses))) +
  geom_histogram(bins = 30, fill = "steelblue", color = "white") +
  labs(
    x = "Log Number of Illnesses",
    y = "Number of Outbreaks"
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-15-1.png)

Distribution of log-transformed outbreak size.

### 7.3 Outbreak Size by Season

Code

``` r

ggplot(water_clean, aes(x = season, y = illnesses, fill = season)) +
  geom_boxplot(alpha = 0.7) +
  scale_y_log10() +
  scale_fill_manual(values = c(
    "Winter" = "steelblue",
    "Spring" = "seagreen3",
    "Summer" = "orange",
    "Fall" = "sienna3"
  )) +
  labs(
    x = "Season",
    y = "Number of Illnesses (log scale)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-16-1.png)

Distribution of outbreak size across seasons on a logarithmic scale.

### 7.4 Monthly Outbreak Frequency

Code

``` r

water_clean |>
  count(month) |>
  ggplot(aes(x = month, y = n)) +
  geom_col(fill = "steelblue") +
  scale_x_continuous(
    breaks = 1:12,
    labels = month.abb
  ) +
  labs(
    x = "Month",
    y = "Number of Outbreaks"
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-17-1.png)

Number of reported waterborne outbreaks by month.

### 7.5 Annual Outbreak Frequency

Code

``` r

water_clean |>
  count(year) |>
  ggplot(aes(x = year, y = n)) +
  geom_line(color = "steelblue") +
  geom_point(color = "steelblue", size = 1.5) +
  labs(
    x = "Year",
    y = "Number of Outbreaks"
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-18-1.png)

Annual number of reported waterborne outbreaks from 1971 to 2023.

### 7.6 Water Exposure Type by Season

Records containing multiple water exposure types are combined into a
separate category because the individual combinations have very small
sample sizes.

Code

``` r

water_model <- water_model |>
  mutate(
    exposure_group = if_else(
      grepl(";", water_exposure),
      "Multiple exposure types",
      water_exposure
    ),
    exposure_group = factor(exposure_group)
  )

table(water_model$exposure_group)
```


                     Drinking water         Multiple exposure types
                               1256                              32
          Other/Environmental water   Recreational water -- treated
                                180                            1085
    Recreational water -- untreated              Undetermined water
                                361                             192 

Code

``` r

ggplot(water_model, aes(x = season, fill = exposure_group)) +
  geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::label_percent()) +
  labs(
    x = "Season",
    y = "Percentage of Outbreaks",
    fill = "Water Exposure Type"
  ) +
  theme_minimal() +
theme(legend.position = "bottom") +
guides(fill = guide_legend(ncol = 2, title.position = "top"))
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-20-1.png)

Distribution of water exposure types across seasons.

### 7.7 Interpretation of Visualizations

The original distribution of outbreak size is extremely right-skewed.
Most outbreaks involve relatively few illnesses, while a small number of
outbreaks involve thousands of illnesses.

The log transformation reduces the skewness and makes the distribution
easier to examine, although some right-skewness remains.

The seasonal boxplot shows that summer has the highest median outbreak
size. However, the distributions overlap considerably across seasons,
and large outbreaks are observed in all four seasons.

The monthly distribution shows a clear seasonal pattern in reported
outbreak frequency, with the highest number of outbreaks occurring in
July.

The annual number of reported outbreaks generally increases over the
study period, although substantial year-to-year variation is observed. A
noticeable decline occurs in 2020.

The distribution of water exposure types also varies across seasons.
Untreated recreational water accounts for a larger proportion of
reported outbreaks during summer than during other seasons.

These patterns support further investigation of seasonal differences in
outbreak size while accounting for calendar year and water exposure
type.

## 8 Statistical Inference

### 8.1 Kruskal-Wallis Test

Because outbreak size is highly right-skewed, a Kruskal-Wallis test is
used to compare its distribution across the four seasons.

The null hypothesis is that the distribution of outbreak size is the
same across seasons.

Code

``` r

kruskal.test(illnesses ~ season, data = water_clean)
```


        Kruskal-Wallis rank sum test

    data:  illnesses by season
    Kruskal-Wallis chi-squared = 75.145, df = 3, p-value = 3.373e-16

### 8.2 Pairwise Comparisons

Pairwise Wilcoxon rank-sum tests are used to examine differences in
outbreak size between individual seasons.

The Holm method is applied to adjust for multiple comparisons.

Code

``` r

pairwise.wilcox.test(
  water_clean$illnesses,
  water_clean$season,
  p.adjust.method = "holm",
  exact = FALSE
)
```


        Pairwise comparisons using Wilcoxon rank sum test with continuity correction

    data:  water_clean$illnesses and water_clean$season

           Winter  Spring  Summer
    Spring 0.23    -       -
    Summer 4.1e-09 3.4e-06 -
    Fall   0.79    0.14    8.3e-12

    P value adjustment method: holm 

### 8.3 Seasonal Distribution of Outbreak Frequency

A chi-square goodness-of-fit test is used as a secondary analysis to
examine whether reported outbreak counts are proportional to the
duration of each season.

Under the null hypothesis, reported outbreaks are assumed to occur at a
constant average rate per calendar day.

Code

``` r

calendar <- seq.Date(
  as.Date("1971-01-01"),
  as.Date("2023-12-31"),
  by = "day"
)

calendar_season <- get_season(
  as.integer(format(calendar, "%m"))
)

expected_prob <- prop.table(table(calendar_season))

observed <- table(water_clean$season)

frequency_test <- chisq.test(
  observed,
  p = as.numeric(expected_prob)
)

frequency_test
```


        Chi-squared test for given probabilities

    data:  observed
    X-squared = 880.37, df = 3, p-value < 2.2e-16

Code

``` r

frequency_results <- data.frame(
  Season = names(observed),
  Observed = as.numeric(observed),
  Expected = as.numeric(frequency_test$expected)
)

knitr::kable(
  frequency_results,
  digits = 2,
  caption = "Observed and expected outbreak counts by season."
)
```

| Season | Observed | Expected |
|:-------|---------:|---------:|
| Winter |      431 |   767.43 |
| Spring |      663 |   782.36 |
| Summer |     1487 |   782.36 |
| Fall   |      525 |   773.85 |

Observed and expected outbreak counts by season. {.table .caption-top}

Code

``` r

ggplot(frequency_results, aes(x = Season)) +
  geom_col(aes(y = Observed, fill = "Observed"),
           position = "dodge", width = 0.6) +
  geom_point(aes(y = Expected, color = "Expected"),
             size = 3) +
  scale_x_discrete(limits = levels(water_clean$season)) +
  scale_fill_manual(
    name = NULL,
    values = c("Observed" = "steelblue")
  ) +
  scale_color_manual(
    name = NULL,
    values = c("Expected" = "darkred")
  ) +
  labs(
    x = "Season",
    y = "Number of Outbreaks"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-25-1.png)

Observed and expected outbreak counts by season.

### 8.4 Interpretation of Statistical Tests

The Kruskal-Wallis test indicated a statistically significant difference
in outbreak size distributions across seasons (H = 75.145, df = 3, p =
3.373e-16).

Pairwise Wilcoxon tests with Holm adjustment showed significant
differences between summer and each of the other three seasons. No
statistically significant differences were detected among winter,
spring, and fall.

Combined with the descriptive statistics, these results suggest that
summer outbreaks generally tend to be larger.

The chi-square goodness-of-fit test also indicated that reported
outbreak counts were not proportional to the duration of each season
(chi-square = 880.37, df = 3, p \< 2.2e-16).

Summer had 1,487 reported outbreaks, compared with approximately 782
expected under a constant daily reporting rate.

However, these analyses do not account for differences in water exposure
type or calendar year. Regression analysis is therefore needed to
examine the adjusted association between season and outbreak size.

The frequency analysis describes reported outbreaks rather than
population-level disease incidence or individual infection risk.

## 9 Regression Analysis

Because outbreak size is highly right-skewed, the natural logarithm of
the number of illnesses is used as the outcome in the regression models.

Winter is used as the reference season.

### 9.1 Unadjusted Model

The first model examines the association between season and
log-transformed outbreak size without adjusting for other variables.

Code

``` r

water_fit1 <- lm(
  log(illnesses) ~ season,
  data = water_model
)

summary(water_fit1)
```


    Call:
    lm(formula = log(illnesses) ~ season, data = water_model)

    Residuals:
        Min      1Q  Median      3Q     Max
    -1.9915 -1.2984 -0.2868  0.9529 10.5190

    Coefficients:
                 Estimate Std. Error t value Pr(>|t|)
    (Intercept)   2.21856    0.07571  29.302  < 2e-16 ***
    seasonSpring  0.16914    0.09726   1.739   0.0821 .
    seasonSummer  0.46610    0.08599   5.420  6.4e-08 ***
    seasonFall   -0.03982    0.10217  -0.390   0.6967
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 1.572 on 3102 degrees of freedom
    Multiple R-squared:  0.01854,   Adjusted R-squared:  0.01759
    F-statistic: 19.53 on 3 and 3102 DF,  p-value: 1.523e-12

Code

``` r

confint(water_fit1)
```

                       2.5 %    97.5 %
    (Intercept)   2.07010175 2.3670137
    seasonSpring -0.02155724 0.3598418
    seasonSummer  0.29749855 0.6347055
    seasonFall   -0.24015410 0.1605068

### 9.2 Model Adjusted for Calendar Year

Calendar year is included to account for potential changes in outbreak
characteristics and reporting practices over time.

Code

``` r

water_fit2 <- lm(
  log(illnesses) ~ season + year,
  data = water_model
)

summary(water_fit2)
```


    Call:
    lm(formula = log(illnesses) ~ season + year, data = water_model)

    Residuals:
        Min      1Q  Median      3Q     Max
    -3.6841 -0.8943 -0.2535  0.7457  9.9613

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)  107.71150    3.18662  33.801  < 2e-16 ***
    seasonSpring   0.15267    0.08361   1.826    0.068 .
    seasonSummer   0.42634    0.07393   5.767 8.88e-09 ***
    seasonFall    -0.10222    0.08785  -1.164    0.245
    year          -0.05264    0.00159 -33.112  < 2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 1.351 on 3101 degrees of freedom
    Multiple R-squared:  0.2749,    Adjusted R-squared:  0.274
    F-statistic: 293.9 on 4 and 3101 DF,  p-value: < 2.2e-16

Code

``` r

confint(water_fit2)
```

                        2.5 %       97.5 %
    (Intercept)  101.46340738 113.95958889
    seasonSpring  -0.01127238   0.31661000
    seasonSummer   0.28138294   0.57130723
    seasonFall    -0.27447883   0.07003584
    year          -0.05576093  -0.04952632

### 9.3 Fully Adjusted Model

The third model adjusts for both calendar year and water exposure type.

Code

``` r

water_fit3 <- lm(
  log(illnesses) ~ season + year + exposure_group,
  data = water_model
)

summary(water_fit3)
```


    Call:
    lm(formula = log(illnesses) ~ season + year + exposure_group,
        data = water_model)

    Residuals:
        Min      1Q  Median      3Q     Max
    -3.6941 -0.8970 -0.2337  0.7427  9.8799

    Coefficients:
                                                    Estimate Std. Error t value
    (Intercept)                                   102.420172   3.388738  30.224
    seasonSpring                                    0.148832   0.083172   1.789
    seasonSummer                                    0.410521   0.075321   5.450
    seasonFall                                     -0.097466   0.087879  -1.109
    year                                           -0.049946   0.001696 -29.446
    exposure_groupMultiple exposure types          -0.513943   0.243855  -2.108
    exposure_groupOther/Environmental water        -0.378709   0.107872  -3.511
    exposure_groupRecreational water -- treated    -0.097507   0.058620  -1.663
    exposure_groupRecreational water -- untreated  -0.023080   0.084807  -0.272
    exposure_groupUndetermined water               -0.668776   0.107163  -6.241
                                                  Pr(>|t|)
    (Intercept)                                    < 2e-16 ***
    seasonSpring                                  0.073639 .
    seasonSummer                                  5.42e-08 ***
    seasonFall                                    0.267474
    year                                           < 2e-16 ***
    exposure_groupMultiple exposure types         0.035148 *
    exposure_groupOther/Environmental water       0.000453 ***
    exposure_groupRecreational water -- treated   0.096339 .
    exposure_groupRecreational water -- untreated 0.785529
    exposure_groupUndetermined water              4.95e-10 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 1.342 on 3096 degrees of freedom
    Multiple R-squared:  0.2865,    Adjusted R-squared:  0.2844
    F-statistic: 138.1 on 9 and 3096 DF,  p-value: < 2.2e-16

Code

``` r

confint(water_fit3)
```

                                                        2.5 %       97.5 %
    (Intercept)                                   95.77576980 109.06457467
    seasonSpring                                  -0.01424525   0.31190942
    seasonSummer                                   0.26283695   0.55820437
    seasonFall                                    -0.26977331   0.07484059
    year                                          -0.05327169  -0.04662016
    exposure_groupMultiple exposure types         -0.99207784  -0.03580833
    exposure_groupOther/Environmental water       -0.59021568  -0.16720171
    exposure_groupRecreational water -- treated   -0.21244479   0.01743107
    exposure_groupRecreational water -- untreated -0.18936438   0.14320454
    exposure_groupUndetermined water              -0.87889495  -0.45865786

### 9.4 Model Comparison

The three nested regression models are compared to examine whether
adding calendar year and water exposure type improves model fit.

Code

``` r

anova(water_fit1, water_fit2, water_fit3)
```

    Analysis of Variance Table

    Model 1: log(illnesses) ~ season
    Model 2: log(illnesses) ~ season + year
    Model 3: log(illnesses) ~ season + year + exposure_group
      Res.Df    RSS Df Sum of Sq        F    Pr(>F)
    1   3102 7664.4
    2   3101 5662.4  1   2002.02 1112.453 < 2.2e-16 ***
    3   3096 5571.7  5     90.71   10.081  1.37e-09 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

The overall association between season and outbreak size after
adjustment is also examined by comparing models with and without the
season variable.

Code

``` r

water_reduced <- lm(
  log(illnesses) ~ year + exposure_group,
  data = water_model
)

anova(water_reduced, water_fit3)
```

    Analysis of Variance Table

    Model 1: log(illnesses) ~ year + exposure_group
    Model 2: log(illnesses) ~ season + year + exposure_group
      Res.Df    RSS Df Sum of Sq      F   Pr(>F)
    1   3099 5693.1
    2   3096 5571.7  3    121.42 22.491 2.11e-14 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

### 9.5 Interpretation on the Original Scale

The regression coefficients and confidence intervals for season are
exponentiated to obtain geometric mean ratios.

Code

``` r

season_terms <- c("seasonSpring", "seasonSummer", "seasonFall")

season_effects <- data.frame(
  Season = c("Spring", "Summer", "Fall"),
  Ratio = exp(coef(water_fit3)[season_terms]),
  Lower = exp(confint(water_fit3)[season_terms, 1]),
  Upper = exp(confint(water_fit3)[season_terms, 2])
)

season_effects <- season_effects |>
  mutate(Percentage = 100 * (Ratio - 1))

knitr::kable(
  season_effects,
  digits = 3,
  row.names = FALSE,
  caption = "Adjusted geometric mean ratios of outbreak size relative to winter."
)
```

| Season | Ratio | Lower | Upper | Percentage |
|:-------|------:|------:|------:|-----------:|
| Spring | 1.160 | 0.986 | 1.366 |     16.048 |
| Summer | 1.508 | 1.301 | 1.748 |     50.760 |
| Fall   | 0.907 | 0.764 | 1.078 |     -9.287 |

Adjusted geometric mean ratios of outbreak size relative to winter.
{.table .caption-top}

### 9.6 Interpretation of Regression Results

In the unadjusted model, summer was positively associated with
log-transformed outbreak size compared with winter.

After adjusting for calendar year and water exposure type, the summer
coefficient decreased from 0.466 to 0.411, but the association remained
statistically significant under conventional regression assumptions.

The adjusted geometric mean ratio for summer was 1.508 (95% CI: 1.301 to
1.748, p = 5.42e-08). This indicates that the geometric mean outbreak
size was approximately 50.8% higher in summer than in winter, holding
calendar year and water exposure type constant.

Spring had an estimated geometric mean ratio of 1.160, while fall had a
ratio of 0.907. Neither difference was statistically significant
compared with winter at the 0.05 significance level.

The inclusion of calendar year increased R-squared from 0.0185 to
0.2749. Further adjustment for water exposure type increased R-squared
to 0.2865.

The nested model comparison indicated that season remained associated
with outbreak size after adjustment for both covariates (F = 22.491, p =
2.11e-14).

Overall, the results suggest that summer outbreaks tend to be larger
than winter outbreaks, even after accounting for differences in calendar
year and water exposure type. However, model assumptions and the
influence of extreme observations require further examination.

### 9.7 Visualization of Adjusted Seasonal Associations

Code

``` r

ggplot(season_effects, aes(x = Ratio, y = Season)) +
  geom_vline(xintercept = 1, linetype = "dashed") +
  geom_errorbar(
    aes(xmin = Lower, xmax = Upper),
    orientation = "y", width = 0.15
  ) +
  geom_point(size = 3, color = "steelblue") +
  scale_y_discrete(limits = c("Fall", "Summer", "Spring")) +
  labs(
    x = "Adjusted Geometric Mean Ratio",
    y = NULL
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-32-1.png)

Adjusted geometric mean ratios of outbreak size relative to winter.

## 10 Model Diagnostics

Diagnostic plots are used to evaluate the assumptions of the fully
adjusted regression model, including linearity, residual normality,
constant variance, and influential observations.

Code

``` r

par(mfrow = c(2, 2))
plot(water_fit3)
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-33-1.png)

Diagnostic plots for the fully adjusted outbreak size regression model.

Code

``` r

par(mfrow = c(1, 1))
```

### 10.1 Interpretation of Model Diagnostics

The residuals versus fitted values plot shows no strong systematic
curvature, although the spread of residuals increases with fitted
values.

The Q-Q plot shows a clear departure from normality in the upper tail.
This indicates that some outbreaks remain unusually large even after log
transformation.

The scale-location plot suggests heteroscedasticity. The residuals
versus leverage plot also identifies several observations with large
residuals or relatively high leverage.

Therefore, robust standard errors and sensitivity analyses are used to
evaluate the reliability of the regression results.

## 11 Sensitivity Analysis

### 11.1 Heteroscedasticity-Robust Standard Errors

Robust standard errors are used to reduce the effect of potential
heteroscedasticity on statistical inference.

Code

``` r

library(sandwich)
library(lmtest)

water_robust <- vcovHC(water_fit3, type = "HC3")

coeftest(water_fit3, vcov. = water_robust)
```


    t test of coefficients:

                                                     Estimate  Std. Error  t value
    (Intercept)                                   102.4201722   3.3929014  30.1866
    seasonSpring                                    0.1488321   0.0834270   1.7840
    seasonSummer                                    0.4105207   0.0751407   5.4634
    seasonFall                                     -0.0974664   0.0831533  -1.1721
    year                                           -0.0499459   0.0016917 -29.5249
    exposure_groupMultiple exposure types          -0.5139431   0.1355850  -3.7906
    exposure_groupOther/Environmental water        -0.3787087   0.0990207  -3.8245
    exposure_groupRecreational water -- treated    -0.0975069   0.0574544  -1.6971
    exposure_groupRecreational water -- untreated  -0.0230799   0.0839686  -0.2749
    exposure_groupUndetermined water               -0.6687764   0.0716436  -9.3348
                                                   Pr(>|t|)
    (Intercept)                                   < 2.2e-16 ***
    seasonSpring                                  0.0745248 .
    seasonSummer                                  5.042e-08 ***
    seasonFall                                    0.2412358
    year                                          < 2.2e-16 ***
    exposure_groupMultiple exposure types         0.0001532 ***
    exposure_groupOther/Environmental water       0.0001336 ***
    exposure_groupRecreational water -- treated   0.0897749 .
    exposure_groupRecreational water -- untreated 0.7834394
    exposure_groupUndetermined water              < 2.2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Code

``` r

exp(coefci(water_fit3, vcov. = water_robust)[season_terms, ])
```

                     2.5 %   97.5 %
    seasonSpring 0.9853624 1.366715
    seasonSummer 1.3010739 1.746915
    seasonFall   0.7706603 1.067773

### 11.2 Excluding the Largest Outbreak

The largest outbreak occurred in Wisconsin in 1993 and involved 403,000
reported illnesses.

To evaluate its influence, the fully adjusted regression model is fitted
again after excluding this observation.

Code

``` r

water_no_extreme <- water_model |>
  filter(illnesses < max(illnesses))

nrow(water_no_extreme)
```

    [1] 3105

Code

``` r

water_fit_no_extreme <- lm(
  log(illnesses) ~ season + year + exposure_group,
  data = water_no_extreme
)

summary(water_fit_no_extreme)
```


    Call:
    lm(formula = log(illnesses) ~ season + year + exposure_group,
        data = water_no_extreme)

    Residuals:
        Min      1Q  Median      3Q     Max
    -3.6875 -0.8976 -0.2299  0.7436  6.4290

    Coefficients:
                                                    Estimate Std. Error t value
    (Intercept)                                   102.274065   3.359463  30.444
    seasonSpring                                    0.134078   0.082476   1.626
    seasonSummer                                    0.410375   0.074669   5.496
    seasonFall                                     -0.096532   0.087118  -1.108
    year                                           -0.049875   0.001682 -29.660
    exposure_groupMultiple exposure types          -0.508471   0.241746  -2.103
    exposure_groupOther/Environmental water        -0.371987   0.106942  -3.478
    exposure_groupRecreational water -- treated    -0.090131   0.058121  -1.551
    exposure_groupRecreational water -- untreated  -0.017755   0.084076  -0.211
    exposure_groupUndetermined water               -0.661744   0.106240  -6.229
                                                  Pr(>|t|)
    (Intercept)                                    < 2e-16 ***
    seasonSpring                                  0.104122
    seasonSummer                                  4.20e-08 ***
    seasonFall                                    0.267922
    year                                           < 2e-16 ***
    exposure_groupMultiple exposure types         0.035518 *
    exposure_groupOther/Environmental water       0.000511 ***
    exposure_groupRecreational water -- treated   0.121066
    exposure_groupRecreational water -- untreated 0.832763
    exposure_groupUndetermined water              5.34e-10 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 1.33 on 3095 degrees of freedom
    Multiple R-squared:  0.2891,    Adjusted R-squared:  0.2871
    F-statistic: 139.9 on 9 and 3095 DF,  p-value: < 2.2e-16

Code

``` r

exp(coef(water_fit_no_extreme)[season_terms])
```

    seasonSpring seasonSummer   seasonFall
       1.1434823    1.5073822    0.9079804 

Code

``` r

exp(confint(water_fit_no_extreme)[season_terms, ])
```

                     2.5 %   97.5 %
    seasonSpring 0.9727440 1.344189
    seasonSummer 1.3020880 1.745044
    seasonFall   0.7654066 1.077112

### 11.3 Alternative Adjustment for Calendar Year

The primary model treats calendar year as a continuous variable,
assuming a linear association between year and log-transformed outbreak
size.

As a sensitivity analysis, calendar year is treated as a categorical
variable to allow more flexible adjustment for temporal changes.

Code

``` r

water_fit_year_factor <- lm(
  log(illnesses) ~ season + factor(year) + exposure_group,
  data = water_model
)

summary(water_fit_year_factor)$coefficients[season_terms, ]
```

                   Estimate Std. Error   t value     Pr(>|t|)
    seasonSpring  0.1477810 0.08330758  1.773921 7.617617e-02
    seasonSummer  0.3842998 0.07578147  5.071158 4.190714e-07
    seasonFall   -0.1145949 0.08820180 -1.299235 1.939616e-01

Code

``` r

exp(coef(water_fit_year_factor)[season_terms])
```

    seasonSpring seasonSummer   seasonFall
       1.1592590    1.4685857    0.8917273 

Code

``` r

exp(confint(water_fit_year_factor)[season_terms, ])
```

                     2.5 %   97.5 %
    seasonSpring 0.9845568 1.364961
    seasonSummer 1.2658094 1.703846
    seasonFall   0.7501096 1.060082

### 11.4 Interpretation of Sensitivity Analyses

The use of HC3 robust standard errors produced results similar to those
obtained using conventional standard errors. The adjusted geometric mean
ratio for summer remained 1.508 (95% CI: 1.301 to 1.747, p = 5.042e-08).

After excluding the largest outbreak in Wisconsin in 1993, the
analytical dataset contained 3,105 records. The estimated geometric mean
ratio for summer changed only slightly to 1.507 (95% CI: 1.302 to
1.745).

When calendar year was treated as a categorical variable, the estimated
geometric mean ratio for summer decreased to 1.469 (95% CI: 1.266 to
1.704), but the association remained statistically significant under
conventional regression assumptions.

Across all three sensitivity analyses, summer remained positively
associated with outbreak size compared with winter. No statistically
significant differences were detected for spring or fall compared with
winter.

These findings suggest that the main result is not strongly dependent on
the largest outbreak, the conventional standard error calculation, or
the linear specification of calendar year.

### 11.5 Comparison of Regression Results

The estimated geometric mean ratios for summer relative to winter are
compared across the different analytical approaches.

Code

``` r

water_results <- data.frame(
  Model = c(
    "Fully adjusted",
    "Robust standard errors",
    "Excluding largest outbreak",
    "Categorical year"
  ),
  Ratio = exp(c(
    coef(water_fit3)["seasonSummer"],
    coef(water_fit3)["seasonSummer"],
    coef(water_fit_no_extreme)["seasonSummer"],
    coef(water_fit_year_factor)["seasonSummer"]
  )),
  Lower = exp(c(
    confint(water_fit3)["seasonSummer", 1],
    coefci(water_fit3, vcov. = water_robust)["seasonSummer", 1],
    confint(water_fit_no_extreme)["seasonSummer", 1],
    confint(water_fit_year_factor)["seasonSummer", 1]
  )),
  Upper = exp(c(
    confint(water_fit3)["seasonSummer", 2],
    coefci(water_fit3, vcov. = water_robust)["seasonSummer", 2],
    confint(water_fit_no_extreme)["seasonSummer", 2],
    confint(water_fit_year_factor)["seasonSummer", 2]
  ))
)

knitr::kable(
  water_results,
  digits = 3,
  caption = "Geometric mean ratios for summer relative to winter across analytical approaches."
)
```

| Model                      | Ratio | Lower | Upper |
|:---------------------------|------:|------:|------:|
| Fully adjusted             | 1.508 | 1.301 | 1.748 |
| Robust standard errors     | 1.508 | 1.301 | 1.747 |
| Excluding largest outbreak | 1.507 | 1.302 | 1.745 |
| Categorical year           | 1.469 | 1.266 | 1.704 |

Geometric mean ratios for summer relative to winter across analytical
approaches. {.table .caption-top}

Code

``` r

ggplot(water_results, aes(x = Ratio, y = Model)) +
  geom_vline(xintercept = 1, linetype = "dashed") +
  geom_errorbar(
    aes(xmin = Lower, xmax = Upper),
    orientation = "y", width = 0.15
  ) +
  geom_point(size = 3, color = "steelblue") +
  scale_y_discrete(limits = rev(water_results$Model)) +
  labs(
    x = "Geometric Mean Ratio (Summer vs. Winter)",
    y = NULL
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-38-1.png)

Comparison of summer outbreak size estimates across analytical
approaches.

## 12 Discussion

### 12.1 Main Findings

This study examined seasonal differences in the size of reported
waterborne disease outbreaks using 3,106 outbreak records from 1971 to
2023.

The descriptive analysis showed that summer had both the highest number
of reported outbreaks and the highest median outbreak size. The median
outbreak size was 12 illnesses in summer, compared with 6 in winter, 7
in spring, and 6 in fall.

The Kruskal-Wallis test and pairwise Wilcoxon tests provided evidence of
differences in outbreak size distributions between summer and the other
seasons.

After adjusting for calendar year and water exposure type, the geometric
mean outbreak size was approximately 50.8% higher in summer than in
winter (robust 95% CI: 1.301 to 1.747).

The sensitivity analyses produced consistent results. Excluding the
largest outbreak and treating calendar year as a categorical variable
did not substantially change the main conclusion.

The secondary analysis also showed that summer had considerably more
reported outbreaks than expected under a constant daily reporting rate.

### 12.2 Public Health Implications

The observed seasonal pattern may be related to changes in recreational
water use and environmental conditions during warmer months.

The proportion of outbreaks associated with untreated recreational water
was higher in summer than in other seasons. However, the association
between summer and outbreak size remained after adjusting for water
exposure type.

These findings suggest that summer may be an important period for water
safety monitoring and public health prevention efforts. Further research
would be needed to identify the specific factors responsible for the
observed seasonal differences.

### 12.3 Limitations

First, the dataset includes reported outbreaks rather than all
waterborne outbreaks. Underreporting and changes in surveillance
practices may influence the observed results.

Second, the analysis is observational. The association between season
and outbreak size cannot be interpreted as causal.

Third, the regression model adjusts for calendar year and water exposure
type, but other potentially important factors, such as geographical
location, pathogen characteristics, water temperature, and population
exposure, are not included.

Fourth, although log transformation improves the distribution of
outbreak size, model diagnostics indicate remaining heteroscedasticity
and departures from residual normality. Robust standard errors were used
to address heteroscedasticity, but they do not resolve all possible
model limitations.

Fifth, outbreaks occurring in the same geographical region or time
period may not be statistically independent.

Finally, the dataset does not provide information on the total
population exposed to different water sources. Therefore, the results
describe reported outbreak frequency and size rather than individual
infection risk or population-level disease incidence.

### 12.4 Future Research

Future studies could include geographical information, weather
conditions, pathogen characteristics, and population exposure data to
better understand the factors associated with seasonal differences in
waterborne disease outbreaks.

## 13 Conclusion

Reported waterborne disease outbreaks were more frequent and generally
larger during summer than during other seasons.

After adjusting for calendar year and water exposure type, the geometric
mean outbreak size in summer was approximately 50.8% higher than in
winter.

This association remained consistent across sensitivity analyses,
suggesting that the main finding was not strongly influenced by the
largest outbreak or the selected specification of calendar year.

The results highlight the importance of considering season when studying
reported waterborne disease outbreaks, while recognizing the limitations
of observational surveillance data.

## 14 AI Use Disclosure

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
