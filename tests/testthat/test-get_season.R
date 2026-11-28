test_that("months are correctly converted to seasons", {
  expect_equal(
    as.character(get_season(1:12)),
    c("Winter", "Winter", "Spring", "Spring",
      "Spring", "Summer", "Summer", "Summer",
      "Fall", "Fall", "Fall", "Winter")
  )
})

test_that("invalid months return missing values", {
  expect_true(all(is.na(get_season(c(0, 13, NA)))))
})

test_that("season factor levels are correctly ordered", {
  expect_equal(
    levels(get_season(1:12)),
    c("Winter", "Spring", "Summer", "Fall")
  )
})