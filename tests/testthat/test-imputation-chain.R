test_that("imputation_chain() returns mice's chain, one row per variable x iteration x imputation", { # nolint: line_length_linter.
  withr::local_seed(1)
  d <- data.frame(
    a = stats::rnorm(40), b = factor(sample(c("x", "y"), 40, TRUE)),
    t = stats::rexp(40), s = stats::rbinom(40, 1, 0.5)
  )
  d$a[1:6] <- NA
  d$b[7:9] <- NA
  x <- impute_multiple(
    d, vars = c("a", "b"), m = 2, predictors = c("t", "s"), seed = 1, maxit = 3
  )
  ch <- imputation_chain(x)
  expect_named(ch, c("variable", "iteration", "imputation", "mean", "sd"))
  expect_setequal(unique(ch$variable), c("a", "b"))
  expect_equal(nrow(ch), 2L * 3L * 2L)
  expect_true(all(is.finite(ch$mean[ch$variable == "a"])))
  expect_true(all(ch$sd[ch$variable == "a"] >= 0))
})

test_that("imputation_chain() is reproducible and refuses other objects", {
  d <- data.frame(a = c(NA, stats::rnorm(29)), t = stats::rexp(30))
  fit <- function() {
    impute_multiple(d, vars = "a", m = 2, predictors = "t", seed = 9, maxit = 2)
  }
  one <- imputation_chain(fit())
  two <- imputation_chain(fit())
  expect_identical(one, two)
  expect_error(imputation_chain(d), class = "hvtiRimputation_invalid_input")
})
