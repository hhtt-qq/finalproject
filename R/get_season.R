#' Convert Month Numbers to Seasons
#'
#' Converts month numbers into four seasonal categories.
#'
#' @param month A numeric vector of month numbers from 1 to 12.
#'
#' @return A factor with levels Winter, Spring, Summer, and Fall.
#'   Invalid or missing month values are returned as NA.
#'
#' @export
#'
#' @examples
#' get_season(1:12)
#' get_season(c(1, 4, 7, 10))
get_season <- function(month) {
  season <- dplyr::case_when(
    month %in% 3:5 ~ "Spring",
    month %in% 6:8 ~ "Summer",
    month %in% 9:11 ~ "Fall",
    month %in% c(12, 1, 2) ~ "Winter",
    TRUE ~ NA_character_
  )
  
  factor(season,
         levels = c("Winter", "Spring", "Summer", "Fall"))
}