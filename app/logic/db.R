box::use(
  DBI[Id],
  dplyr[tbl, collect],
  pool[dbPool],
  RPostgres[Postgres],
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

  patients_id <- Id(
    Sys.getenv("PGSHEMA"),
    Sys.getenv("PGTABLE_PATIENTS")
  )
  credentials_id <- Id(
    Sys.getenv("PGSHEMA"),
    Sys.getenv("PGTABLE_CRED")
  )

  list(
    pool = pool,
    ids = list(
      patients = patients_id,
      credentials = credentials_id
    ),
    tables = list(
      patients = tbl(pool, patients_id),
      credentials = tbl(pool, credentials_id)
    )
  )
}

#' @export
get_credentials <- function(db) {
  collect(db$tables$credentials)
}
