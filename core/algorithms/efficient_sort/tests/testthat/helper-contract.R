# Ejecutor compartido de la suite de 08_Efficient_Sort.
# Mensajes en el formato de la casa: `<caso>: <sujeto> should <conducta>`.

expect_contract <- function(actual, expected, scenario, behavior) {
  expect_equal(actual, expected, info = paste0(scenario, ": ", behavior))
}

sort_algorithms <- list(
  quick_sort = quick_sort,
  merge_sort = merge_sort,
  heap_sort = heap_sort,
  red_black_tree_sort = red_black_tree_sort
)

# Orden, longitud y frecuencias; la entrada se pasa como copia aislada.
expect_sorted_output <- function(sort_fn, name, case, standard_input, standard_output) {
  input <- standard_input
  actual <- sort_fn(input)
  expect_false(is.null(actual), info = paste0(name, " ", case, ": result should be present"))
  expect_contract(as.numeric(actual), as.numeric(standard_output), paste(name, case),
                  paste0("output should be ", paste(standard_output, collapse = ",")))
  expect_contract(length(actual), length(standard_input), paste(name, case),
                  "output length should equal input length")
  expect_contract(table(actual), table(standard_input), paste(name, case),
                  "frequencies should match the input")
  expect_false(is.unsorted(actual), info = paste0(name, " ", case, ": output should be ascending"))
}
