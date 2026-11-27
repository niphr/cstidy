# Data format (csfmt_rts_data_v2)

## csfmt_rts_data_v2

This document describes the `csfmt_rts_data_v2` data format, which the
Core Surveillance team uses for real-time surveillance of infectious
diseases.

## Style

**Language**

English is the primary language for code. Norwegian abbreviations and
data source names (`msis`, `daar`, `sysvak`, `normomo`) are kept as-is.

**Capital letters**

Avoid capital letters wherever possible, including in filenames
(e.g. `data.rds` is preferred to `data.RDS`).

**snake_case or camelCase?**

Use snake_case.

**Timestamping file names**

Result files (e.g. reports) should include a creation timestamp in the
filename so the most recent version is easy to identify and Airflow
errors are easy to trace.

e.g. `Epidemiologisk_situasjonsrapport_2021-05-31_0659.docx` for a
report generated on 2021-05-31 at 06:59.

## Ordering of variables

When variable ordering matters, use the following sequence:

- time
- location
- age
- sex

e.g. A database table could be called `msis_by_time_location_age_sex` or
a filename could be called `2020_oslo_05-10_male.xlsx`

## Time

Time conversion functions are available from
[cstime](https://niphr.github.io/cstime/). Missing time values should be
coded as `NA`. Uncommon or internal-use values are indicated by
strikethrough text in the table.

[TABLE]

### Approved events

The following are approved events:

[TABLE]

## Location

Locations come from [csdata](https://niphr.github.io/csdata/). The full
list of valid location codes and types is in
[`csdata::nor_locations_names()`](https://niphr.github.io/csdata/reference/nor_locations_names.html).
Uncommon or internal-use columns are indicated by strikethrough text in
the table.

[TABLE]

## Ages

Ages are stored as character strings and must always contain 3 digits.
Age ranges join the two bounds with an underscore (e.g. `005_010`).

Use `085p` rather than `>=085` or `85+`; this ensures clean conversion
between long and wide formats.

[TABLE]

This format keeps data in a consistent sort order and produces valid
variable names when the data is pivoted to wide format.

Missing ages should be coded as `"missing"`.

## Sex

Sex is stored as a character string.

[TABLE]

Missing values should be coded as `"missing"`.

## Unified columns

Every dataset in `csfmt_rts_data_v2` format contains the 18 columns
listed below. Time conversion functions are in
[cstime](https://niphr.github.io/cstime/).

[TABLE]

### Smart assignment

`csfmt_rts_data_v2` supports smart assignment for time and geography.
When the **bold** variables below are set with `:=`, the associated
columns are automatically derived.

**location_code**:

- granularity_geo
- country_iso3

**isoyear**:

- granularity_time
- isoweek
- isoyearweek
- isoquarter
- isoyearquarter
- season
- seasonweek
- calyear
- calmonth
- calyearmonth
- date

**isoyearweek**:

- granularity_time
- isoyear
- isoweek
- isoquarter
- isoyearquarter
- season
- seasonweek
- calyear
- calmonth
- calyearmonth
- date

**date**:

- granularity_time
- isoyear
- isoweek
- isoyearweek
- isoquarter
- isoyearquarter
- season
- seasonweek
- calyear
- calmonth
- calyearmonth

## Context-specific columns

Any variable not in the [unified columns](#unified-columns) is a
context-specific column. Its name is built from two mandatory sections
(description and format) and up to five optional sections (time,
statistics, forecast, censored/status, formatted), joined by
underscores:

``` yaml
description[_time][_statistics]_format[_forecast][_censored/status][_formatted]
```

Brackets denote optional sections. In practice, most column names use
only a subset of these.

[TABLE]

### Examples

In the examples below, the description, time, statistics, format, and
censor/status sections are separated by `/` for readability.

Death and nowcasting:

- **deaths_registered/\_n**: Number of registered deaths.
- **deaths_nowcasted/\_n**: Number of registered deaths, corrected for
  registration delay (nowcasting).
- **deaths_nowcasted/\_n_forecast**: Has ‘deaths_nowcasted_n’ been
  forecasted (i.e. nowcasted)?
- **deaths_nowcasted/\_n/\_censored**: Has ‘deaths_nowcasted_n’ been
  censored?
- **deaths_nowcasted/\_n/\_status**: Status of ‘deaths_nowcasted_n’ in
  relation to ’deaths_nowcasted_baseline_credintervalobs_q\*\_n’.
- **deaths_nowcasted/\_credintervalobs_q02x5/\_n**: The 2.5th quantile
  of where we expect the real number of registered deaths (Bayesian).
- **deaths_nowcasted_baseline/\_predinterval_q02x5/\_n**: The 2.5th
  quantile of an expected new observation of nowcasted deaths
  (frequentist).
- **deaths_nowcasted_baseline/\_predinterval_q97x5/\_n**: The 97.5th
  quantile of an expected new observation of nowcasted deaths
  (frequentist).
- **deaths_nowcasted_baseline/\_credintervalobs_q02x5/\_n**: The 2.5th
  quantile of where we expect an observation of nowcasted deaths
  (Bayesian).
- **deaths_nowcasted_baseline/\_credintervalmean_q02x5/\_n**: The 2.5th
  quantile of the mean of nowcasted deaths (Bayesian).

Covid-19 case counts:

- **covid19_cases_regdate/\_n**: Number of covid-19 cases by
  registration date.
- **covid19_cases_testdate/\_n**: Number of covid-19 cases by testing
  date.
- **covid19_cases_testdate/\_sum0_13/\_n**: The sum of 14 days of cases.
  When granularity_time==‘date’, date==‘2022-01-20’, and the current
  date is ‘2022-02-07’, the value is the sum of covid19_cases_testdate_n
  between ‘2022-01-07’ and ‘2022-01-20’. Take
  granularity_time==‘isoyearweek’, isoyearweek==‘2022-03’, and a current
  date of ‘2022-02-07’ (the Monday in isoyearweek ‘2022-06’). The value
  is the sum of covid19_cases_testdate_n between ‘2022-01-10’ (the
  Monday in isoyearweek ‘2022-02’) and ‘2022-01-23’ (the Sunday in
  isoyearweek ‘2022-03’). Take granularity_time==‘isoyearweek’,
  isoyearweek==‘2022-06’, and a current date of ‘2022-02-07’ (the Monday
  in isoyearweek ‘2022-06’). The value is the sum of
  covid19_cases_testdate_n between the last day with available data and
  13 days prior. When
  granularity_time==‘event_covid19_norway_2020_02_21_to_9999_09_09’, the
  value is the sum of covid19_cases_testdate_n between the last day with
  available data and 13 days prior.
- **covid19_cases_testdate/\_sum0_999999/\_n**: The sum of all recorded
  days of cases.
- **covid19_cases_testdate/\_sum0_13/\_n**: Expected number of nowcasted
  deaths (i.e. baseline).
- **deaths_nowcasted_baseline/\_predinterval_q02x5/\_n**: The 2.5th
  quantile of an expected new observation of nowcasted deaths
  (frequentist).
- **deaths_nowcasted_baseline/\_predinterval_q97x5/\_n**: The 97.5th
  quantile of an expected new observation of nowcasted deaths
  (frequentist).
- **deaths_nowcasted_baseline/\_credintervalobs_q02x5/\_n**: The 2.5th
  quantile of where we expect an observation of nowcasted deaths
  (Bayesian).
- **deaths_nowcasted_baseline/\_credintervalmean_q02x5/\_n**: The 2.5th
  quantile of the mean of nowcasted deaths (Bayesian).

Covid-19 test events:

- **covid19_testevents/\_n**: Number of covid-19 test events (i.e. a
  person getting tested within a 7 day period).
- **covid19_testevents_pos/\_pr1**: Proportion (0-1) of covid-19 test
  events that were positive.
- **covid19_testevents_pos/\_pr100**: Percentage (0-100) of covid-19
  test events that were positive.
- **covid19_testevents_pos/\_sum0_13/\_pr100**: Percentage (0-100) of
  covid-19 test events that were positive over the last 14 days.
- **covid19_testevents_pos/\_daymean0_13/\_pr100**: For each of the last
  14 days, calculate the percentage (0-100) of covid-19 test events that
  were positive. Then take the mean of these 14 values.
- **covid19_testevents_pos/\_isoweekmean0_13/\_pr100**: For each of the
  last two 7-day periods (0-6 days, 7-13 days), calculate the percentage
  (0-100) of covid-19 test events that were positive. Then take the mean
  of these 2 values.

Vaccination:

- **covid19_vax_administered_dose_1/\_n**: Number of people who received
  their first dose during this day/isoweek/event. The corresponding age
  is permanently fixed (a person who received their first dose when 21,
  will always have received their first dose when 21).
- **covid19_vax_coverage_dose_1/\_n**: Number of people who (on the last
  day of the day/isoweek/event) have received 1 dose of vaccine. The
  corresponding age is fixed at the last day of the day/isoweek/event.

## In action

The examples below show smart assignment, collapsing, and class removal
on a small test dataset.

``` r
d <- cstidy::generate_test_data()[1:5]
cstidy::set_csfmt_rts_data_v2(d)

# Looking at the dataset
d[]
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:      isoyearweek          county          nor  county_nor42     NA   <NA>
#> 2:      isoyearweek          county          nor  county_nor32     NA   <NA>
#> 3:      isoyearweek          county          nor  county_nor33     NA   <NA>
#> 4:      isoyearweek          county          nor  county_nor56     NA   <NA>
#> 5:      isoyearweek          county          nor  county_nor34     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter    season
#>    <char>   <int>   <int>      <char>      <int>         <char>    <char>
#> 1:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 2:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 3:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 4:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 5:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#>    seasonweek calyear calmonth calyearmonth       date deaths_n
#>         <num>   <int>    <int>       <char>     <Date>    <int>
#> 1:         21      NA       NA         <NA> 2022-01-23        8
#> 2:         21      NA       NA         <NA> 2022-01-23        4
#> 3:         21      NA       NA         <NA> 2022-01-23        3
#> 4:         21      NA       NA         <NA> 2022-01-23        6
#> 5:         21      NA       NA         <NA> 2022-01-23        2

# Smart assignment of time columns (note how granularity_time, isoyear, isoyearweek, date all change)
d[1, isoyearweek := "2021-01"]
d
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:      isoyearweek          county          nor  county_nor42     NA   <NA>
#> 2:      isoyearweek          county          nor  county_nor32     NA   <NA>
#> 3:      isoyearweek          county          nor  county_nor33     NA   <NA>
#> 4:      isoyearweek          county          nor  county_nor56     NA   <NA>
#> 5:      isoyearweek          county          nor  county_nor34     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter    season
#>    <char>   <int>   <int>      <char>      <int>         <char>    <char>
#> 1:   <NA>    2021       1     2021-01          1        2021-Q1 2020/2021
#> 2:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 3:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 4:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 5:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#>    seasonweek calyear calmonth calyearmonth       date deaths_n
#>         <num>   <int>    <int>       <char>     <Date>    <int>
#> 1:         19      NA       NA         <NA> 2021-01-10        8
#> 2:         21      NA       NA         <NA> 2022-01-23        4
#> 3:         21      NA       NA         <NA> 2022-01-23        3
#> 4:         21      NA       NA         <NA> 2022-01-23        6
#> 5:         21      NA       NA         <NA> 2022-01-23        2

# Smart assignment of time columns (note how granularity_time, isoyear, isoyearweek, date all change)
d[2, isoyear := 2019]
d
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:      isoyearweek          county          nor  county_nor42     NA   <NA>
#> 2:          isoyear          county          nor  county_nor32     NA   <NA>
#> 3:      isoyearweek          county          nor  county_nor33     NA   <NA>
#> 4:      isoyearweek          county          nor  county_nor56     NA   <NA>
#> 5:      isoyearweek          county          nor  county_nor34     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter    season
#>    <char>   <int>   <int>      <char>      <int>         <char>    <char>
#> 1:   <NA>    2021       1     2021-01          1        2021-Q1 2020/2021
#> 2:   <NA>    2019      52     2019-52          1        2022-Q1      <NA>
#> 3:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 4:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 5:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#>    seasonweek calyear calmonth calyearmonth       date deaths_n
#>         <num>   <int>    <int>       <char>     <Date>    <int>
#> 1:         19      NA       NA         <NA> 2021-01-10        8
#> 2:         NA      NA       NA         <NA> 2019-12-29        4
#> 3:         21      NA       NA         <NA> 2022-01-23        3
#> 4:         21      NA       NA         <NA> 2022-01-23        6
#> 5:         21      NA       NA         <NA> 2022-01-23        2

# Smart assignment of time columns (note how granularity_time, isoyear, isoyearweek, date all change)
d[4:5, date := as.Date("2020-01-01")]
d
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:      isoyearweek          county          nor  county_nor42     NA   <NA>
#> 2:          isoyear          county          nor  county_nor32     NA   <NA>
#> 3:      isoyearweek          county          nor  county_nor33     NA   <NA>
#> 4:             date          county          nor  county_nor56     NA   <NA>
#> 5:             date          county          nor  county_nor34     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter    season
#>    <char>   <int>   <int>      <char>      <int>         <char>    <char>
#> 1:   <NA>    2021       1     2021-01          1        2021-Q1 2020/2021
#> 2:   <NA>    2019      52     2019-52          1        2022-Q1      <NA>
#> 3:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 4:   <NA>    2020       1     2020-01          1        2020-Q1 2019/2020
#> 5:   <NA>    2020       1     2020-01          1        2020-Q1 2019/2020
#>    seasonweek calyear calmonth calyearmonth       date deaths_n
#>         <num>   <int>    <int>       <char>     <Date>    <int>
#> 1:         19      NA       NA         <NA> 2021-01-10        8
#> 2:         NA      NA       NA         <NA> 2019-12-29        4
#> 3:         21      NA       NA         <NA> 2022-01-23        3
#> 4:         19    2020        1     2020-M01 2020-01-01        6
#> 5:         19    2020        1     2020-M01 2020-01-01        2

# Smart assignment fails when multiple time columns are set
d[1, c("isoyear", "isoyearweek") := .(2021, "2021-01")]
#> Warning: Multiple time variables specified. Smart-assignment disabled.
d
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:      isoyearweek          county          nor  county_nor42     NA   <NA>
#> 2:          isoyear          county          nor  county_nor32     NA   <NA>
#> 3:      isoyearweek          county          nor  county_nor33     NA   <NA>
#> 4:             date          county          nor  county_nor56     NA   <NA>
#> 5:             date          county          nor  county_nor34     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter    season
#>    <char>   <int>   <int>      <char>      <int>         <char>    <char>
#> 1:   <NA>    2021       1     2021-01          1        2021-Q1 2020/2021
#> 2:   <NA>    2019      52     2019-52          1        2022-Q1      <NA>
#> 3:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 4:   <NA>    2020       1     2020-01          1        2020-Q1 2019/2020
#> 5:   <NA>    2020       1     2020-01          1        2020-Q1 2019/2020
#>    seasonweek calyear calmonth calyearmonth       date deaths_n
#>         <num>   <int>    <int>       <char>     <Date>    <int>
#> 1:         19      NA       NA         <NA> 2021-01-10        8
#> 2:         NA      NA       NA         <NA> 2019-12-29        4
#> 3:         21      NA       NA         <NA> 2022-01-23        3
#> 4:         19    2020        1     2020-M01 2020-01-01        6
#> 5:         19    2020        1     2020-M01 2020-01-01        2

# Smart assignment of geo columns
d[1, c("location_code") := .("norge")]
d
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:      isoyearweek          nation          nor         norge     NA   <NA>
#> 2:          isoyear          county          nor  county_nor32     NA   <NA>
#> 3:      isoyearweek          county          nor  county_nor33     NA   <NA>
#> 4:             date          county          nor  county_nor56     NA   <NA>
#> 5:             date          county          nor  county_nor34     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter    season
#>    <char>   <int>   <int>      <char>      <int>         <char>    <char>
#> 1:   <NA>    2021       1     2021-01          1        2021-Q1 2020/2021
#> 2:   <NA>    2019      52     2019-52          1        2022-Q1      <NA>
#> 3:   <NA>    2022       3     2022-03          1        2022-Q1 2021/2022
#> 4:   <NA>    2020       1     2020-01          1        2020-Q1 2019/2020
#> 5:   <NA>    2020       1     2020-01          1        2020-Q1 2019/2020
#>    seasonweek calyear calmonth calyearmonth       date deaths_n
#>         <num>   <int>    <int>       <char>     <Date>    <int>
#> 1:         19      NA       NA         <NA> 2021-01-10        8
#> 2:         NA      NA       NA         <NA> 2019-12-29        4
#> 3:         21      NA       NA         <NA> 2022-01-23        3
#> 4:         19    2020        1     2020-M01 2020-01-01        6
#> 5:         19    2020        1     2020-M01 2020-01-01        2

# Collapsing down to different levels, and healing the dataset
# (so that it can be worked on further with regards to real time surveillance)
d[, .(deaths_n = sum(deaths_n), location_code = "norge"), keyby = .(granularity_time)] |>
  cstidy::set_csfmt_rts_data_v2(create_unified_columns = TRUE) |>
  print()
#>    granularity_time granularity_geo country_iso3 location_code border    age
#>              <char>          <char>       <char>        <char>  <int> <char>
#> 1:             date          nation          nor         norge     NA   <NA>
#> 2:          isoyear          nation          nor         norge     NA   <NA>
#> 3:      isoyearweek          nation          nor         norge     NA   <NA>
#>       sex isoyear isoweek isoyearweek isoquarter isoyearquarter season
#>    <char>   <int>   <int>      <char>      <int>         <char> <char>
#> 1:   <NA>      NA      NA        <NA>         NA           <NA>   <NA>
#> 2:   <NA>      NA      NA        <NA>         NA           <NA>   <NA>
#> 3:   <NA>      NA      NA        <NA>         NA           <NA>   <NA>
#>    seasonweek calyear calmonth calyearmonth   date deaths_n
#>         <num>   <int>    <int>       <char> <Date>    <int>
#> 1:         NA      NA       NA         <NA>   <NA>        8
#> 2:         NA      NA       NA         <NA>   <NA>        4
#> 3:         NA      NA       NA         <NA>   <NA>       11

# Collapsing down to different levels, without healing the dataset and without
# removing the class csfmt_rts_data_v2 (this is uncommon)
d[, .(deaths_n = sum(deaths_n), location_code = "norge"), keyby = .(granularity_time)] |>
  print()
#> Key: <granularity_time>
#>    granularity_time deaths_n location_code
#>              <char>    <int>        <char>
#> 1:             date        8         norge
#> 2:          isoyear        4         norge
#> 3:      isoyearweek       11         norge

# Collapsing to different levels, and removing the class csfmt_rts_data_v2 because
# it is going to be used in new output/analyses
d[, .(deaths_n = sum(deaths_n), location_code = "norge"), keyby = .(granularity_time)] |>
  cstidy::remove_class_csfmt_rts_data() |>
  print()
#> Key: <granularity_time>
#>    granularity_time deaths_n location_code
#>              <char>    <int>        <char>
#> 1:             date        8         norge
#> 2:          isoyear        4         norge
#> 3:      isoyearweek       11         norge
```

## Expand time to

[`cstidy::expand_time_to()`](https://niphr.github.io/cstidy/reference/expand_time_to.md)
adds rows to extend a dataset up to a given future time point.

``` r
cstidy::generate_test_data() |>
  cstidy::set_csfmt_rts_data_v2() |>
  dplyr::filter(location_code == "county03") |>
  cstidy::expand_time_to(max_isoyearweek = "2022-08") |>
  print()
#> Null data.table (0 rows and 0 cols)
```

## Time series

[`cstidy::unique_time_series()`](https://niphr.github.io/cstidy/reference/unique_time_series.md)
counts the distinct time series in a dataset.

``` r
cstidy::generate_test_data() |>
  cstidy::set_csfmt_rts_data_v2() |>
  cstidy::unique_time_series()
```

## Summary

[`summary()`](https://rdrr.io/r/base/summary.html) gives a concise
overview of the data structure.

``` r
cstidy::generate_test_data() |>
  cstidy::set_csfmt_rts_data_v2() |>
  summary()
#> 
#> granularity_time
#> ✅ No errors
#> 
#> granularity_geo
#> ✅ No errors
#> 
#> country_iso3
#> ✅ No errors
#> 
#> location_code
#> ✅ No errors
#> 
#> border
#> ❌ Errors:
#> - NA exists (not allowed)
#> 
#> age
#> ✅ No errors
#> 
#> sex
#> ✅ No errors
#> 
#> isoyear
#> ✅ No errors
#> 
#> isoweek
#> ✅ No errors
#> 
#> isoyearweek
#> ✅ No errors
#> 
#> isoquarter
#> ✅ No errors
#> 
#> isoyearquarter
#> ✅ No errors
#> 
#> season
#> ✅ No errors
#> 
#> seasonweek
#> ✅ No errors
#> 
#> calyear
#> ✅ No errors
#> 
#> calmonth
#> ✅ No errors
#> 
#> calyearmonth
#> ✅ No errors
#> 
#> date
#> ✅ No errors
#> granularity_time (character):
#>  - isoyearweek (n = 45)
#> granularity_geo (character):
#>  - county (n = 45)
#> country_iso3 (character):
#>  - nor (n = 45)
#> location_code (character)
#> border (integer):
#>  - <NA> (n = 45)
#> age (character):
#>  - <NA>    (n = 15)
#>  - 000_005 (n = 15)
#>  - total   (n = 15)
#> sex (character):
#>  - <NA>  (n = 15)
#>  - total (n = 30)
#> isoyear (integer):
#>  - 2022 (n = 45)
#> isoweek (integer)
#> isoyearweek (character)
#> isoquarter (integer)
#> isoyearquarter (character)
#> season (character):
#>  - 2021/2022 (n = 45)
#> seasonweek (numeric)
#> calyear (integer)
#> calmonth (integer)
#> calyearmonth (character)
#> date (Date)
#> deaths_n (integer)
```

## Identifying the data structure of one column

[`cstidy::identify_data_structure()`](https://niphr.github.io/cstidy/reference/identify_data_structure.md)
inspects a single column and returns a plottable object.

``` r
cstidy::generate_test_data() |>
  cstidy::set_csfmt_rts_data_v2() |>
  cstidy::identify_data_structure("deaths_n") |>
  plot()
```

![](csfmt_rts_data_v2_files/figure-html/unnamed-chunk-14-1.png)

## Reference (Location)

The table below lists all valid `location_code` and
`location_name_description_nb` values — the two most commonly used
location identifiers. The full dataset is available in
[`csdata::nor_locations_names()`](https://niphr.github.io/csdata/reference/nor_locations_names.html).

[TABLE]
