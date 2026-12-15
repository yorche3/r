# Casos de la tabla de 08_Efficient_Sort para los cuatro algoritmos (mismo contrato).
# Adecuación: R es value-semantic; "identidad" de quick/heap se sustituye por
# comprobar que la entrada del llamador no cambia (copy-on-modify).

sorting_cases <- list(
  list(name = "unordered", input = c(12, 11, 13, 5, 6, 7), output = c(5, 6, 7, 11, 12, 13)),
  list(name = "duplicates", input = c(4, 10, 3, 5, 1, 4), output = c(1, 3, 4, 4, 5, 10)),
  list(name = "all equal", input = c(5, 5, 5), output = c(5, 5, 5)),
  list(name = "ascending", input = c(1, 2, 3, 4, 5), output = c(1, 2, 3, 4, 5)),
  list(name = "reverse", input = c(9, 8, 7, 6, 5, 4), output = c(4, 5, 6, 7, 8, 9)),
  list(name = "odd size", input = c(3, 1, 2), output = c(1, 2, 3)),
  list(name = "even size", input = c(4, 2, 1, 3), output = c(1, 2, 3, 4)),
  list(name = "negatives", input = c(0, -5, 7, -2, 3), output = c(-5, -2, 0, 3, 7)),
  list(name = "two elements unordered", input = c(2, 1), output = c(1, 2)),
  list(name = "two elements ordered", input = c(1, 2), output = c(1, 2)),
  list(name = "two elements equal", input = c(1, 1), output = c(1, 1)),
  list(name = "repeated negatives", input = c(-1, 0, -1), output = c(-1, -1, 0)),
  list(name = "single element", input = c(1), output = c(1)),
  list(name = "empty", input = numeric(0), output = numeric(0))
)

for (algorithm in names(sort_algorithms)) {
  local({
    name <- algorithm
    sort_fn <- sort_algorithms[[name]]

    test_that(paste(name, "sorts every table case"), {
      for (case in sorting_cases) {
        expect_sorted_output(sort_fn, name, case$name, case$input, case$output)
      }
    })

    test_that(paste(name, "keeps the caller's input intact"), {
      standard_input <- c(12, 11, 13, 5, 6, 7)
      snapshot <- standard_input
      sort_fn(standard_input)
      expect_contract(standard_input, snapshot, name, "input should not change for the caller")
    })

    test_that(paste(name, "distinguishes absent from present sequences"), {
      expect_null(sort_fn(NULL), info = paste0(name, ": absent input should return absent (NULL)"))
      for (present in list(numeric(0), c(0), c(-1))) {
        actual <- sort_fn(present)
        expect_false(is.null(actual),
                     info = paste0(name, ": present ", paste(present, collapse = ","), " should not be absent"))
        expect_contract(as.numeric(actual), as.numeric(present), name,
                        "present input should be returned as a sorted sequence")
      }
    })
  })
}
