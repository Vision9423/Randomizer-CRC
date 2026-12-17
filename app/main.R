box::use(
  sh = shiny,
  bsl = bslib,
  shjs = shinyjs,
  sw = shinyWidgets,
  sa = shinyauthr,
)

box::use(
  app / logic / db[get_credentials],
  app / logic / gtsummary[setup_gtsummary],
  app / view / about[panel_about],
  app / view / ui_settings[ui_settings],
  app / view / auth[panel_auth_hidden, panel_login_buttons],
)

box::use(
  app / view / randomize_patient,
  app / view / patients_db,
  app / view / stat,
)

setup_gtsummary()

#' @export
ui <- bsl$page_navbar(
  window_title = "Рандомизация пациентов",
  id = "main_bar",
  lang = "ru",
  navbar_options = bsl$navbar_options(
    position = "static-top"
  ),

  # тема интерфейса
  theme = bsl$bs_theme(
    version = 5,
    bootswatch = "flatly",
    success = "#3CB371",
    base_font = bsl$font_google("Roboto")
  ),

  # колесо загрузки и предупреждения
  header = ui_settings,

  # о приложении
  panel_about,

  bsl$nav_spacer(),

  # авторизация
  panel_auth_hidden,

  # кнопки авторизации и выхода
  panel_login_buttons
)

#' @export
server <- function(db) {
  force(db)

  function(input, output, session) {
    # загрузить таблицу пользователей
    user_base <- get_credentials(db)

    logout_init <- sh$reactive({
      if (isTRUE(input$exit_confirm)) TRUE
    })

    # авторизация в приложение
    auth <- sa$loginServer(
      id = "login",
      data = user_base,
      user_col = "login",
      pwd_col = "password",
      sodium_hashed = TRUE,
      reload_on_logout = TRUE,
      log_out = sh$reactive(logout_init())
    )

    # перейти на вкладку авторизации по нажатию кнопки
    sh$observeEvent(input$login_btn, {
      bsl$nav_select(
        id = "main_bar",
        selected = "auth"
      )
    })

    sh$observe({
      is_auth <- sh$req(auth()$user_auth)
      shjs$toggle(id = "exit_btn", condition = is_auth)
      shjs$toggle(id = "login_btn", condition = !is_auth)
    })

    panels_inserted <- sh$reactiveVal(FALSE)

    sh$observe({
      sh$req(auth()$user_auth)
      sh$req(!panels_inserted())
      panels_inserted(TRUE)

      is_admin <- identical(auth()$info$role, "admin")

      bsl$nav_insert(
        id = "main_bar",
        nav = bsl$nav_panel(
          title = "Рандомизировать пациента",
          value = "randomize_patient",
          sh$div(
            class = "container my-5",
            randomize_patient$ui("randomize_patient")
          )
        ),
        target = "about",
        select = TRUE
      )

      bsl$nav_insert(
        id = "main_bar",
        nav = bsl$nav_panel(
          title = "База данных пациентов",
          value = "patients_db",
          sh$div(
            class = "container my-5",
            patients_db$ui("patients_db")
          )
        ),
        target = "randomize_patient"
      )

      if (is_admin) {
        bsl$nav_insert(
          id = "main_bar",
          nav = bsl$nav_panel(
            title = "Статистика",
            value = "stat",
            sh$div(
              class = "container my-2",
              stat$ui("stat")
            )
          ),
          target = "patients_db"
        )
      }
    })

    # выход из приложения
    sh$observeEvent(input$exit_btn, {
      sw$ask_confirmation(
        inputId = "exit_confirm",
        title = "Выйти из приложения?",
        btn_labels = c("Отмена", "Выйти"),
        allowEscapeKey = TRUE,
        closeOnClickOutside = TRUE
      )
    })

    # рандомизировать нового пациента
    randomize_patient$server("randomize_patient", db = db, auth = auth)

    # база данных пациентов
    patients_db$server("patients_db", db = db, auth = auth)

    # статистика
    stat$server("stat", db = db, auth = auth)
  }
}
