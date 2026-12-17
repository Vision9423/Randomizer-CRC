options(box.path = getwd())

box::use(
  sh = shiny,
  pool[poolClose],
  app / logic / db[connect_db],
  app / main[ui, server],
)

options(
  spinner.type = 6
)

db <- connect_db()

sh$onStop(function() poolClose(db$pool))

sh$shinyApp(ui = ui, server = server(db))
