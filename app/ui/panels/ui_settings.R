# app/ui/panels/ui_settings[ui_settings],

box::use(
  sh = shiny,
  shf = shinyFeedback,
  shjs = shinyjs,
)

#' @export
ui_settings <- sh$tagList(
  
  # предупреждения о незаполненных полях
  shf$useShinyFeedback(),
  
  # использовать shinyjs
  shjs$useShinyjs()
)
