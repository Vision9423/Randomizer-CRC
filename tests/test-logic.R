# Проверка чистой логики без запуска Shiny.
# Запуск из корня проекта: Rscript tests/test-logic.R

options(box.path = getwd())

box::use(
  app / logic / labels[to_factor],
  app /
    logic /
    patients[
      build_patient_df,
      calculate_fong,
      get_df_factors,
      get_ru_colnames,
      is_patient_info_complete,
      prepare_patients_table
    ],
  app / logic / randomization[choose_treatment],
  app /
    logic /
    stats[
      build_center_table,
      build_treatment_table,
      plot_center_pie,
      plot_treatment_pie,
      prepare_stats_data
    ],
)

info <- list(
  name = "Иванов И.И.",
  sex = "0",
  date_birth = as.Date("1970-01-01"),
  center = "1",
  mts_localization = "0",
  mts_interval = "1",
  node_status = "0",
  mts_num = "0",
  mts_size = "0",
  cea_preop = "0",
  mutation = "1",
  act_after_oper = "1"
)

stopifnot(is_patient_info_complete(info))
patient <- build_patient_df(info)
stopifnot(patient$fong == 0)
stopifnot(calculate_fong("0", "1", "1", "1", "1") == 5)
stopifnot(calculate_fong() == 0)
stopifnot(identical(levels(to_factor(c(0, 1), "sex")), c("Мужской", "Женский")))

raw <- data.frame(
  id = 1:4,
  name = paste("P", 1:4),
  sex = c(0, 1, 0, 1),
  date_birth = as.Date(c(
    "1970-01-01",
    "1960-01-01",
    "1980-01-01",
    "1950-01-01"
  )),
  center = c(0, 1, 0, 1),
  treatment = c(0, 1, 0, 1),
  mts_localization = c(0, 1, 0, 1),
  fong = c(2, 4, 1, 5),
  mts_interval = c(0, 1, 0, 1),
  node_status = c(0, 1, 0, 1),
  mts_num = c(0, 1, 0, 1),
  mts_size = c(0, 1, 0, 1),
  cea_preop = c(0, 1, 0, 1),
  mutation = c(0, 1, 0, 1),
  act_after_oper = c(0, 1, 0, 1),
  datetime_randomization = as.POSIXct(
    c(
      "2026-01-01 10:00:00",
      "2026-01-02 10:00:00",
      "2026-01-03 10:00:00",
      "2026-01-04 10:00:00"
    ),
    tz = "UTC"
  )
)

stopifnot(is.factor(get_df_factors(raw)$treatment))
patient_table <- prepare_patients_table(raw, is_admin = FALSE)
stopifnot(
  !("id" %in% names(patient_table)),
  !("patient_num" %in% names(patient_table)),
  "patient_num_center" %in% names(patient_table)
)
stopifnot(
  get_ru_colnames(patient_table)[1] ==
    "Номер в порядке добавления в клиническом центре"
)

stats_data <- prepare_stats_data(raw)
stopifnot("age" %in% names(stats_data), is.factor(stats_data$fong_cat))
stopifnot(inherits(build_treatment_table(stats_data), "gt_tbl"))
stopifnot(inherits(build_center_table(stats_data), "gt_tbl"))
stopifnot(inherits(plot_treatment_pie(stats_data), "plotly"))
stopifnot(inherits(plot_center_pie(stats_data), "plotly"))

history <- data.frame(
  mts_interval = c(0, 1),
  fong = c(2, 4),
  center = c(0, 1),
  mutation = c(0, 1),
  mts_localization = c(0, 1),
  act_after_oper = c(0, 1),
  treatment = c(0, 1),
  fong_cat = c(0, 1)
)
stopifnot(choose_treatment(history, patient) %in% c(0, 1))

cat("All logic checks passed.\n")
