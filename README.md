# cstidy <a href="https://niphr.github.io/cstidy/"><img src="man/figures/logo.png" align="right" width="120" /></a>

[![CRAN status](https://www.r-pkg.org/badges/version/cstidy)](https://cran.r-project.org/package=cstidy)
[![CRAN downloads](https://cranlogs.r-pkg.org/badges/cstidy)](https://cran.r-project.org/package=cstidy)

## Overview

[cstidy](https://niphr.github.io/cstidy/) puts aggregated disease-surveillance
data into one standard panel format, and derives the time and geography columns
that format needs.

You give it a table of counts that already has a time column (for example
`isoyearweek`) and a location column (`location_code`). It returns the same
table with a standard set of columns filled in: `isoyear`, `isoweek`, `season`,
`seasonweek`, `date`, `granularity_time` and `granularity_geo`. It also returns
a class that keeps those columns consistent when you edit the data afterwards.

cstidy does **not** aggregate individual-level records into counts. Aggregate
first, then hand the result to cstidy.

## Who this is for

cstidy is written and used by **Core Surveillance**, a team at the Norwegian
Institute of Public Health (NIPH; in Norwegian, Folkehelseinstituttet, FHI). It
is one of a family of R packages that share this data format: `cstime` for time
conversions, `csdata` for Norwegian geography, `csalert` for outbreak detection,
`csstyle` for figures.

That is where the names come from. The `cs` prefix on every package is **C**ore
**S**urveillance. The format class `csfmt_rts_data_v3` reads as **c**ore
**s**urveillance **f**or**m**a**t**, **r**eal-**t**ime **s**urveillance data,
version 3.

The format follows NIPH conventions, and the clearest example is the
surveillance season. A season runs from **ISO week 35 to ISO week 34** of the
following year, which is the NIPH standard for respiratory-disease surveillance.
Geography codes come from `csdata` and are Norwegian. You can use cstidy with
data from elsewhere, but you will be adopting NIPH conventions when you do.

## Installation

```r
install.packages(
  "cstidy",
  repos = c("https://niphr.r-universe.dev", "https://cloud.r-project.org")
)
```

The r-universe has the current version. The version on CRAN can be older.

## Quick start

```r
library(data.table)

d <- data.table(
  isoyearweek = c("2020-34", "2020-35"),
  location_code = "nation_nor",
  deaths_n = c(1L, 2L)
)

# Changes d in place
cstidy::set_csfmt_rts_data_v3(d)
d[, .(isoyearweek, season, granularity_geo, deaths_n)]
```

Week 34 is the last week of season 2019/2020, and week 35 is the first week of
season 2020/2021.

## Which function do I want?

| To | Use |
|---|---|
| Convert a data.table in place to the current format | `set_csfmt_rts_data_v3()` |
| Get a converted copy | `csfmt_rts_data_v3()` |
| List the time series in the data | `unique_time_series()` |
| Go back to a plain data.table | `remove_class_csfmt_rts_data()` |
| Make a small dataset to try things on | `generate_test_data()` |
| Add rows up to a later week (v1 and v2 only) | `expand_time_to()` |
| Plot which values are missing in a column (v2 only) | `identify_data_structure()` |

The v1 and v2 formats are deprecated. Use v3 in new work.

## Documentation

- [Introduction](https://niphr.github.io/cstidy/articles/cstidy.html): the three formats, and how v3 differs from v2.
- [Reference](https://niphr.github.io/cstidy/reference/index.html): every function.
