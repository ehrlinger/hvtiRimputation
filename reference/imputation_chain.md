# The convergence chain of a multiple imputation

The mean and standard deviation of each imputed variable's filled values
at every iteration of every imputation, as `mice` recorded them. Plotted
against `iteration`, one line per `imputation`, the streams should mix
and show no trend; if they have not settled, raise `maxit`. This is the
convergence diagnostic for chained equations (van Buuren and
Groothuis-Oudshoorn 2011, doi:10.18637/jss.v045.i03).

## Usage

``` r
imputation_chain(x)
```

## Arguments

- x:

  An `hvti_imputation_multi` from
  [`impute_multiple()`](https://ehrlinger.github.io/hvtiRimputation/reference/impute_multiple.md).

## Value

A data frame with columns `variable`, `iteration`, `imputation`, `mean`
and `sd`, one row per imputed variable, iteration and imputation. A
variable in `vars` with nothing to fill has no rows. `sd` is `NA` when a
variable had exactly one value to fill, since the variance of one value
is undefined.

## Details

The rows are `mice`'s `chainMean` and `chainVar` from the `mids` object.
The SAS side has no equivalent: `mult_imput` ran `PROC MI`, which keeps
no chain.

For a factor (or other non-numeric) variable, `mice` computes these
statistics on the integer codes of the filled values, so the trace shows
mixing, not the mean of a level.
