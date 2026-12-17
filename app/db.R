# db = app/db,
# app/db[connect_db],

box::use(
  DBI[Id],
  dplyr[tbl],
  pool[dbPool, poolClose],
  RPostgres[Postgres],
  shiny[onStop],
)

#' @export
connect_db <- function() {
  pool <- dbPool(
    drv = Postgres(),
    host = Sys.getenv("PGHOST"),
    port = as.integer(Sys.getenv("PGPORT", "5432")),
    dbname = Sys.getenv("PGDATABASE"),
    user = Sys.getenv("PGUSER"),
    password = Sys.getenv("PGPASSWORD"),
    maxSize = 10
  )

  list(
    pool = pool,
    tables = list(
      patients = pool |>
        tbl(
          Id(
            Sys.getenv("PGSHEMA"),
            Sys.getenv("PGTABLE_PATIENTS")
          )
        ),

      credentials = pool |>
        tbl(
          Id(
            Sys.getenv("PGSHEMA"),
            Sys.getenv("PGTABLE_CRED")
          )
        )
    )
  )
}

#' @export
close_pool_on_exit <- function(pool) {
  onStop(
    fun = \() poolClose(pool),
    session = NULL
  )
}
