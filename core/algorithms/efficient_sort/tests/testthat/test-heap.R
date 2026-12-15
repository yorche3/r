# Invariantes del heap máximo tras construir y tras cada extracción.
# Superficie de prueba (Vía B): heap_build(arr) y sift_down(arr, n, root) devuelven
# el vector actualizado; `root` es 1-based por idioma de R.

is_max_heap <- function(arr, n) {
  if (is.null(arr) || length(arr) < n) return(FALSE)
  if (n < 2) return(TRUE)
  for (i in 2:n) {
    if (arr[i %/% 2] < arr[i]) return(FALSE)
  }
  TRUE
}

heap_inputs <- list(
  odd = c(12, 11, 13, 5, 6, 7, 9),
  even = c(4, 2, 1, 3),
  duplicates = c(4, 10, 3, 5, 1, 4),
  negatives = c(0, -5, 7, -2, 3, -1)
)

for (case in names(heap_inputs)) {
  local({
    label <- paste("Heap", case)
    standard_input <- heap_inputs[[case]]

    test_that(label, {
      n <- length(standard_input)
      arr <- heap_build(standard_input)
      expect_false(is.null(arr), info = paste0(label, ": heap_build should return the vector"))
      expect_contract(sort(arr), sort(standard_input), label, "heap_build should keep the same multiset")
      if (is.null(arr)) return()
      expect_true(is_max_heap(arr, n), info = paste0(label, ": parent should be >= children after build"))

      for (end in n:2) {
        tmp <- arr[1]; arr[1] <- arr[end]; arr[end] <- tmp
        arr <- sift_down(arr, end - 1, 1)
        if (is.null(arr)) {
          fail(paste0(label, ": sift_down should return the vector"))
          return()
        }
        step <- paste0(label, " extraction ", n - end + 1)
        expect_true(is_max_heap(arr, end - 1), info = paste0(step, ": prefix should be a heap"))
        expect_false(is.unsorted(arr[end:n]), info = paste0(step, ": suffix should be sorted"))
        expect_true(max(arr[1:(end - 1)]) <= min(arr[end:n]),
                    info = paste0(step, ": prefix values should be <= suffix values"))
      }
      expect_contract(arr, sort(standard_input), label, "final vector should be sorted")
    })
  })
}
