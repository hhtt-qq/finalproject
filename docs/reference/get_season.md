# Convert Month Numbers to Seasons

Converts month numbers into four seasonal categories.

## Usage

``` r
get_season(month)
```

## Arguments

- month:

  A numeric vector of month numbers from 1 to 12.

## Value

A factor with levels Winter, Spring, Summer, and Fall. Invalid or
missing month values are returned as NA.

## Examples

``` r
get_season(1:12)
#>  [1] Winter Winter Spring Spring Spring Summer Summer Summer Fall   Fall  
#> [11] Fall   Winter
#> Levels: Winter Spring Summer Fall
get_season(c(1, 4, 7, 10))
#> [1] Winter Spring Summer Fall  
#> Levels: Winter Spring Summer Fall
```
