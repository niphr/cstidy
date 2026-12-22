# The loops over the time series stopped at the first series that already
# reached the end, so the series after it were not expanded. Fixed in
# 2026.12.23.

# County 03 has every time in `all`. County 11 has the first one only.
uneven <- function(granularity_time, all, set) {
  d <- data.table::data.table(
    granularity_time = granularity_time,
    granularity_geo = "county",
    country_iso3 = "nor",
    location_code = c(rep("county_nor03", length(all)), "county_nor11"),
    border = 2020,
    age = "total",
    sex = "total",
    time = c(all, all[1]),
    deaths_n = 1L
  )
  data.table::setnames(d, "time", granularity_time)
  set(d)
  return(d)
}

for (version in c("v1", "v2")) {
  set <- getExportedValue("cstidy", paste0("set_csfmt_rts_data_", version))
  counts <- function(d) {
    return(as.vector(table(d$location_code)))
  }

  test_that(paste(version, "expands a series after a complete one"), {
    d <- uneven("isoyearweek", c("2022-01", "2022-02", "2022-03"), set)
    r <- cstidy::expand_time_to(d, max_isoyearweek = "2022-03")
    expect_equal(counts(r), c(3L, 3L))
    expect_equal(
      sort(r$isoyearweek[r$location_code == "county_nor11"]),
      c("2022-01", "2022-02", "2022-03")
    )

    d <- uneven("date", as.Date("2022-01-03") + 0:2, set)
    r <- cstidy::expand_time_to(d, max_date = "2022-01-05")
    expect_equal(counts(r), c(3L, 3L))

    d <- uneven("isoyear", 2020:2022, set)
    r <- cstidy::expand_time_to(d, max_isoyear = 2022)
    expect_equal(counts(r), c(3L, 3L))
  })
}
