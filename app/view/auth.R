box::use(
  sh = shiny,
  bsl = bslib,
  shjs = shinyjs,
  sa = shinyauthr,
)

# авторизация
#' @export
panel_auth_hidden <- bsl$nav_panel_hidden(
  value = "auth",
  sa$loginUI(
    id = "login",
    title = "Авторизация",
    user_title = "Логин",
    pass_title = "Пароль",
    login_title = "Войти",
    error_message = "Неверный логин или пароль!"
  )
)

#' @export
panel_login_buttons <- bsl$nav_item(
  sh$div(
    sh$actionButton(
      "login_btn",
      "Войти",
      icon = sh$icon("right-to-bracket"),
      class = "btn-success"
    ),
    shjs$hidden(
      sh$actionButton(
        "exit_btn",
        "Выйти",
        icon = sh$icon("right-from-bracket"),
        class = "btn-danger"
      )
    )
  )
)
