box::use(
  dplyr[
    arrange,
    case_match,
    collect,
    desc,
    filter,
    group_by,
    mutate,
    relocate,
    row_number,
    select,
    ungroup
  ],
  tibble[as_tibble_row],
  app / logic / labels[to_factor],
)

#' @export
load_patients <- function(db, is_admin, center) {
  patients <- db$tables$patients
  if (!is_admin) {
    patients <- filter(patients, center == .env$center)
  }
  collect(patients)
}

#' @export
calculate_fong <- function(
  mts_interval = NULL,
  node_status = NULL,
  mts_num = NULL,
  mts_size = NULL,
  cea_preop = NULL
) {
  as_flag <- function(x, default) {
    if (is.null(x) || length(x) == 0 || is.na(x)) {
      return(default)
    }
    x <- as.character(x)
    if (!nzchar(x)) {
      return(default)
    }
    as.integer(x)
  }

  as.integer(1L - as_flag(mts_interval, 1L)) +
    as_flag(node_status, 0L) +
    as_flag(mts_num, 0L) +
    as_flag(mts_size, 0L) +
    as_flag(cea_preop, 0L)
}

#' @export
is_patient_info_complete <- function(info) {
  all(vapply(
    info,
    function(x) {
      !is.null(x) &&
        length(x) > 0 &&
        !all(is.na(x)) &&
        !(is.character(x) && length(x) == 1 && !nzchar(x))
    },
    logical(1)
  ))
}

#' @export
build_patient_df <- function(info) {
  integer_fields <- c(
    "sex",
    "center",
    "mts_localization",
    "mts_interval",
    "node_status",
    "mts_num",
    "mts_size",
    "cea_preop",
    "mutation",
    "act_after_oper"
  )

  for (field in integer_fields) {
    info[[field]] <- as.integer(info[[field]])
  }

  info$fong <- calculate_fong(
    mts_interval = info$mts_interval,
    node_status = info$node_status,
    mts_num = info$mts_num,
    mts_size = info$mts_size,
    cea_preop = info$cea_preop
  )

  as_tibble_row(info)
}

#' @export
get_df_factors <- function(data) {
  mutate(
    data,
    sex = to_factor(sex, "sex"),
    center = to_factor(center, "center"),
    mts_localization = to_factor(mts_localization, "mts_localization"),
    mts_interval = to_factor(mts_interval, "mts_interval"),
    node_status = to_factor(node_status, "node_status"),
    mts_num = to_factor(mts_num, "mts_num"),
    mts_size = to_factor(mts_size, "mts_size"),
    cea_preop = to_factor(cea_preop, "cea_preop"),
    mutation = to_factor(mutation, "mutation"),
    act_after_oper = to_factor(act_after_oper, "act_after_oper"),
    treatment = to_factor(treatment, "treatment")
  )
}

#' @export
prepare_patients_table <- function(data, is_admin) {
  shiny_data <- data |>
    get_df_factors() |>
    mutate(patient_num = row_number()) |>
    group_by(center) |>
    mutate(patient_num_center = row_number()) |>
    ungroup() |>
    arrange(
      desc(datetime_randomization),
      desc(id)
    ) |>
    relocate(
      patient_num,
      patient_num_center,
      .after = id
    )

  if (!is_admin) {
    shiny_data <- select(shiny_data, -c(id, patient_num))
  }

  shiny_data
}

#' @export
get_ru_colnames <- function(data) {
  original_colnames <- names(data)

  case_match(
    original_colnames,
    "id" ~ "ID в БД",
    "patient_num" ~ "Номер в порядке добавления",
    "patient_num_center" ~ "Номер в порядке добавления в клиническом центре",
    "name" ~ "ФИО пациента",
    "sex" ~ "Пол",
    "date_birth" ~ "Дата рождения",
    "center" ~ "Клинический центр",
    "treatment" ~ "Группа",
    "mts_localization" ~ "Локализация метастаза",
    "mts_interval" ~ "Срок метастазирования",
    "fong" ~ "Баллов по шкале Fong",
    "node_status" ~ "N-статус первичной опухоли",
    "mts_num" ~ "Количество метастазов",
    "mts_size" ~ "Размер наибольшего метастаза",
    "cea_preop" ~ "РЭА перед метастазэктомией",
    "mutation" ~ "Мутационный статус",
    "act_after_oper" ~ "АХТ после первичного лечения",
    "datetime_randomization" ~ "Дата и время рандомизации",
    .default = original_colnames
  )
}
