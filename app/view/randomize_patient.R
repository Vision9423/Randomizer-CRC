box::use(
  sh = shiny,
  bsl = bslib,
  bsi = bsicons,
  sw = shinyWidgets,
  sf = shinyFeedback,
  sb = shinybusy,
  lubridate[dyears, interval],
  gtsummary[style_number],
  app / logic / labels[factor_choices, to_factor],
  app /
    logic /
    patients[
      build_patient_df,
      calculate_fong,
      is_patient_info_complete
    ],
  app / logic / randomization[randomize_patient],
)

#' @export
ui <- function(id) {
  ns <- sh$NS(id)

  sh$tagList(
    bsl$card(
      bsl$card_header(
        sh$h4("Клинический центр")
      ),
      bsl$card_body(
        sw$radioGroupButtons(
          inputId = ns("center"),
          label = NULL,
          choices = factor_choices("center"),
          selected = character(0)
        )
      )
    ),
    bsl$card(
      sh$textInput(
        inputId = ns("name"),
        label = "ФИО пациента",
        placeholder = "Введите ФИО пациента",
        width = "500px"
      ),
      sw$radioGroupButtons(
        inputId = ns("sex"),
        label = "Пол",
        choices = factor_choices("sex"),
        selected = character(0)
      ),
      sh$dateInput(
        inputId = ns("date_birth"),
        label = "Дата рождения пациента",
        language = "ru",
        weekstart = 1,
        format = "dd.mm.yyyy",
        width = "500px"
      )
    ),
    bsl$card(
      sw$radioGroupButtons(
        inputId = ns("mts_localization"),
        label = "Локализация метастазов",
        choices = factor_choices("mts_localization"),
        selected = character(0)
      ),
      sw$radioGroupButtons(
        inputId = ns("mutation"),
        label = "Мутационный статус",
        choices = factor_choices("mutation"),
        selected = character(0)
      ),
      sw$radioGroupButtons(
        inputId = ns("act_after_oper"),
        label = "АХТ после хирургического удаления первичной опухоли",
        choices = factor_choices("act_after_oper"),
        selected = character(0)
      )
    ),
    bsl$card(
      bsl$card_header(
        sh$h4("Шкала Fong")
      ),
      bsl$card_body(
        sw$radioGroupButtons(
          inputId = ns("mts_interval"),
          label = "Интервал между датой удаления первичной опухоли и датой выявления метастазирования",
          choices = factor_choices("mts_interval"),
          selected = character(0)
        ),
        sw$radioGroupButtons(
          inputId = ns("node_status"),
          label = "N-статус первичной опухоли",
          choices = factor_choices("node_status"),
          selected = character(0)
        ),
        sw$radioGroupButtons(
          inputId = ns("mts_num"),
          label = "Количество метастазов",
          choices = factor_choices("mts_num"),
          selected = character(0)
        ),
        sw$radioGroupButtons(
          inputId = ns("mts_size"),
          label = "Размер наибольшего метастаза",
          choices = factor_choices("mts_size"),
          selected = character(0)
        ),
        sw$radioGroupButtons(
          inputId = ns("cea_preop"),
          label = "Раково-эмбриональный антиген (РЭА) перед метастазэктомией",
          choices = factor_choices("cea_preop"),
          selected = character(0)
        )
      ),
      # количество баллов по шкале Fong
      bsl$value_box(
        title = "Баллов по шкале Fong",
        value = sh$textOutput(ns("fong_score")),
        showcase = bsi$bs_icon("clipboard-data")
      )
    ),
    sh$actionButton(
      inputId = ns("add_patient"),
      label = "Рандомизировать пациента",
      icon = sh$icon("hospital-user"),
      class = "btn-info mb-5"
    )
  )
}

render_ui_new_patient_confirm <- function(data) {
  center <- to_factor(data$center, "center")
  name <- data$name
  sex <- to_factor(data$sex, "sex")
  date_birth <- format.Date(data$date_birth, format = "%d.%m.%Y")
  age <- interval(
    start = data$date_birth,
    end = Sys.Date()
  ) /
    dyears()
  age <- style_number(age, digits = 1)

  mts_localization <- to_factor(data$mts_localization, "mts_localization")
  mutation <- to_factor(data$mutation, "mutation")
  act_after_oper <- to_factor(data$act_after_oper, "act_after_oper")
  mts_interval <- to_factor(data$mts_interval, "mts_interval")
  node_status <- to_factor(data$node_status, "node_status")
  mts_num <- to_factor(data$mts_num, "mts_num")
  mts_size <- to_factor(data$mts_size, "mts_size")
  cea_preop <- to_factor(data$cea_preop, "cea_preop")
  fong <- data$fong

  sh$tagList(
    bsl$card(
      sh$p(sh$strong("Клинический центр: "), center)
    ),
    bsl$card(
      sh$p(sh$strong("ФИО: "), name),
      sh$p(sh$strong("Пол: "), sex),
      sh$p(sh$strong("Дата рождения: "), date_birth),
      sh$p(sh$strong("Возраст: "), age, " лет")
    ),
    bsl$card(
      sh$p(sh$strong("Локализация метастаза: "), mts_localization),
      sh$p(sh$strong("Мутационный статус: "), mutation),
      sh$p(sh$strong("АХТ после первичного лечения: "), act_after_oper)
    ),
    bsl$card(
      bsl$card_header(
        sh$h4("Шкала Fong")
      ),
      bsl$card_body(
        sh$p(sh$strong("Срок метастазирования: "), mts_interval),
        sh$p(sh$strong("N-статус первичной опухоли: "), node_status),
        sh$p(sh$strong("Количество метастазов: "), mts_num),
        sh$p(sh$strong("Размер наибольшего метастаза: "), mts_size),
        sh$p(sh$strong("РЭА перед метастазэктомией: "), cea_preop),
        bsl$value_box(
          title = "Баллов по шкале Fong",
          value = fong,
          showcase = bsi$bs_icon("clipboard-data")
        )
      )
    )
  )
}

new_patient_confirm <- function(data, ns) {
  sh$showModal(sh$modalDialog(
    title = "Подтвердите введенные данные",
    size = "l",
    render_ui_new_patient_confirm(data),
    footer = sh$tagList(
      sh$actionButton(
        inputId = ns("confirm_randomization"),
        "Рандомизировать",
        class = "btn-success"
      ),
      sh$modalButton("Отменить")
    ),
    easyClose = FALSE
  ))
}

render_randomization_result <- function(data, treatment) {
  color <- ifelse(treatment == 0, "#006400", "#FF4500")
  treatment <- to_factor(treatment, "treatment")

  sh$tagList(
    sh$p(
      "Пациент",
      sh$tags$b(data$name),
      "рандомизирован в группу:",
      style = "text-align: center;"
    ),
    sh$h3(
      treatment,
      style = sprintf(
        "border: 3px solid %s; padding: 10px; border-radius: 10px; text-align: center; display: inline-block;",
        color
      )
    )
  )
}

reset_patient_info <- function() {
  sh$updateTextInput(
    inputId = "name",
    value = ""
  )
  sh$updateDateInput(
    inputId = "date_birth",
    value = Sys.Date()
  )

  radio_btns_to_reset <- c(
    "sex",
    "mts_localization",
    "mutation",
    "act_after_oper",
    "mts_interval",
    "node_status",
    "mts_num",
    "mts_size",
    "cea_preop"
  )

  for (btn_id in radio_btns_to_reset) {
    sw$updateRadioGroupButtons(
      inputId = btn_id,
      selected = character(0)
    )
  }
}

#' @export
server <- function(id, db, auth) {
  sh$moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # выключить выбор центра, если пользователь не админ
    sh$observe({
      sh$req(auth()$user_auth)
      is_admin <- identical(auth()$info$role, "admin")
      sw$updateRadioGroupButtons(
        inputId = "center",
        selected = auth()$info$center,
        disabled = !is_admin
      )
    })

    user_center <- sh$reactive({
      if (identical(auth()$info$role, "admin")) {
        input$center
      } else {
        auth()$info$center
      }
    })

    patient_info_list <- sh$reactive({
      sh$req(auth()$user_auth)
      list(
        name = input$name,
        sex = input$sex,
        date_birth = input$date_birth,
        center = user_center(),
        mts_localization = input$mts_localization,
        mts_interval = input$mts_interval,
        node_status = input$node_status,
        mts_num = input$mts_num,
        mts_size = input$mts_size,
        cea_preop = input$cea_preop,
        mutation = input$mutation,
        act_after_oper = input$act_after_oper
      )
    }) |>
      sh$bindEvent(input$add_patient)

    is_full_info <- sh$reactive({
      is_patient_info_complete(patient_info_list())
    })

    patient_info_df <- sh$reactive({
      sh$req(is_full_info())
      build_patient_df(patient_info_list())
    })

    sh$observe({
      sf$feedbackWarning(
        inputId = "name",
        show = !sh$isTruthy(input$name),
        text = "Пожалуйста, заполните ФИО пациента"
      )
      sf$feedbackWarning(
        inputId = "date_birth",
        show = !sh$isTruthy(input$date_birth),
        text = "Пожалуйста, заполните дату рождения пациента"
      )

      if (is_full_info()) {
        new_patient_confirm(patient_info_df(), ns)
      } else {
        sb$notify_warning(
          text = "Не все поля заполнены",
          position = "center-top"
        )
      }
    }) |>
      sh$bindEvent(input$add_patient)

    # количество баллов по шкале Fong
    fong_score <- sh$reactive({
      calculate_fong(
        mts_interval = input$mts_interval,
        node_status = input$node_status,
        mts_num = input$mts_num,
        mts_size = input$mts_size,
        cea_preop = input$cea_preop
      )
    })

    output$fong_score <- sh$renderText({
      fong_score()
    })

    # рандомизировать пациента
    sh$observe({
      sh$removeModal()
      sb$show_modal_spinner(
        spin = "fingerprint",
        text = "Подождите, идет процесс рандомизации..."
      )
      treatment <- tryCatch(
        randomize_patient(db, patient_info_df()),
        error = function(e) e
      )
      sb$remove_modal_spinner()

      if (inherits(treatment, "error")) {
        sb$notify_warning(
          text = conditionMessage(treatment),
          position = "center-top"
        )
        return()
      }

      sh$showModal(sh$modalDialog(
        title = "Пациент успешно рандомизирован и добавлен в базу данных",
        render_randomization_result(patient_info_df(), treatment),
        footer = sh$tagList(
          sh$modalButton("Закрыть окно")
        ),
        easyClose = FALSE
      ))
      reset_patient_info()
    }) |>
      sh$bindEvent(input$confirm_randomization)
  })
}
