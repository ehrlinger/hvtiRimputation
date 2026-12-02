* **`impute_multiple()` keeps mice's convergence chain**, and the new
  `imputation_chain()` returns it as a data frame of the mean and standard
  deviation of each imputed variable by iteration and imputation, for the
  trace plots that show whether `maxit` was enough.
* **A method that draws continuous values for a logical column is refused
  again under mice 3.20.0.** That release's `complete()` coerces a logical
  column back to logical itself, so a `"norm"` draw of 0.09 arrived as
  `TRUE` and passed the 0/1 check. The check now reads mice's raw draws.
