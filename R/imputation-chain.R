#' The convergence chain of a multiple imputation
#'
#' The mean and standard deviation of each imputed variable's filled values
#' at every iteration of every imputation, as `mice` recorded them. Plotted
#' against `iteration`, one line per `imputation`, the streams should mix and
#' show no trend; if they have not settled, raise `maxit`. This is the
#' convergence diagnostic for chained equations (van Buuren and
#' Groothuis-Oudshoorn 2011, doi:10.18637/jss.v045.i03).
#'
#' The rows are `mice`'s `chainMean` and `chainVar` from the `mids` object.
#' The SAS side has no equivalent: `mult_imput` ran `PROC MI`, which keeps no
#' chain.
#'
#' For a factor (or other non-numeric) variable, `mice` computes these
#' statistics on the integer codes of the filled values, so the trace shows
#' mixing, not the mean of a level.
#'
#' @param x An `hvti_imputation_multi` from [impute_multiple()].
#' @return A data frame with columns `variable`, `iteration`, `imputation`,
#'   `mean` and `sd`, one row per imputed variable, iteration and
#'   imputation. A variable in `vars` with nothing to fill has no rows. `sd`
#'   is `NA` when a variable had exactly one value to fill, since the
#'   variance of one value is undefined.
#' @export
imputation_chain <- function(x) {
  if (!inherits(x, "hvti_imputation_multi")) {
    abort("`x` must be an hvti_imputation_multi from impute_multiple(), not a ",
          class(x)[[1L]], ".", class = "invalid_input")
  }
  if (is.null(x$chain)) {
    abort("`x` has no convergence chain: it was made before hvtiRimputation ",
          "0.1.6. Re-run impute_multiple() to keep one.",
          class = "invalid_input")
  }
  mean_arr <- x$chain$mean
  sd_arr <- sqrt(x$chain$var)
  grid <- expand.grid(
    variable = dimnames(mean_arr)[[1L]],
    iteration = seq_len(dim(mean_arr)[[2L]]),
    imputation = seq_len(dim(mean_arr)[[3L]]),
    stringsAsFactors = FALSE
  )
  out <- data.frame(grid, mean = as.vector(mean_arr), sd = as.vector(sd_arr))
  keep <- out$variable %in% x$provenance$vars & !is.na(out$mean)
  out <- out[keep, , drop = FALSE]
  rownames(out) <- NULL
  out
}
