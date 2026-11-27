# Internal helpers shared by the csfmt_rts_data_v1 and csfmt_rts_data_v2
# methods. Each one holds a block that the `[` and heal() methods ran inline.

# Smart-assignment for a time variable in `x[, lhs := rhs]`.
#
# `call` is the `[` call and `i` is the index of its `:=` element. The call
# gets an extra `x_modified_timevar_97531` column when exactly one time
# variable is on the left-hand side. `heal_time_name` is the name of the
# heal_time function of the format, for example
# "heal_time_csfmt_rts_data_v1". `time_examples` maps each time variable that
# triggers healing to an example value of that variable.
smart_assign_time <- function(
  call,
  i,
  x_names,
  heal_time_name,
  time_examples
) {
  modified_call <- orig_call <- call
  healing_calls <- list()
  heal_time <- get(heal_time_name, mode = "function")

  lhs <- unlist(lapply(orig_call[[i]][[2]], function(x) {
    return(deparse(x))
  }))
  time_vars <- names(time_examples)
  time_vars_with_quotes <- c(time_vars, paste0("\"", time_vars, "\""))
  time_var_modified_index <- which(lhs %in% time_vars_with_quotes)

  if (length(time_var_modified_index) > 1) {
    warning(
      "Multiple time variables specified. Smart-assignment disabled.",
      call. = FALSE
    )
  } else if (length(time_var_modified_index) == 1) {
    modified_time <- TRUE
    # one date thing is modified
    # find out which type
    time_var_modified <- stringr::str_replace_all(
      lhs[time_var_modified_index],
      "\"",
      ""
    )

    if (length(lhs) == 1) {
      # only one thing on the left
      # need to turn this call into a "multiple assignment" call
      modified_call[[i]][[2]] <- substitute(
        c(x, "x_modified_timevar_97531"),
        list(x = deparse(orig_call[[i]][[2]]))
      )
      modified_call[[i]][[3]] <- substitute(
        .(x, y),
        list(x = orig_call[[i]][[3]], y = time_var_modified)
      )
    } else {
      # multiple things on the left
      # just need to add x_modified_timevar_97531 to the right most of the multiple assignments
      modified_call[[i]][[2]][[length(lhs) + 1]] <- "x_modified_timevar_97531"
      modified_call[[i]][[3]][[length(lhs) + 1]] <- time_var_modified
    }

    if (time_var_modified %in% time_vars) {
      healing_options <- names(heal_time(
        time_examples[[time_var_modified]],
        x_names,
        granularity_time = time_var_modified
      ))
      healing_function <- glue::glue(
        'cstidy::{heal_time_name}({time_var_modified}, c("{paste0(healing_options, collapse="\\",\\"")}"), granularity_time=\"{time_var_modified}\")'
      )
    } else {
      healing_options <- NULL
      healing_function <- NULL
    }

    if (!is.null(healing_options)) {
      healing_calls[[length(healing_calls) + 1]] <- glue::glue(
        '{orig_call[[2]]}[!is.na(x_modified_timevar_97531),
          c("{paste0(healing_options, collapse="\\",\\"")}")
          :=
          {healing_function}
          ]'
      )
    }

    healing_calls[[length(healing_calls) + 1]] <- glue::glue(
      "{orig_call[[2]]}[, x_modified_timevar_97531 := NULL]"
    )
  }

  return(list(modified_call = modified_call, healing_calls = healing_calls))
}

# Smart-assignment for a geo variable in `x[, lhs := rhs]`.
#
# The same contract as smart_assign_time(). The call gets an extra
# `x_modified_geovar_97531` column when exactly one geo variable is on the
# left-hand side.
smart_assign_geo <- function(call, i, x_names) {
  modified_call <- orig_call <- call
  healing_calls <- list()

  lhs <- unlist(lapply(orig_call[[i]][[2]], function(x) {
    return(deparse(x))
  }))
  geo_vars <- c("granularity_geo", "location_code", "country_iso3")
  geo_vars_with_quotes <- c(geo_vars, paste0("\"", geo_vars, "\""))
  geo_var_modified_index <- which(lhs %in% geo_vars_with_quotes)

  if (length(geo_var_modified_index) > 1) {
    warning(
      "Multiple geo variables specified. Smart-assignment disabled.",
      call. = FALSE
    )
  } else if (length(geo_var_modified_index) == 1) {
    modified_geo <- TRUE
    # one date thing is modified
    # find out which type
    geo_var_modified <- stringr::str_replace_all(
      lhs[geo_var_modified_index],
      "\"",
      ""
    )

    if (length(lhs) == 1) {
      # only one thing on the left
      # need to turn this call into a "multiple assignment" call
      modified_call[[i]][[2]] <- substitute(
        c(x, "x_modified_geovar_97531"),
        list(x = deparse(orig_call[[i]][[2]]))
      )
      modified_call[[i]][[3]] <- substitute(
        .(x, y),
        list(x = orig_call[[i]][[3]], y = geo_var_modified)
      )
    } else {
      # multiple things on the left
      # just need to add x_modified_geovar_97531 to the right most of the multiple assignments
      modified_call[[i]][[2]][[length(lhs) + 1]] <- "x_modified_geovar_97531"
      modified_call[[i]][[3]][[length(lhs) + 1]] <- geo_var_modified
    }

    if (geo_var_modified == "location_code") {
      healing_options <- list(
        "granularity_geo" = "csdata::location_code_to_granularity_geo(location_code)",
        "country_iso3" = "csdata::location_code_to_iso3(location_code)"
      )
    } else {
      healing_options <- NULL
    }

    if (!is.null(healing_options)) {
      healing_options <- healing_options[names(healing_options) %in% x_names]
      if (length(healing_options) > 0) {
        healing_calls[[length(healing_calls) + 1]] <- glue::glue(
          '{orig_call[[2]]}[!is.na(x_modified_geovar_97531),
            c("{paste0(names(healing_options), collapse="\\",\\"")}")
            :=
            .({paste0(healing_options, collapse=",")})
            ]'
        )
      }
    }

    healing_calls[[length(healing_calls) + 1]] <- glue::glue(
      "{orig_call[[2]]}[, x_modified_geovar_97531 := NULL]"
    )
  }

  return(list(modified_call = modified_call, healing_calls = healing_calls))
}

# Imputes the dependent geo and time columns of `x` from the column each one
# derives from. It is the last step of heal() for the v1 and v2 formats.
#
# `imputing_vars_geo` and `imputing_vars_time` map each source column to the
# columns that it fills. A time source only fills the rows where
# `granularity_time` names that source.
heal_impute_from <- function(x, imputing_vars_geo, imputing_vars_time) {
  for (type in c("geo", "time")) {
    if (type == "geo") {
      imputing_vars <- imputing_vars_geo
    } else if (type == "time") {
      imputing_vars <- imputing_vars_time
    } else {
      stop("", call. = FALSE)
    }

    x <- heal_impute_type(x, imputing_vars, type)
  }

  return(invisible(x))
}

# One pass of heal_impute_from(), for the `type` "geo" or "time".
heal_impute_type <- function(x, imputing_vars, type) {
  for (i in seq_along(imputing_vars)) {
    imputed_from <- names(imputing_vars)[i]
    to_be_imputed <- imputing_vars[[i]]
    to_be_imputed <- to_be_imputed[to_be_imputed %in% names(x)]

    if (type == "geo") {
      extra_restriction <- ''
    } else if (type == "time") {
      time_var_as_granularity_time <- imputed_from
      extra_restriction <- glue::glue(
        'granularity_time==\"{time_var_as_granularity_time}" &'
      )
    } else {
      stop("", call. = FALSE)
    }

    if (imputed_from %in% names(x) && length(to_be_imputed) > 0) {
      txt <- glue::glue(
        '
        x[{extra_restriction} !is.na({imputed_from}) & (is.na({paste0(to_be_imputed, collapse=")|is.na(")})), {imputed_from} := {imputed_from}]
        '
      )
      eval(parse(text = txt))
    }
  }

  return(invisible(x))
}
