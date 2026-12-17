# Единый словарь значений и подписей факторов.

#' @export
labels <- list(
  sex = c(
    "Мужской" = 0,
    "Женский" = 1
  ),
  center = c(
    "МНИОИ им. П.А. Герцена" = 0,
    "НМИЦ онкологии им. Н.Н. Блохина" = 1,
    'ММКЦ "Коммунарка"' = 2,
    "Онкологический центр № 1 ГКБ имени С.С. Юдина" = 3
  ),
  mts_localization = c(
    "Печень" = 0,
    "Лёгкие" = 1
  ),
  mts_interval = c(
    "6-12 месяцев" = 0,
    "Более 12 месяцев" = 1
  ),
  node_status = c(
    "N0" = 0,
    "N+" = 1
  ),
  mts_num = c(
    "Один" = 0,
    "Более одного" = 1
  ),
  mts_size = c(
    "Не более 5,0 см" = 0,
    "Более 5,0 см" = 1
  ),
  cea_preop = c(
    "Не более 200 нг/мл" = 0,
    "Более 200 нг/мл" = 1
  ),
  mutation = c(
    "wtRAS" = 0,
    "mRAS" = 1
  ),
  act_after_oper = c(
    "Не проводилась" = 0,
    "Проводилась" = 1
  ),
  treatment = c(
    "Динамическое наблюдение" = 0,
    "Адъювантная химиотерапия" = 1
  )
)

#' @export
factor_choices <- function(name) {
  as.list(labels[[name]])
}

#' @export
to_factor <- function(x, name) {
  values <- labels[[name]]
  factor(
    x = x,
    levels = as.numeric(values),
    labels = names(values)
  )
}
