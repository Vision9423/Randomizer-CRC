box::use(
  gtsummary[theme_gtsummary_language],
)

#' @export
setup_gtsummary <- function() {
  theme_gtsummary_language(
    language = "en",
    decimal.mark = ",",
    big.mark = NULL,
    iqr.sep = " – ",
    ci.sep = " – ",
    set_theme = TRUE
  )
}
