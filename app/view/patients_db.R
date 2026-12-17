box::use(
  sh = shiny,
  bsl = bslib,
  dt = DT,
  shcss = shinycssloaders,
  app /
    logic /
    patients[
      load_patients,
      prepare_patients_table,
      get_ru_colnames
    ],
)

#' @export
ui <- function(id) {
  ns <- sh$NS(id)

  bsl$navset_card_tab(
    id = ns("tabs"),
    bsl$nav_item(
      sh$actionButton(
        inputId = ns("refresh"),
        label = "Обновить базу данных",
        icon = sh$icon("repeat"),
        class = "btn-info"
      )
    ),
    bsl$nav_panel(
      title = "База данных пациентов",
      sh$div(
        shcss$withSpinner(
          dt$DTOutput(
            outputId = ns("patientsDT")
          )
        ),
        style = "height:auto; overflow-y: scroll;"
      )
    )
  )
}

#' @export
server <- function(id, db, auth) {
  sh$moduleServer(id, function(input, output, session) {
    patients_raw <- sh$eventReactive(input$refresh, {
      role <- sh$req(auth()$info$role)
      load_patients(
        db,
        is_admin = identical(role, "admin"),
        center = auth()$info$center
      )
    })

    patients_shiny <- sh$reactive({
      sh$req(patients_raw())
      role <- sh$req(auth()$info$role)
      prepare_patients_table(
        patients_raw(),
        is_admin = identical(role, "admin")
      )
    })

    patients_colnames <- sh$reactive({
      get_ru_colnames(patients_shiny())
    })

    output$patientsDT <- dt$renderDT({
      df <- patients_shiny()
      dt$datatable(
        df,
        colnames = patients_colnames(),
        filter = "top",
        options = list(
          language = list(
            url = "https://cdn.datatables.net/plug-ins/9dcbecd42ad/i18n/Russian.json"
          ),
          pageLength = 10,
          columnDefs = list(
            list(
              targets = c(
                "name",
                "sex",
                "fong",
                "center",
                "mts_interval",
                "node_status",
                "mts_num",
                "mts_size",
                "cea_preop",
                "mutation",
                "mts_localization",
                "act_after_oper",
                "treatment"
              ),
              searchable = TRUE
            ),
            list(targets = "_all", searchable = FALSE)
          )
        )
      ) |>
        dt$formatDate(
          columns = "date_birth",
          method = "toLocaleDateString",
          params = list("ru-RU")
        ) |>
        dt$formatDate(
          columns = "datetime_randomization",
          method = "toLocaleString",
          params = list(
            "ru-RU",
            list(timeZone = "Europe/Moscow", hour12 = FALSE)
          )
        )
    })
  })
}
