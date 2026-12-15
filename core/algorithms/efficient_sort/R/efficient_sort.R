# efficient_sort — ordenamientos por comparación (módulo 08).
#
# Especificación: 08_Efficient_Sort
#
# Contrato: recibe un vector numérico de enteros y devuelve el vector ordenado
# de menor a mayor. NULL es ausencia y devuelve NULL; un vector vacío
# (numeric(0)) es una secuencia presente y devuelve una secuencia vacía. No se
# lanza ninguna excepción para validar la entrada.
#
# Propiedad en R: los vectores son copy-on-modify, así que la entrada del
# llamador nunca cambia aunque quick_sort y heap_sort ordenen «in-place» sobre
# su copia local; merge_sort y red_black_tree_sort devuelven una secuencia
# nueva.
#
# Costes: quick es Hoare con pivote central, O(n log n) promedio y O(n²) peor,
# con pila O(log n) al recurrir solo la partición menor; merge es O(n log n) en
# todos los casos, estable y con buffer auxiliar O(n); heap es O(n log n) con
# sift_down iterativo y construcción bottom-up O(n); el árbol rojo-negro LLRB
# 2-3 guarda un contador por clave, construye en O(log(d + 1)) por inserción y
# emite en Θ(n).
#
# Superficie de prueba (Vía B): heap_build(arr), sift_down(arr, n, root) con
# `root` 1-based, y las ayudas del árbol red_black_node_init, rb_empty,
# rb_insert y rb_to_sequence. La clase RedBlackNode es propia del módulo.

setClass(
  "RedBlackNode",
  slots = c(key = "numeric", count = "numeric", color = "character",
            left = "ANY", right = "ANY")
)

# ===== Quick Sort: Hoare con pivote central =====

# Partición de Hoare 1-based. Devuelve la lista con el vector particionado y la
# frontera j, que cumple low <= j < high.
quick_partition <- function(arr, low, high) {
  pivot <- arr[low + (high - low) %/% 2]
  i <- low
  j <- high
  repeat {
    while (i < high && arr[i] < pivot) {
      i <- i + 1
    }
    while (j > low && arr[j] > pivot) {
      j <- j - 1
    }
    if (i >= j) {
      break
    }
    tmp <- arr[i]
    arr[i] <- arr[j]
    arr[j] <- tmp
    i <- i + 1
    j <- j - 1
  }
  list(arr = arr, boundary = j)
}

# Recurre solo la partición menor e itera la mayor: pila O(log n).
quick_sort_range <- function(arr, low, high) {
  while (low < high) {
    part <- quick_partition(arr, low, high)
    arr <- part$arr
    p <- part$boundary
    if (p - low < high - p - 1) {
      arr <- quick_sort_range(arr, low, p)
      low <- p + 1
    } else {
      arr <- quick_sort_range(arr, p + 1, high)
      high <- p
    }
  }
  arr
}

quick_sort <- function(arr) {
  if (is.null(arr)) {
    return(NULL)
  }
  n <- length(arr)
  if (n < 2) {
    return(arr)
  }
  quick_sort_range(arr, 1, n)
}

# ===== Merge Sort: división a la mitad y fusión estable =====

# Fusiona dos vectores ordenados; la izquierda gana en igualdad.
merge_combine <- function(left, right) {
  nl <- length(left)
  nr <- length(right)
  result <- numeric(nl + nr)
  i <- 1
  j <- 1
  k <- 1
  while (i <= nl && j <= nr) {
    if (left[i] <= right[j]) {
      result[k] <- left[i]
      i <- i + 1
    } else {
      result[k] <- right[j]
      j <- j + 1
    }
    k <- k + 1
  }
  while (i <= nl) {
    result[k] <- left[i]
    i <- i + 1
    k <- k + 1
  }
  while (j <= nr) {
    result[k] <- right[j]
    j <- j + 1
    k <- k + 1
  }
  result
}

# Reconstruye por niveles; as.numeric() garantiza una salida nueva incluso para
# cero o un elemento.
merge_sort_copy <- function(arr) {
  n <- length(arr)
  if (n <= 1) {
    return(as.numeric(arr))
  }
  mid <- n %/% 2
  left <- merge_sort_copy(arr[seq_len(mid)])
  right <- merge_sort_copy(arr[(mid + 1):n])
  merge_combine(left, right)
}

merge_sort <- function(arr) {
  if (is.null(arr)) {
    return(NULL)
  }
  merge_sort_copy(arr)
}

# ===== Heap Sort: max-heap plano con sift_down iterativo =====

# Límites válidos para sift_down sobre el prefijo [1, n] con raíz 1-based.
sift_bounds_ok <- function(arr, n, root) {
  if (is.null(arr)) {
    return(FALSE)
  }
  length(arr) >= n && n >= 1 && root >= 1 && root <= n
}

# Hijo mayor de `current` dentro del prefijo [1, n]; `current` si no hay hijo
# mayor pendiente de ascender.
largest_child <- function(arr, n, current) {
  largest <- current
  left <- 2 * current
  if (arr[left] > arr[largest]) {
    largest <- left
  }
  right <- left + 1
  if (right <= n && arr[right] > arr[largest]) {
    largest <- right
  }
  largest
}

# Descenso iterativo sobre el prefijo [1, n]; `root` es 1-based. Una llamada
# con límites inválidos devuelve NULL (ausente).
sift_down <- function(arr, n, root) {
  if (!sift_bounds_ok(arr, n, root)) {
    return(NULL)
  }
  current <- root
  half <- n %/% 2
  while (current <= half) {
    largest <- largest_child(arr, n, current)
    if (largest == current) {
      break
    }
    tmp <- arr[current]
    arr[current] <- arr[largest]
    arr[largest] <- tmp
    current <- largest
  }
  arr
}

# Construcción bottom-up en O(n) sobre la copia local del vector. El descenso
# va en línea para no copiar el vector en cada paso: pasar `arr` a `sift_down`
# devolvería una copia nueva (copy-on-modify) y la construcción costaría O(n²)
# elementos copiados.
heap_build <- function(arr) {
  if (is.null(arr) || length(arr) < 2) {
    return(arr)
  }
  n <- length(arr)
  half <- n %/% 2
  for (i in seq.int(half, 1, by = -1)) {
    current <- i
    while (current <= half) {
      largest <- largest_child(arr, n, current)
      if (largest == current) {
        break
      }
      tmp <- arr[current]
      arr[current] <- arr[largest]
      arr[largest] <- tmp
      current <- largest
    }
  }
  arr
}

# Extracción sucesiva: canjea la raíz con el último activo y desciende la raíz
# sobre el prefijo restante. El descenso va en línea para que cada extracción
# no copie el vector completo.
heap_sort <- function(arr) {
  if (is.null(arr) || length(arr) < 2) {
    return(arr)
  }
  n <- length(arr)
  arr <- heap_build(arr)
  for (last in seq.int(n, 2, by = -1)) {
    tmp <- arr[1]
    arr[1] <- arr[last]
    arr[last] <- tmp
    active <- last - 1
    current <- 1
    while (current <= active %/% 2) {
      largest <- largest_child(arr, active, current)
      if (largest == current) {
        break
      }
      tmp <- arr[current]
      arr[current] <- arr[largest]
      arr[largest] <- tmp
      current <- largest
    }
  }
  arr
}

# ===== Red-Black Tree Sort: LLRB 2-3 con contador =====

# Constructor del nodo propio; `color` es "RED" o "BLACK".
rb_node <- function(key, count = 1, color = "RED", left = NULL, right = NULL) {
  methods::new("RedBlackNode", key = as.numeric(key),
               count = as.numeric(count), color = color,
               left = left, right = right)
}

red_black_node_init <- function(value) {
  rb_node(value, 1, "RED", NULL, NULL)
}

# Árbol vacío: ausencia de nodo (NULL), distinta de un nodo hoja.
rb_empty <- function() {
  NULL
}

# NIL es una hoja conceptual negra: is_red(NULL) es FALSE sin leer campos.
rb_is_red <- function(node) {
  !is.null(node) && identical(node@color, "RED")
}

rb_opposite <- function(color) {
  if (identical(color, "RED")) "BLACK" else "RED"
}

# Rotación izquierda: transfiere el color del enlace y sube `child`. Cada
# `@<-` en R devuelve una copia actualizada (copy-on-modify), así que el color
# de `node` se fija antes de guardarlo dentro de `child@left`.
rb_rotate_left <- function(node) {
  child <- node@right
  previous_color <- node@color
  node@right <- child@left
  node@color <- "RED"
  child@left <- node
  child@color <- previous_color
  child
}

# Rotación derecha: misma transferencia del color del enlace.
rb_rotate_right <- function(node) {
  child <- node@left
  previous_color <- node@color
  node@left <- child@right
  node@color <- "RED"
  child@right <- node
  child@color <- previous_color
  child
}

# Invierte el color del nodo y de sus dos hijos rojos.
rb_flip_colors <- function(node) {
  node@color <- rb_opposite(node@color)
  node@left@color <- rb_opposite(node@left@color)
  node@right@color <- rb_opposite(node@right@color)
  node
}

# Inserción LLRB de referencia (2-3) con las tres reparaciones en orden: rotar
# izquierda, rotar derecha e invertir colores. Puede devolver una raíz roja.
rb_insert_raw <- function(node, value) {
  if (is.null(node)) {
    return(rb_node(value, 1, "RED"))
  }
  if (value < node@key) {
    node@left <- rb_insert_raw(node@left, value)
  } else if (value > node@key) {
    node@right <- rb_insert_raw(node@right, value)
  } else {
    node@count <- node@count + 1
  }
  root <- node
  if (rb_is_red(root@right) && !rb_is_red(root@left)) {
    root <- rb_rotate_left(root)
  }
  if (rb_is_red(root@left) && rb_is_red(root@left@left)) {
    root <- rb_rotate_right(root)
  }
  if (rb_is_red(root@left) && rb_is_red(root@right)) {
    root <- rb_flip_colors(root)
  }
  root
}

# Inserción completa: repara y pinta la raíz devuelta de negro.
rb_insert <- function(tree, value) {
  root <- rb_insert_raw(tree, value)
  root@color <- "BLACK"
  root
}

# Suma de contadores; recorre O(d) nodos.
rb_total_count <- function(node) {
  if (is.null(node)) {
    return(0)
  }
  node@count + rb_total_count(node@left) + rb_total_count(node@right)
}

# Emisión in-order en Θ(n): preasigna la salida y recorre con pila explícita.
rb_to_sequence <- function(tree) {
  total <- rb_total_count(tree)
  if (total == 0) {
    return(numeric(0))
  }
  result <- numeric(total)
  stack <- list()
  top <- 0
  node <- tree
  pos <- 1
  while (!is.null(node) || top > 0) {
    while (!is.null(node)) {
      top <- top + 1
      stack[[top]] <- node
      node <- node@left
    }
    node <- stack[[top]]
    top <- top - 1
    repetitions <- node@count
    while (repetitions > 0) {
      result[pos] <- node@key
      pos <- pos + 1
      repetitions <- repetitions - 1
    }
    node <- node@right
  }
  result
}

red_black_tree_sort <- function(arr) {
  if (is.null(arr)) {
    return(NULL)
  }
  root <- rb_empty()
  for (i in seq_along(arr)) {
    root <- rb_insert(root, arr[i])
  }
  rb_to_sequence(root)
}
