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

test_that("imputation_chain() flattens the chain arrays value for value", {
  withr::local_seed(2)
  d <- data.frame(a = stats::rnorm(40), b = stats::rnorm(40),
                  t = stats::rexp(40))
  d$a[1:6] <- NA
  d$b[7:12] <- NA
  x <- impute_multiple(
    d, vars = c("a", "b"), m = 2, predictors = "t", seed = 2, maxit = 3
  )
  ch <- imputation_chain(x)
  cell <- function(v, it, im) {
    ch[ch$variable == v & ch$iteration == it & ch$imputation == im, ]
  }
  one <- cell("a", 2L, 1L)
  expect_equal(nrow(one), 1L)
  expect_equal(one$mean, x$chain$mean["a", 2, 1][[1L]])
  expect_equal(one$sd, sqrt(x$chain$var["a", 2, 1][[1L]]))
  two <- cell("b", 3L, 2L)
  expect_equal(nrow(two), 1L)
  expect_equal(two$mean, x$chain$mean["b", 3, 2][[1L]])
  expect_equal(two$sd, sqrt(x$chain$var["b", 3, 2][[1L]]))
})

test_that("a variable in vars with nothing to fill contributes no rows", {
  withr::local_seed(3)
  d <- data.frame(a = stats::rnorm(40), c = stats::rnorm(40),
                  t = stats::rexp(40))
  d$a[1:6] <- NA
  x <- impute_multiple(
    d, vars = c("a", "c"), m = 2, predictors = "t", seed = 3, maxit = 2
  )
  ch <- imputation_chain(x)
  expect_identical(unique(ch$variable), "a")
  expect_equal(nrow(ch), 2L * 2L)
})

test_that("an object made before the chain was kept is refused by name", {
  d <- data.frame(a = c(NA, 1:29), t = stats::rexp(30))
  x <- impute_multiple(d, vars = "a", m = 2, predictors = "t", seed = 4,
                       maxit = 2)
  x$chain <- NULL
  expect_error(imputation_chain(x), class = "hvtiRimputation_invalid_input",
               regexp = "0.1.6")
})
