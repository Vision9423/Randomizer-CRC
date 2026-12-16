# library(tidyverse, warn.conflicts = FALSE)
# library(plotly)
# library(labelled)
# library(gt)
# library(gtsummary)
# library(DBI)
# library(RMariaDB)
# library(pool)
# library(DT)
# library(shinymanager)
# library(shinybusy)
# library(shinycssloaders)
# library(shinyWidgets)
# library(bsicons)
# library(Minirand)

box::use(
  sh = shiny,
)

options(
  spinner.type = 6
)

sh$shinyApp(ui = ui, server = server)
