# Efficient Sort — R

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **R**, con un enfoque manual y minimalista.

**ES:** Cuatro algoritmos de ordenamiento por comparación —**quick sort** (Hoare con pivote central), **merge sort** (división a la mitad y fusión estable), **heap sort** (max-heap plano con `sift_down` iterativo) y **red-black tree sort** (árbol LLRB 2-3 con contador por clave)— escritos a mano sobre vectores `numeric` de enteros, sin delegar el ordenamiento ni el árbol balanceado en bibliotecas. Se ejecuta como paquete de R con `Rscript` y **testthat** 3 como framework de pruebas.

**EN:** Four comparison sorting algorithms —**quick sort** (Hoare with a middle pivot), **merge sort** (halving and stable merge), **heap sort** (flat max-heap with iterative `sift_down`), and **red-black tree sort** (counted LLRB 2-3 tree)— written by hand over `numeric` integer vectors, without delegating sorting or the balanced tree to libraries. It runs as an R package with `Rscript` and **testthat** 3 as the test framework.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`DESCRIPTION`](DESCRIPTION) | Manifiesto del paquete `efficientSort`: versión, licencia MIT, `methods` y `testthat` (edición 3). |
| [`NAMESPACE`](NAMESPACE) | Exporta las cuatro operaciones del contrato e importa `setClass` de `methods`. |
| [`R/efficient_sort.R`](R/efficient_sort.R) | Único archivo fuente: los cuatro algoritmos, el nodo S4 `RedBlackNode` y las ayudas internas de partición, fusión, heap y LLRB. |
| [`Makefile`](Makefile) | Punto de entrada: `make test` (con guarda de «cero casos ejecutados») y `make clean`. |
| [`tests/testthat.R`](tests/testthat.R) | `test_check("efficientSort")`, la entrada que usa `R CMD check`. |
| [`tests/testthat/helper-contract.R`](tests/testthat/helper-contract.R) | Ejecutor compartido: `expect_contract`, registro de los cuatro algoritmos y `expect_sorted_output`. |
| [`tests/testthat/test-sorting.R`](tests/testthat/test-sorting.R) | Grupo de ordenamiento y propiedad: los casos de la tabla de la especificación para los cuatro algoritmos, más ausencia y preservación de la entrada. |
| [`tests/testthat/test-heap.R`](tests/testthat/test-heap.R) | Grupo de invariantes del heap tras construir y tras cada extracción. |
| [`tests/testthat/test-red-black.R`](tests/testthat/test-red-black.R) | Grupo de invariantes LLRB tras cada inserción completa. |
| [`.gitignore`](.gitignore) | Artefactos de R y de `R CMD check` excluidos (`.Rhistory`, `.RData`, `*.Rcheck/`). |
| `README.md` | Este archivo / This file. |

**ES — Nota de desviación de ubicación:** la especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. R impone la estructura de paquete `R/` + `tests/testthat/` y no tiene un ejecutable `run_tests` propio; el papel de ese ejecutable lo cumple [`Makefile`](Makefile). La separación código/pruebas se conserva: `R/` no depende de `tests/`.

**EN — Location deviation note:** the specification proposes `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, and `test/run_tests.ext`. R requires the package layout `R/` + `tests/testthat/` and has no `run_tests` executable of its own; the [`Makefile`](Makefile) fills that role. The source/test separation is kept: `R/` does not depend on `tests/`.

**Estructura de directorios / Directory layout:**

```text
efficient_sort/
├── DESCRIPTION
├── NAMESPACE
├── Makefile
├── R/
│   └── efficient_sort.R
├── tests/
│   ├── testthat.R
│   └── testthat/
│       ├── helper-contract.R
│       ├── test-sorting.R
│       ├── test-heap.R
│       └── test-red-black.R
├── .gitignore
└── README.md
```

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El paquete se creó a mano sobre el layout estándar de R del repositorio (`DESCRIPTION`, `NAMESPACE`, `R/`, `tests/testthat/`), sin andamiaje generado. `make test` llama a `testthat::test_local()`, que carga el paquete con `pkgload::load_all()` sin instalarlo, y falla si la suma de pruebas ejecutadas es cero. El código se carga además con `Rscript -e 'invisible(lapply(list.files("R", full.names=TRUE), parse))'`, que es la verificación sintáctica usada en el acta de evidencia. No se generó andamiaje con `usethis` ni con ningún otro asistente.

**EN:** The package was created by hand on the repository's standard R layout (`DESCRIPTION`, `NAMESPACE`, `R/`, `tests/testthat/`), with no generated scaffolding. `make test` calls `testthat::test_local()`, which loads the package with `pkgload::load_all()` without installing it, and fails when the number of executed tests is zero. The code is also loaded with `Rscript -e 'invisible(lapply(list.files("R", full.names=TRUE), parse))'`, the syntax check used in the evidence record. Directory initialisation was `mkdir -p R tests/testthat`.

---

## 📄 Configuración clave / Key Configuration

**ES:** `DESCRIPTION` declara `Depends: R (>= 4.1)`, `Imports: methods` (clases S4) y `Suggests: testthat (>= 3.0.0)` con `Config/testthat/edition: 3`. `NAMESPACE` exporta solo `quick_sort`, `merge_sort`, `heap_sort` y `red_black_tree_sort`; el nodo `RedBlackNode`, la partición, la fusión, `heap_build`/`sift_down` y las ayudas LLRB quedan internos al paquete y visibles solo porque `test_local()` carga el espacio de nombres completo (Vía A). El nombre de paquete y los identificadores siguen `snake_case` para funciones y `PascalCase` para la clase S4.

**EN:** `DESCRIPTION` declares `Depends: R (>= 4.1)`, `Imports: methods` (S4 classes), and `Suggests: testthat (>= 3.0.0)` with `Config/testthat/edition: 3`. `NAMESPACE` exports only `quick_sort`, `merge_sort`, `heap_sort`, and `red_black_tree_sort`; the `RedBlackNode` class, the partition, the merge, `heap_build`/`sift_down`, and the LLRB helpers stay internal to the package and are reachable only because `test_local()` loads the full namespace (Path A). The package name and identifiers follow `snake_case` for functions and `PascalCase` for the S4 class.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
# Verificación sintáctica / Syntax check
Rscript -e 'invisible(lapply(list.files("R", full.names=TRUE), parse))'

# Ejecución de la suite completa / Run the full suite
make test
```

**Salida real / Actual output:**

```text
$ Rscript -e 'invisible(lapply(list.files("R", full.names=TRUE), parse))'
(sin salida / no output)

$ make test
Rscript -e "results <- testthat::test_local(); if (sum(as.data.frame(results)[['passed']]) == 0L) stop('No R test cases executed')"
✔ | F W  S  OK | Context

⠏ |          0 | heap                                                           
⠹ |         23 | heap                                                           
✔ |         73 | heap

⠏ |          0 | red-black                                                      
⠋ |         41 | red-black                                                      
✔ |         86 | red-black

⠏ |          0 | scaffold                                                       
⠏ |          0 | sorting                                                        
⠏ |         60 | sorting                                                        
⠋ |        121 | sorting                                                        
⠸ |        184 | sorting                                                        
⠦ |        247 | sorting                                                        
⠏ |        300 | sorting                                                        
✔ |        312 | sorting

══ Results ═════════════════════════════════════════════════════════════════════
[ FAIL 0 | WARN 0 | SKIP 0 | PASS 471 ]
```

**ES:** `test-scaffold.R` está vacío y no aporta casos: el grupo `scaffold` aparece con `0` y no altera el total de 471 aserciones. La salida de `make test` no incluye rutas de la máquina.

**EN:** `test-scaffold.R` is empty and contributes no cases: the `scaffold` group shows `0` and does not change the 471-assertion total. The `make test` output contains no machine paths.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort(arr)` | `numeric? → numeric?` | $O(n \log n)$ promedio, $O(n^2)$ peor | Hoare con pivote central; ordena sobre su copia local y devuelve el vector ordenado. Pila $O(\log n)$ al recurrir solo la partición menor. No estable. |
| `merge_sort(arr)` | `numeric? → numeric?` | $O(n \log n)$ en todos los casos | Top-down con fusión manual; devuelve un vector nuevo y no toca la entrada. Estable: en igualdad gana la izquierda. Buffer $O(n)$ por nivel, $O(n\log n)$ de asignación acumulada. |
| `heap_sort(arr)` | `numeric? → numeric?` | $O(n \log n)$ peor | Max-heap plano implícito en el vector; construcción bottom-up $O(n)$ y extracción con `sift_down` iterativo. Auxiliar $O(1)$ aparte de la copia local. No estable. |
| `red_black_tree_sort(arr)` | `numeric? → numeric?` | $O(n \log n)$ peor | LLRB 2-3 con un nodo S4 por clave distinta y contador de duplicados; recorrido in-order con pila explícita en $\Theta(n)$. Árbol y salida $O(n)$. |
| `heap_build(arr)` | `numeric? → numeric?` | $O(n)$ | Superficie de prueba (Vía A): construye el max-heap bottom-up sobre la copia de prueba. |
| `sift_down(arr, n, root)` | `(numeric?, numeric, numeric) → numeric?` | $O(\log n)$ | Superficie de prueba: desciende `root` (1-based) en el prefijo `[1, n]`; límites inválidos devuelven `NULL`. |
| `rb_empty()` | `void → NULL` | $O(1)$ | Superficie de prueba: árbol vacío como ausencia de nodo. |
| `rb_insert(tree, value)` | `(node?, numeric) → node` | $O(\log(d+1))$ | Superficie de prueba: inserción LLRB completa que repara y pinta la raíz de negro. |
| `rb_to_sequence(tree)` | `node? → numeric` | $\Theta(n)$ | Superficie de prueba: emisión in-order con salida preasignada. |

**ES:** Las ayudas de la tabla marcadas como «superficie de prueba» no son API de dominio: la especificación las autoriza para que `test/` verifique las invariantes del heap y del árbol. Las demás funciones del archivo (`quick_partition`, `merge_combine`, `largest_child`, `rb_node`, `red_black_node_init`, `rb_is_red`, `rb_rotate_left`, `rb_rotate_right`, `rb_flip_colors`, `rb_insert_raw`, `rb_total_count`) son internas y no se exportan.

**EN:** The helpers marked “test surface” are not a domain API: the specification authorises them so `test/` can verify heap and tree invariants. The remaining functions in the file (`quick_partition`, `merge_combine`, `largest_child`, `rb_node`, `red_black_node_init`, `rb_is_red`, `rb_rotate_left`, `rb_rotate_right`, `rb_flip_colors`, `rb_insert_raw`, `rb_total_count`) are internal and not exported.

### 🔀 Quick sort: separar antes de ordenar / Separate before sorting

**ES:** La idea es elegir un **pivote** y dejar a su izquierda los valores menores y a su derecha los mayores; ninguna de las dos mitades necesita compararse con la otra. `quick_partition` es la partición de **Hoare**: dos índices avanzan desde los extremos, se detienen en valores mal colocados y se intercambian hasta cruzarse. El pivote es el elemento central `arr[low + (high - low) %/% 2]`; su valor no se modifica durante la partición, pero no se promete que quede en su posición final. La función devuelve `j`, la **frontera** con `low <= j < high`: el subproblema izquierdo es `[low, j]` y el derecho `[j+1, high]`. La invariante es que todo elemento de `[low, j]` es `<=` todo elemento de `[j+1, high]`, no que cada lado esté ordenado. Termina porque cada intercambio avanza `i` y retrocede `j`, y la recursión se aplica a rangos estrictamente menores. `quick_sort_range` recurre **solo** sobre la partición menor e itera sobre la mayor, de modo que la pila es $O(\log n)$ aunque el peor caso temporal siga siendo $O(n^2)$ con una entrada adversa a un pivote central determinista.

**EN:** The idea is to choose a **pivot** and leave smaller values on its left and larger values on its right; neither half needs to be compared with the other. `quick_partition` is **Hoare** partitioning: two indices advance from the ends, stop on misplaced values, and swap until they cross. The pivot is the middle element `arr[low + (high - low) %/% 2]`; its value does not change during the partition, but it is not promised to end in its final position. The function returns `j`, the **boundary** with `low <= j < high`: the left subproblem is `[low, j]` and the right one `[j+1, high]`. The invariant is that every element in `[low, j]` is `<=` every element in `[j+1, high]`, not that either side is sorted. It terminates because each swap advances `i` and retreats `j`, and recursion applies to strictly smaller ranges. `quick_sort_range` recurses **only** on the smaller partition and iterates over the larger, so the stack is $O(\log n)$ even though the worst-case time remains $O(n^2)$ for an input hostile to a deterministic middle pivot.

**Ejemplo razonado / Worked example:** `[12, 11, 13, 5, 6, 7]` con `low = 1`, `high = 6`, pivote `arr[1 + 2] = 13`. `i` se detiene en 13, `j` en 7; se intercambian (`[12, 11, 7, 5, 6, 13]`), `i` queda en 6 y `j` en 5, y la partición devuelve `j = 5`. El subproblema izquierdo `[1, 5]` se ordena recursivamente y la mitad derecha `[6, 6]` es un elemento: resultado `[5, 6, 7, 11, 12, 13]`.

### ➗ Merge sort: ordenar antes de unir / Sort before joining

**ES:** Ordenar dos mitades ya ordenadas es más barato que ordenar la secuencia entera: basta recorrerlas una vez comparando cabezas. `merge_combine` hace esa fusión manual con tres índices sobre un vector de salida preasignado, y `left[i] <= right[j]` hace que, en igualdad, gane la izquierda, de donde sale la **estabilidad**. `merge_sort_copy` divide por la mitad con `mid <- n %/% 2`, ordena ambas mitades recursivamente y las fusiona; la recursión baja hasta tamaño 0 o 1, que ya están ordenados y se devuelven como copia nueva. La invariante de la fusión es que el prefijo ya escrito contiene, en orden, los menores elementos pendientes de ambas entradas, y termina porque cada vuelta consume un elemento. El coste $O(n \log n)$ sale de $\log n$ niveles, cada uno con trabajo lineal; la memoria auxiliar es $O(n)$ por fusión y la asignación acumulada $O(n\log n)$.

**EN:** Merging two already sorted halves is cheaper than sorting the whole sequence: one pass comparing heads suffices. `merge_combine` performs that manual merge with three indices over a preallocated output vector, and `left[i] <= right[j]` makes the left side win ties, which yields **stability**. `merge_sort_copy` halves with `mid <- n %/% 2`, recursively sorts both halves, and merges them; recursion bottoms out at size 0 or 1, which are already sorted and are returned as a new copy. The merge invariant is that the prefix already written holds, in order, the smallest pending elements of both inputs, and it terminates because each round consumes one element. The $O(n \log n)$ cost comes from $\log n$ levels of linear work; auxiliary memory is $O(n)$ per merge and cumulative allocation is $O(n\log n)$.

**Ejemplo razonado / Worked example:** `[4, 10, 3, 5, 1, 4]` se parte en `[4, 10, 3]` y `[5, 1, 4]`; tras ordenar cada mitad quedan `[3, 4, 10]` y `[1, 4, 5]`. La fusión compara `3` con `1` (gana `1`), luego `3` con `4` (gana `3`), `4` con `4` (gana la izquierda, `4`), `10` con `4` (gana `4`), `10` con `5` (gana `5`) y agrega el `10` restante: `[1, 3, 4, 4, 5, 10]`.

### ⛰️ Heap sort: conservar solo el orden necesario / Retain only the needed order

**ES:** Un **max-heap** es un árbol binario implícito en el vector donde cada padre es `>=` que sus hijos (`arr[i %/% 2] >= arr[i]`), sin que los hermanos estén ordenados entre sí. Su único propósito es entregar el máximo en `O(1)`: la raíz. La construcción bottom-up recorre `i = n %/% 2 ... 1` aplicando `sift_down`, y cuesta $O(n)$ porque la mayoría de los nodos están cerca de las hojas y bajan poco. La extracción canjea la raíz con el último elemento activo, reduce el prefijo y vuelve a descender la nueva raíz; tras la extracción `k`, el sufijo `[n-k+1, n]` está ordenado y contiene los `k` mayores, y el prefijo `[1, n-k]` sigue siendo un max-heap. Termina porque el prefijo activo se reduce en cada vuelta. Como el heap es plano y `sift_down` es iterativo, el auxiliar es $O(1)$ aparte de la copia local, y no hay degradación a lista enlazada indexada.

**EN:** A **max-heap** is a binary tree implicit in the vector where each parent is `>=` its children (`arr[i %/% 2] >= arr[i]`), without siblings being ordered among themselves. Its only purpose is to deliver the maximum in $O(1)$: the root. Bottom-up construction walks `i = n %/% 2 ... 1` applying `sift_down`, costing $O(n)$ because most nodes sit near the leaves and sink little. Extraction swaps the root with the last active element, shrinks the prefix, and sinks the new root; after extraction `k`, the suffix `[n-k+1, n]` is sorted and holds the `k` largest values, and the prefix `[1, n-k]` is still a max-heap. It terminates because the active prefix shrinks on each round. Since the heap is flat and `sift_down` is iterative, auxiliary space is $O(1)$ apart from the local copy, with no degradation to an indexed linked list.

**Ejemplo razonado / Worked example:** `[4, 2, 1, 3]` con `n = 4` y `half = 2`. En `i = 2`, el hijo izquierdo `arr[4] = 3` supera a `2` y se canjea: `[4, 3, 1, 2]`. En `i = 1`, el hijo mayor es `3` y se canjea: `[3, 4, 1, 2]` no es un heap porque `4 > 3`, así que `sift_down` continúa: el hijo mayor de la posición 2 es `arr[4] = 2`, menor que `4`, y se detiene; queda `[4, 3, 1, 2]`. La primera extracción canjea la raíz con el último (`[2, 3, 1, 4]`) y desciende `2`: `[3, 2, 1, 4]`. Las siguientes extracciones completan `[1, 2, 3, 4]`.

### 🌳 Rojo-negro y LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** El árbol rojo-negro es un ABB que se mantiene **balanceado** al insertar: sin balanceo, insertar valores ya ordenados produce una cadena de altura $n$ y el coste se degrada a $O(n^2)$. El módulo usa **LLRB 2-3**, donde el color vive en el nodo y describe el enlace con su padre; `NIL` (`NULL`) es una hoja conceptual negra, `rb_is_red(NULL)` es `FALSE` y nunca se leen campos de `NIL`. Cada clave distinta ocupa un nodo `RedBlackNode` con `key`, `count` (multiplicidad positiva, no tamaño de subárbol), `color`, `left` y `right`; un duplicado solo incrementa `count`. Tras insertar en el subárbol correspondiente, `rb_insert_raw` aplica en orden las tres reparaciones —rotar a la izquierda si hay enlace rojo derecho sin izquierdo, rotar a la derecha si hay dos rojos seguidos a la izquierda, e invertir colores si ambos hijos son rojos—, y `rb_insert` pinta la raíz de negro. Las invariantes son: raíz negra, ningún rojo con hijo rojo, igual altura negra en todos los caminos, orden ABB sobre el subárbol completo y ausencia de enlaces rojos derechos al terminar la inserción. Termina porque cada inserción baja por una rama y las reparaciones son rotaciones y recoloraciones acotadas. Con `d` claves distintas, hay `O(d)` nodos, cada inserción cuesta $O(\log(d+1))$ y `rb_to_sequence` emite en $\Theta(n)$ con salida preasignada y pila explícita, sin concatenar listas.

**EN:** A red-black tree is a BST kept **balanced** on insertion: without balancing, inserting already ordered values produces a chain of height $n$ and cost degrades to $O(n^2)$. The module uses **LLRB 2-3**, where colour lives on the node and describes its incoming link; `NIL` (`NULL`) is a conceptual black leaf, `rb_is_red(NULL)` is `FALSE`, and no field of `NIL` is ever read. Each distinct key occupies a `RedBlackNode` with `key`, `count` (positive multiplicity, not subtree size), `color`, `left`, and `right`; a duplicate only increments `count`. After inserting into the corresponding subtree, `rb_insert_raw` applies the three repairs in order —rotate left on a right red link without a left one, rotate right on two consecutive red links on the left, and flip colours when both children are red—, and `rb_insert` paints the root black. The invariants are: black root, no red node with a red child, equal black height on every path, BST order over the whole subtree, and no right-leaning red links once insertion completes. It terminates because each insertion descends one branch and the repairs are bounded rotations and recolourings. With `d` distinct keys there are `O(d)` nodes, each insertion costs $O(\log(d+1))$, and `rb_to_sequence` emits in $\Theta(n)$ with a preallocated output and an explicit stack, never concatenating lists.

**Ejemplo razonado / Worked example:** insertar `[3, 1, 2]`. `3` crea la raíz roja. `1` baja a la izquierda y queda rojo: el nodo `3` tiene un hijo izquierdo rojo y ningún nieto rojo, así que no hay reparación. `2` baja a la derecha de `1`; ahora `1` tiene un enlace rojo derecho sin izquierdo y se rota a la izquierda, subiendo `2`: el árbol queda `2` (negro tras `rb_insert`) con hijos `1` y `3`, ambos rojos. La comprobación independiente de `test/` lee los slots S4 y verifica en ese punto orden ABB con límites `(-Inf, Inf)`, raíz negra, ausencia de rojo-rojo, igual altura negra, `count` positivos cuya suma es 3 y ausencia de enlaces rojos derechos.

**ES — Propiedad del nodo:** `RedBlackNode` es una clase S4 propia con cinco slots. R usa *copy-on-modify*: cada `@<-` devuelve una copia actualizada, así que las rotaciones fijan el color de `node` antes de guardarlo dentro de `child`, y el llamador nunca ve mutado su árbol previo. Ese coste de reconstrucción de camino es el precio de la persistencia y no altera las cotas de inserción, que siguen siendo $O(\log(d+1))$ en nodos visitados.

**EN — Node ownership:** `RedBlackNode` is an own S4 class with five slots. R uses *copy-on-modify*: every `@<-` returns an updated copy, so rotations set `node`'s colour before storing it inside `child`, and the caller never sees its previous tree mutated. That path-reconstruction cost is the price of persistence and does not change insertion bounds, which remain $O(\log(d+1))$ in visited nodes.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Vector `numeric` plano para quick, merge y heap | Listas enlazadas o listas de R indexadas | El vector da acceso e intercambio indexado en $O(1)$ real y evita degradar el heap a $O(n^2\log n)$. |
| Clase S4 `RedBlackNode` con `color` como `character` | Listas de R con campos nombrados o entornos mutables | S4 da slots explícitos y verificación de tipos, y mantiene el árbol como valor: la suite puede inspeccionar `key`, `count`, `color`, `left` y `right` sin exponer mutación. |
| `NULL` como árbol vacío y como hoja conceptual | Nodo centinela `NIL` explícito | En R `NULL` ya significa ausencia; `rb_is_red(NULL)` es `FALSE` y ninguna lectura de campos ocurre, sin inventar un centinela que colisione con claves. |
| Descenso de `sift_down` en línea dentro de `heap_build` y `heap_sort` | Llamar a `sift_down` en cada paso | Cada llamada devolvería un vector nuevo por *copy-on-modify* y la construcción acumularía copias; en línea se mantiene $O(n)$ y $O(1)$ auxiliar. |
| Emisión in-order con pila explícita y salida preasignada | Recursión con `append` o concatenación de listas | La especificación exige emisión $O(n)$; la pila explícita evita el coste de apilar y la salida preasignada evita concatenaciones cuadráticas. |
| Un grupo de pruebas de ordenamiento compartido por los cuatro algoritmos | Una suite por algoritmo | Los cuatro comparten contrato de orden, multiplicidad y propiedad; las invariantes internas sí se separan en sus propios archivos. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `src/efficient_sort.ext` | `R/efficient_sort.R` | Layout obligatorio de paquete de R. |
| `test/efficient_sort_test.ext` | `tests/testthat/test-*.R` | Convención de testthat; `tests/testthat.R` es la entrada que usa `R CMD check`. |
| `test/run_tests.ext` | `make test` en [`Makefile`](Makefile) | R no tiene un ejecutable de pruebas propio; el Makefile es el punto de entrada del monorepo. |
| `absent` como ausencia conceptual | `NULL` devuelto por las cuatro operaciones | R distingue `NULL` de `numeric(0)`: el vacío presente es un vector de longitud 0 y la ausencia es `NULL`. No se usa `-1` ni la cadena `"absent"`. |
| Quick y heap ordenan *in-place* y devuelven la misma secuencia | Ordenan sobre su copia local y devuelven el vector ordenado | R es *copy-on-modify*: el llamador nunca ve cambiar su vector, y la identidad física no es observable. La comprobación de propiedad se hace sobre la entrada del llamador. |
| Merge y rojo-negro devuelven una secuencia nueva | `merge_sort_copy` usa `as.numeric(arr)` en el caso base; el árbol emite un vector preasignado | Garantiza un contenedor nuevo incluso para cero o un elemento, donde R podría compartir el objeto. |
| Índices desde cero en el pseudocódigo | Índices 1-based en `quick_partition`, `quick_sort_range`, `sift_down`, `heap_build` y `heap_sort` | R indexa desde 1; las fronteras se ajustan en consecuencia y `sift_down` documenta que `root` es 1-based. |
| `NIL` como hoja conceptual | `NULL` con `rb_is_red(NULL) == FALSE` | Ausencia nativa de nodo, sin nodo centinela ni lectura de campos. |
| `sift_down` y `heap_build` como procedimientos internos | Funciones internas del paquete visibles para `test_local()` (Vía A) | La especificación autoriza la superficie de prueba; al no exportarse en `NAMESPACE`, no amplían la API de dominio. |
| `rb_empty`, `rb_insert`, `rb_to_sequence` e inspectores | Funciones internas y slots S4 legibles por la suite (Vía A) | Igual que el punto anterior: la comprobación de invariantes vive en `tests/testthat/test-red-black.R`, no en un booleano opaco dentro de `R/`. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort(arr)` | Entrada ausente | `NULL` | `quick_sort(NULL)` → `NULL` |
| `merge_sort(arr)` | Entrada ausente | `NULL` | `merge_sort(NULL)` → `NULL` |
| `heap_sort(arr)` | Entrada ausente | `NULL` | `heap_sort(NULL)` → `NULL` |
| `red_black_tree_sort(arr)` | Entrada ausente | `NULL` | `red_black_tree_sort(NULL)` → `NULL` |
| `sift_down(arr, n, root)` | Límites inválidos: `arr` ausente, `n < 1`, `length(arr) < n`, `root` fuera de `[1, n]` | `NULL` | `sift_down(c(1), 2, 1)` → `NULL` |
| `rb_empty()` | Árbol vacío (estado válido, no fallo) | `NULL` | `rb_empty()` → `NULL`; `rb_to_sequence(rb_empty())` → `numeric(0)` |

**ES:** Ninguna operación lanza excepciones para validar entradas; la ausencia se comprueba antes de leer tamaño o contenido. `numeric(0)` es una secuencia **presente** y devuelve `numeric(0)`, distinta de `NULL`. No hay códigos numéricos ni booleanos de éxito. R distingue `NULL` de un vector vacío sin envoltorio, así que no se necesitó `Option`/`Maybe` ni una representación etiquetada.

**EN:** No operation throws exceptions to validate inputs; absence is checked before reading size or contents. `numeric(0)` is a **present** sequence and returns `numeric(0)`, distinct from `NULL`. There are no numeric or boolean success codes. R distinguishes `NULL` from an empty vector without a wrapper, so neither `Option`/`Maybe` nor a tagged representation was needed.

---

## ✅ Cobertura de pruebas / Test coverage

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `test-sorting.R:6` | `[12, 11, 13, 5, 6, 7]` → `[5, 6, 7, 11, 12, 13]` para los cuatro algoritmos. |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `test-sorting.R:7` | `[4, 10, 3, 5, 1, 4]` → `[1, 3, 4, 4, 5, 10]`. |
| Todos iguales / All equal | Sí / Yes | `test-sorting.R:8` | `[5, 5, 5]` sin cambios. |
| Ascendente / Ascending | Sí / Yes | `test-sorting.R:9` | `[1, 2, 3, 4, 5]` sin cambios. |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | `test-sorting.R:10` | `[9, 8, 7, 6, 5, 4]` → `[4, 5, 6, 7, 8, 9]`. |
| Secuencia de tamaño impar / Odd-sized sequence | Sí / Yes | `test-sorting.R:11` | `[3, 1, 2]` → `[1, 2, 3]`. |
| Secuencia de tamaño par / Even-sized sequence | Sí / Yes | `test-sorting.R:12` | `[4, 2, 1, 3]` → `[1, 2, 3, 4]`. |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `test-sorting.R:13` | `[0, -5, 7, -2, 3]` → `[-5, -2, 0, 3, 7]`. |
| Dos elementos / Two elements | Sí / Yes | `test-sorting.R:14`–`test-sorting.R:16` | `[2, 1]`, `[1, 2]` y `[1, 1]`. |
| Negativos repetidos / Repeated negatives | Sí / Yes | `test-sorting.R:17` | `[-1, 0, -1]` → `[-1, -1, 0]`. |
| Un solo elemento / Single element | Sí / Yes | `test-sorting.R:18` | `[1]` → `[1]`. |
| Vacía / Empty | Sí / Yes | `test-sorting.R:19` | `numeric(0)` → `numeric(0)`, presente. |
| Entrada ausente / Absent input | Sí / Yes | `test-sorting.R:40`–`test-sorting.R:49` | `NULL` → `NULL`, separado de `numeric(0)`, `[0]` y `[-1]`. |
| Orden, longitud y frecuencias por caso | Sí / Yes | `helper-contract.R:25` | `expect_sorted_output` comprueba orden ascendente, longitud y multiconjunto. |
| Propiedad: la entrada del llamador no cambia | Sí / Yes | `test-sorting.R:33`–`test-sorting.R:38` | Sustituye la identidad de quick/heap, no observable en R. |
| Heap: padre ≥ hijos tras construir | Sí / Yes | `test-heap.R:26` | `heap_build` sobre tamaños impares, pares, con duplicados y negativos. |
| Heap: prefijo ≤ sufijo y sufijo ordenado tras cada extracción | Sí / Yes | `test-heap.R:34`–`test-heap.R:46` | Cada paso canjea la raíz y aplica `sift_down`; cubre un nodo con solo hijo izquierdo. |
| Árbol: `[1, 2]` rotación izquierda | Sí / Yes | `test-red-black.R:34` | Verifica invariantes tras cada inserción. |
| Árbol: `[3, 2, 1]` rotación derecha y colores | Sí / Yes | `test-red-black.R:35` | — |
| Árbol: `[3, 1, 2]` rotaciones combinadas | Sí / Yes | `test-red-black.R:36` | — |
| Árbol: `[1, 2, 3, 4, 5, 6, 7]` propagación | Sí / Yes | `test-red-black.R:37` | — |
| Árbol: inversa `[7, 6, 5, 4, 3, 2, 1]` | Sí / Yes | `test-red-black.R:38` | — |
| Árbol: `[2, 2, 1, 3, 2]` contadores | Sí / Yes | `test-red-black.R:39` y `test-red-black.R:62` | Suma de `count` igual a inserciones y nodo raíz con `count = 3`. |
| Árbol vacío | Sí / Yes | `test-red-black.R:43` | `rb_empty()` es `NULL`; in-order vacío. |
| Árbol: orden ABB, raíz negra, sin rojo-rojo, igual altura negra, sin rojo derecho | Sí / Yes | `test-red-black.R:23`–`test-red-black.R:32` | La lógica de invariantes vive en `test/`, no en `R/`. |

**ES — Mapa de agrupación:** `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`. Las cuatro operaciones forman **un contrato de ordenamiento compartido**; por eso sus casos de la tabla viven una sola vez en `test-sorting.R` y se aplican a los cuatro nombres de `sort_algorithms` (`helper-contract.R:9`). El heap y el árbol son unidades con invariantes propias y tienen archivo y grupo separados. `test-scaffold.R` es un residuo vacío del andamiaje: no aporta casos ni aserciones. El runner es `make test` → `testthat::test_local()`, que descubre los cuatro archivos y propaga cualquier fallo al proceso.

**EN — Grouping map:** `unit/variant → applicable cases → logical group → file/suite → runner`. The four operations form **one shared sorting contract**, so their table cases live once in `test-sorting.R` and are applied to the four names in `sort_algorithms` (`helper-contract.R:9`). The heap and the tree are units with their own invariants and have separate files and groups. `test-scaffold.R` is an empty scaffolding leftover: it contributes no cases or assertions. The runner is `make test` → `testthat::test_local()`, which discovers all four files and propagates any failure to the process.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Quick sort conserva $O(n^2)$ peor caso con pivote central determinista | Una entrada adversa concreta puede degradar el tiempo; la pila sigue acotada en $O(\log n)$ | La especificación admite mediana de tres o pivote aleatorio como alternativas del lector, no como garantías; no se añaden aquí para no ampliar el contrato. |
| Merge sort asigna $O(n\log n)$ de memoria acumulada | Presión de memoria en secuencias muy grandes | Es la variante top-down de referencia; una versión bottom-up con buffer único reduciría la asignación y sigue permitida por la especificación. |
| Las ayudas de la superficie de prueba no se exportan | Un consumidor externo del paquete no puede verificar invariantes internas | Es intencionado: la API de dominio son las cuatro operaciones. La suite las alcanza porque `test_local()` carga el espacio de nombres (Vía A). |
| `R CMD check` avisa de objetos sin documentación Rd | Solo afecta a la publicación como paquete en CRAN; no afecta a `make test` ni al contrato | El repositorio no exige `man/`; la documentación del módulo es este README. |
| `R CMD check` marca la licencia `MIT` sin archivo `LICENSE` | Metadato incompleto para CRAN | El manifiesto declara `MIT` y el repositorio no distribuye `LICENSE` en este módulo; no afecta a la ejecución. |

---

## 📝 Notas de implementación / Implementation Notes

**ES — Semántica de valor y copias:** R es *copy-on-modify*. `quick_sort` y `heap_sort` operan «in-place» sobre su copia local, de modo que el contrato de in-place se cumple en el sentido observable: el llamador conserva su vector y recibe el ordenado. No se fuerza una copia profunda extra porque los valores son `numeric`. `merge_sort_copy` usa `as.numeric(arr)` en el caso base para que cero y un elemento devuelvan un contenedor nuevo, y `rb_to_sequence` preasigna `numeric(total)`.

**EN — Value semantics and copies:** R is *copy-on-modify*. `quick_sort` and `heap_sort` work “in-place” on their local copy, so the in-place contract holds observably: the caller keeps its vector and receives the sorted one. No extra deep copy is forced because values are `numeric`. `merge_sort_copy` uses `as.numeric(arr)` at the base case so zero and one element return a new container, and `rb_to_sequence` preallocates `numeric(total)`.

**ES — Recursión e iteración:** quick y merge son recursivos; quick acota la pila a $O(\log n)$ recurriendo solo la partición menor, y merge baja hasta tamaño 0 o 1. R no garantiza optimización de llamada en cola (TCO), y el módulo no la necesita: el descenso del heap y la emisión del árbol son iterativos. `sift_down`, `heap_build` y `heap_sort` repiten el bucle de descenso en línea para no copiar el vector en cada paso.

**EN — Recursion and iteration:** quick and merge are recursive; quick bounds the stack to $O(\log n)$ by recursing only on the smaller partition, and merge bottoms out at size 0 or 1. R does not guarantee tail-call optimisation (TCO), and the module does not need it: heap descent and tree emission are iterative. `sift_down`, `heap_build`, and `heap_sort` repeat the descent loop inline to avoid copying the vector on each step.

**ES — Nodo propio y árbol:** `RedBlackNode` es una clase S4 con slots `key`, `count`, `color`, `left` y `right`; no hay `parent` porque la variante LLRB no lo usa. Las rotaciones fijan el color de `node` antes de guardarlo en `child` porque cada `@<-` devuelve una copia. La comprobación de invariantes vive en `tests/testthat/test-red-black.R` y lee los slots directamente; no existe un `is_valid()` opaco en `R/`.

**EN — Own node and tree:** `RedBlackNode` is an S4 class with `key`, `count`, `color`, `left`, and `right` slots; there is no `parent` because the LLRB variant does not use it. Rotations set `node`'s colour before storing it in `child` because every `@<-` returns a copy. Invariant checking lives in `tests/testthat/test-red-black.R` and reads the slots directly; there is no opaque `is_valid()` in `R/`.

**ES — Organización de pruebas:** los grupos son `sorting` (312 aserciones), `red-black` (86), `heap` (73) y `scaffold` (0), con 471 en total. El runner `make test` falla si no se ejecuta ninguna prueba, y cualquier fallo de `testthat` cambia el código de salida del proceso.

**EN — Test organisation:** the groups are `sorting` (312 assertions), `red-black` (86), `heap` (73), and `scaffold` (0), for 471 in total. The `make test` runner fails when no test runs, and any `testthat` failure changes the process exit code.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`r/core/algorithms/data_structures_basics/`](../data_structures_basics/) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`r/core/foundations/numbers/`](../../foundations/numbers/) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [S4 Classes in R](https://stat.ethz.ch/R-manual/R-patched/library/methods/html/Classes_Details.html) |

---

*[← Volver a Algoritmos Puros](../README.md) · [↑ Volver a Core](../../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
