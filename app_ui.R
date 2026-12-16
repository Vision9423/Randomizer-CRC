box::use(
  bsl = bslib,
)

box::use(
  R/ui/panels/about[panel_about],
  R/ui/ui_settings[ui_settings],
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
