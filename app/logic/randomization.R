box::use(
  DBI[dbAppendTable, dbGetQuery],
  dplyr[bind_rows, collect, if_else, mutate, select, tbl],
  Minirand[Minirand],
  pool[poolWithTransaction],
)

#' @export
choose_treatment <- function(history, patient_data) {
  if (nrow(history) == 0) {
    return(sample(
      x = 0:1,
      size = 1,
      replace = TRUE,
      prob = c(0.5, 0.5)
    ))
  }

  history_df <- history |>
    select(
      mts_interval,
      center,
      mutation,
      mts_localization,
      act_after_oper,
      fong_cat,
      treatment
    )
  result <- history_df$treatment
  history_cov <- select(history_df, -treatment) |>
    select(
      mts_interval,
      center,
      mutation,
      mts_localization,
      act_after_oper,
      fong_cat
    )

  new_cov <- patient_data |>
    mutate(fong_cat = if_else(fong < 3, 0, 1)) |>
    select(
      mts_interval,
      center,
      mutation,
      mts_localization,
      act_after_oper,
      fong_cat
    )

  covmat <- bind_rows(history_cov, new_cov)

  Minirand(
    covmat = covmat,
    j = nrow(covmat),
    covwt = rep(x = 1 / 6, times = 6),
    ratio = c(1, 1),
    ntrt = 2,
    trtseq = c(0, 1),
    method = "Range",
    result = result,
    p = 0.9
  )
}

#' @export
randomize_patient <- function(db, patient_data) {
  treatment <- NULL

  poolWithTransaction(db$pool, function(conn) {
    dbGetQuery(
      conn,
      "SELECT pg_advisory_xact_lock(hashtext('patient_randomization')::bigint)"
    )

    history <- tbl(conn, db$ids$patients) |>
      select(
        mts_interval,
        fong,
        center,
        mutation,
        mts_localization,
        act_after_oper,
        treatment
      ) |>
      collect() |>
      mutate(fong_cat = if_else(fong < 3, 0, 1)) |>
      select(-fong)

    treatment <<- choose_treatment(history, patient_data)

    new_patient_full <- mutate(patient_data, treatment = treatment)
    dbAppendTable(conn, db$ids$patients, new_patient_full)
  })

  treatment
}
