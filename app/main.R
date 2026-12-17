box::use(
  bsl = bslib,
)

box::use(
  app / ui / panels / about[panel_about],
  app / ui / panels / ui_settings[ui_settings],
)

bsl$bs_theme()

#" @export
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

server <- function(input, output, session) {
  # загрузить таблицу пользователей
  user_base <- dbReadTable(
    conn = pool,
    name = db_table_cred
  )

  # авторизация в приложение
  auth <- shinyauthr::loginServer(
    id = "login",
    data = user_base,
    user_col = "login",
    pwd_col = "password",
    sodium_hashed = TRUE,
    reload_on_logout = TRUE,
    log_out = reactive(logout_init())
  )

  # перейти на вкладку авторизации по нажатию кнопки
  observeEvent(input$login_btn, {
    nav_select(
      id = 'main_bar',
      selected = 'auth'
    )
  })

  observe({
    is_auth <- req(auth()$user_auth)
    is_admin <- auth()$info$role == 'admin'

    toggle(
      id = 'exit_btn',
      condition = is_auth
    )

    toggle(
      id = 'login_btn',
      condition = !is_auth
    )

    nav_insert(
      id = "main_bar",
      nav = panel_randomize_patient,
      target = "about",
      select = TRUE
    )

    nav_insert(
      id = "main_bar",
      nav = panel_patients_db,
      target = "randomize_patient"
    )

    if (is_admin) {
      nav_insert(
        id = "main_bar",
        nav = panel_stat,
        target = "patients_db"
      )
    }
  })

  # выход из приложения
  observeEvent(input$exit_btn, {
    ask_confirmation(
      inputId = "exit_confirm",
      title = "Выйти из приложения?",
      btn_labels = c('Отмена', "Выйти"),
      allowEscapeKey = TRUE,
      closeOnClickOutside = TRUE
    )
  })

  logout_init <- reactive({
    if (req(input$exit_confirm)) TRUE
  })

  # рандомизировать нового пациента
  newPatientInfoServer(auth)

  # обновить БД
  patientsDB_raw <- eventReactive(input$get_patientsDB, {
    get_db(auth)
  })

  # отрендерить таблицу
  patientsDBServer('patientsDB', patientsDB_raw, auth)

  # статистика
  statServer(auth)
}

server <- function(input, output, session) {
  # загрузить таблицу пользователей
  user_base <- dbReadTable(
    conn = pool,
    name = db_table_cred
  )

  # авторизация в приложение
  auth <- shinyauthr::loginServer(
    id = "login",
    data = user_base,
    user_col = "login",
    pwd_col = "password",
    sodium_hashed = TRUE,
    reload_on_logout = TRUE,
    log_out = reactive(logout_init())
  )

  # перейти на вкладку авторизации по нажатию кнопки
  observeEvent(input$login_btn, {
    nav_select(
      id = 'main_bar',
      selected = 'auth'
    )
  })

  observe({
    is_auth <- req(auth()$user_auth)
    is_admin <- auth()$info$role == 'admin'

    toggle(
      id = 'exit_btn',
      condition = is_auth
    )

    toggle(
      id = 'login_btn',
      condition = !is_auth
    )

    nav_insert(
      id = "main_bar",
      nav = panel_randomize_patient,
      target = "about",
      select = TRUE
    )

    nav_insert(
      id = "main_bar",
      nav = panel_patients_db,
      target = "randomize_patient"
    )

    if (is_admin) {
      nav_insert(
        id = "main_bar",
        nav = panel_stat,
        target = "patients_db"
      )
    }
  })

  # выход из приложения
  observeEvent(input$exit_btn, {
    ask_confirmation(
      inputId = "exit_confirm",
      title = "Выйти из приложения?",
      btn_labels = c('Отмена', "Выйти"),
      allowEscapeKey = TRUE,
      closeOnClickOutside = TRUE
    )
  })

  logout_init <- reactive({
    if (req(input$exit_confirm)) TRUE
  })

  # рандомизировать нового пациента
  newPatientInfoServer(auth)

  # обновить БД
  patientsDB_raw <- eventReactive(input$get_patientsDB, {
    get_db(auth)
  })

  # отрендерить таблицу
  patientsDBServer('patientsDB', patientsDB_raw, auth)

  # статистика
  statServer(auth)
}
