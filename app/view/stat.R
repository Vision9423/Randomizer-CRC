box::use(
  sh = shiny,
  bsl = bslib,
  bsi = bsicons,
  shcss = shinycssloaders,
  plotly,
  gt,
  app / logic / patients[load_patients],
  app /
    logic /
    stats[
      prepare_stats_data,
      build_treatment_table,
      build_center_table,
      plot_treatment_pie,
      plot_center_pie
    ],
)

#' @export
ui <- function(id) {
  ns <- sh$NS(id)

  bsl$navset_card_tab(
    id = ns("navset_stat"),
    bsl$nav_item(
      sh$actionButton(
        ns("get_stat"),
        "Обновить статистику",
        icon = sh$icon("repeat"),
        class = "btn-info"
      )
    ),
    bsl$nav_panel(
      title = "Общая информация",
      value = "common_stat",
      shcss$withSpinner(
        sh$uiOutput(ns("patients_num"))
      )
    ),
    bsl$nav_panel(
      title = "Статистика по группе",
      value = "stat_by_treatment",
      bsl$card(
        bsl$card_header(
          class = "bg-dark",
          sh$h4("Статистика по группе лечения")
        ),
        bsl$card_body(
          shcss$withSpinner(
            gt$gt_output(ns("stat_by_treatment"))
          )
        )
      )
    ),
    bsl$nav_panel(
      title = "Статистика по центру",
      value = "stat_by_center",
      bsl$card(
        bsl$card_header(
          class = "bg-dark",
          sh$h4("Статистика по клиническому центру")
        ),
        bsl$card_body(
          shcss$withSpinner(
            gt$gt_output(ns("stat_by_center"))
          )
        )
      )
    )
  )
}

#' @export
server <- function(id, db, auth) {
  sh$moduleServer(id, function(input, output, session) {
    ns <- session$ns

    patients_db_raw <- sh$eventReactive(input$get_stat, {
      sh$req(identical(auth()$info$role, "admin"))
      load_patients(db, is_admin = TRUE, center = auth()$info$center)
    })

    patients_num <- sh$reactive({
      nrow(patients_db_raw())
    })

    patients_df <- sh$reactive({
      sh$req(patients_num() > 0)
      prepare_stats_data(patients_db_raw())
    })

    output$patients_num <- sh$renderUI({
      sh$req(patients_num() > 0)
      sh$tagList(
        bsl$value_box(
          title = "Пациентов рандомизировано",
          value = patients_num(),
          showcase = bsi$bs_icon("people")
        ),
        bsl$layout_column_wrap(
          width = 1 / 2,
          bsl$card(
            bsl$card_header(
              sh$h4("Группа")
            ),
            bsl$card_body(
              plotly$plotlyOutput(ns("pie_treatment"))
            )
          ),
          bsl$card(
            bsl$card_header(
              sh$h4("Клинический центр")
            ),
            bsl$card_body(
              plotly$plotlyOutput(ns("pie_center"))
            )
          )
        )
      )
    })

    output$pie_treatment <- plotly$renderPlotly({
      sh$req(patients_num() > 0)
      plot_treatment_pie(patients_df())
    })

    output$pie_center <- plotly$renderPlotly({
      sh$req(patients_num() > 0)
      plot_center_pie(patients_df())
    })

    output$stat_by_treatment <- gt$render_gt({
      sh$req(patients_num() > 0)
      build_treatment_table(patients_df())
    })

    output$stat_by_center <- gt$render_gt({
      sh$req(patients_num() > 0)
      build_center_table(patients_df())
    })
  })
}
