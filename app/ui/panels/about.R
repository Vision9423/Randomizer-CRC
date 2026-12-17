# app/ui/panels/about[panel_about],

box::use(
  bsl = bslib,
  sh = shiny,
)

# о приложении
#' @export
panel_about <- bsl$nav_panel(
  title = 'О приложении',
  value = 'about',
  
  sh$div(class = "container my-5",
      sh$includeMarkdown('www/about.md')
  )
  
)
