# library(tidyverse, warn.conflicts = FALSE)
# library(plotly)
# library(labelled)
# library(gt)
# library(gtsummary)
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

box::use(
  app / db[connect_db, close_pool_on_exit],
)

options(
  spinner.type = 6
)

db <- connect_db()

db$pool |> 
  close_pool_on_exit()

sh$shinyApp(ui = ui, server = server)
