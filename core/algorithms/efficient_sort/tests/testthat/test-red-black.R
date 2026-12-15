# Invariantes LLRB tras cada inserción completa.
# Inspectores: los slots S4 de RedBlackNode (key, count, color, left, right);
# el árbol es su raíz y NULL es el árbol vacío. Colores esperados: "RED"/"BLACK".

is_red <- function(node) !is.null(node) && identical(node@color, "RED")

# Devuelve la altura negra o NA si alguna invariante falla; `info` acumula el motivo.
check_node <- function(node, lower, upper, state) {
  if (is.null(node)) return(1)
  if (!(node@key > lower && node@key < upper)) state$errors <- c(state$errors, "BST order")
  if (!(node@count >= 1)) state$errors <- c(state$errors, "positive count")
  state$total <- state$total + node@count
  if (is_red(node) && (is_red(node@left) || is_red(node@right))) {
    state$errors <- c(state$errors, "red-red")
  }
  if (is_red(node@right)) state$errors <- c(state$errors, "red right link")
  lh <- check_node(node@left, lower, node@key, state)
  rh <- check_node(node@right, node@key, upper, state)
  if (lh != rh) state$errors <- c(state$errors, "black height")
  lh + if (is_red(node)) 0 else 1
}

expect_llrb_valid <- function(tree, inserted, label) {
  state <- new.env()
  state$errors <- character(0)
  state$total <- 0
  if (!is.null(tree) && is_red(tree)) state$errors <- c(state$errors, "black root")
  check_node(tree, -Inf, Inf, state)
  expect_contract(state$errors, character(0), label, "tree invariants should hold after insertion")
  expect_contract(state$total, length(inserted), label, "sum of counts should equal insertions")
  expect_contract(rb_to_sequence(tree), sort(inserted), label, "in-order should be the sorted insertions")
}

tree_cases <- list(
  left_rotation = c(1, 2),
  right_rotation = c(3, 2, 1),
  combined_rotations = c(3, 1, 2),
  propagation = c(1, 2, 3, 4, 5, 6, 7),
  reverse_propagation = c(7, 6, 5, 4, 3, 2, 1),
  counts = c(2, 2, 1, 3, 2)
)

test_that("Red-black tree starts empty", {
  expect_null(rb_empty(), info = "empty tree should be represented by NULL")
  expect_contract(rb_to_sequence(rb_empty()), numeric(0), "RedBlack empty", "empty tree in-order should be empty")
})

for (case in names(tree_cases)) {
  local({
    label <- paste("RedBlack", case)
    standard_input <- tree_cases[[case]]
    test_that(label, {
      tree <- rb_empty()
      for (i in seq_along(standard_input)) {
        tree <- rb_insert(tree, standard_input[i])
        expect_llrb_valid(tree, standard_input[1:i], paste0(label, " insertion ", i))
      }
    })
  })
}

test_that("RedBlack counts keep duplicates in a single node", {
  tree <- rb_empty()
  for (value in c(2, 2, 1, 3, 2)) tree <- rb_insert(tree, value)
  if (is.null(tree)) fail("RedBlack counts: tree should not be empty after insertions")
  req <- !is.null(tree)
  if (!req) return()
  expect_contract(tree@key, 2, "RedBlack counts", "root key should be 2")
  expect_contract(tree@count, 3, "RedBlack counts", "root count should be 3")
})

test_that("rb_insert on a node initialised by red_black_node_init is red with count 1", {
  node <- red_black_node_init(5)
  if (is.null(node)) fail("RedBlack node: red_black_node_init should return a node")
  if (is.null(node)) return()
  expect_contract(c(node@key, node@count, node@color), c("5", "1", "RED"), "RedBlack node", "new node should be red with count 1")
})
