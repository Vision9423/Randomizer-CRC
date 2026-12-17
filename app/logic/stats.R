box::use(
  dplyr[count, if_else, mutate],
  lubridate[dyears, interval],
  labelled[set_variable_labels],
  gtsummary[
    tbl_summary,
    add_overall,
    add_p,
    bold_labels,
    bold_p,
    modify_header,
    as_gt,
    style_number
  ],
  plotly[plot_ly, config],
  app / logic / patients[get_df_factors],
)

#' @export
prepare_stats_data <- function(data) {
  data |>
    get_df_factors() |>
    mutate(
      age = interval(
        start = date_birth,
        end = datetime_randomization
      ) /
        dyears(),
      fong_cat = if_else(fong < 3, 0, 1) |>
        factor(
          levels = c(0, 1),
          labels = c("0-2", "3-5")
        )
    ) |>
    set_variable_labels(
      sex = "Пол",
      mts_interval = "Срок метастазирования",
      fong = "Баллов по шкале Fong",
      center = "Клинический центр",
      mutation = "Мутационный статус",
      mts_localization = "Локализация метастаза",
      act_after_oper = "АХТ после первичного лечения",
      treatment = "Группа",
      age = "Возраст",
      fong_cat = "Баллов по шкале Fong (категория)",
      node_status = "N-статус первичной опухоли",
      mts_num = "Количество метастазов",
      mts_size = "Размер наибольшего метастаза",
      cea_preop = "РЭА перед метастазэктомией",
      .strict = FALSE
    )
}

#' @export
build_treatment_table <- function(patients_df) {
  tbl_summary(
    data = patients_df,
    by = treatment,
    include = c(
      age,
      sex,
      center,
      mts_localization,
      fong,
      fong_cat,
      mts_interval,
      node_status,
      mts_num,
      mts_size,
      cea_preop,
      mutation,
      act_after_oper
    ),
    type = list(
      age ~ "continuous",
      fong ~ "continuous"
    ),
    digits = list(
      age = 1
    )
  ) |>
    add_overall(
      last = TRUE,
      col_label = "**Всего**  \nN = {style_number(N)}"
    ) |>
    modify_header(label = "**Показатель**") |>
    add_p() |>
    bold_labels() |>
    bold_p() |>
    as_gt()
}

#' @export
build_center_table <- function(patients_df) {
  tbl_summary(
    data = patients_df,
    by = center,
    include = c(
      age,
      sex,
      treatment,
      mts_localization,
      fong,
      fong_cat,
      mts_interval,
      node_status,
      mts_num,
      mts_size,
      cea_preop,
      mutation,
      act_after_oper
    ),
    type = list(
      age ~ "continuous",
      fong ~ "continuous"
    ),
    digits = list(
      age = 1
    )
  ) |>
    modify_header(label = "**Показатель**") |>
    add_p() |>
    bold_labels() |>
    bold_p() |>
    as_gt()
}

#' @export
plot_treatment_pie <- function(patients_df) {
  df_treatment <- count(patients_df, treatment)

  plot_ly(
    type = "pie",
    labels = df_treatment$treatment,
    values = df_treatment$n,
    textinfo = "value+percent",
    insidetextorientation = "radial",
    showlegend = FALSE
  ) |>
    config(locale = "ru")
}

#' @export
plot_center_pie <- function(patients_df) {
  df_center <- count(patients_df, center)

  plot_ly(
    type = "pie",
    labels = df_center$center,
    values = df_center$n,
    textinfo = "value+percent",
    insidetextorientation = "radial",
    showlegend = FALSE
  ) |>
    config(locale = "ru")
}
