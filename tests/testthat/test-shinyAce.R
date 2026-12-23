context("shinyAce")

test_that("modes", {
  modes <- shinyAce::getAceModes()
  expect_true(is.character(modes))
  expect_true(length(modes) > 0)
  expect_true(sum(nchar(modes)) > 500)
})

test_that("themes", {
  themes <- shinyAce::getAceThemes()
  expect_true(is.character(themes))
  expect_true(length(themes) > 0)
  expect_true(sum(nchar(themes)) > 300)
})

test_that("is.empty", {
  expect_true(is.empty(NULL))
  expect_true(is.empty(NA))
  expect_true(is.empty(c()))
  expect_true(is.empty(""))
  expect_true(is.empty(" "))
  expect_true(is.empty(c(" ", " ")))
  expect_true(is.empty(list()))
  expect_true(is.empty(list(a = "", b = "")))
})

test_that("aceEditor attaches htmlDependencies", {
  ui <- aceEditor("myEditor")
  deps <- htmltools::findDependencies(ui)
  dep_names <- vapply(deps, function(d) d$name, character(1))

  expect_equal(dep_names, c("ace-editor", "shinyAce"))
  expect_equal(deps[[1]]$script, c("ace.js", "ext-language_tools.js", "ext-searchbox.js"))
  expect_true(deps[[1]]$all_files)
  expect_equal(deps[[2]]$script, "shinyAce.js")
  expect_equal(deps[[2]]$stylesheet, "shinyAce.css")
  expect_false(deps[[2]]$all_files)

  rendered <- htmltools::renderTags(ui)
  expect_length(rendered$dependencies, 2)
  expect_false(grepl("shinyAce/ace/ace\\.js", rendered$head))

  resolved <- lapply(htmltools::resolveDependencies(deps), shiny::createWebDependency)
  expect_length(resolved, 2)
  expect_true(all(vapply(resolved, function(d) !is.null(d$src$href), logical(1))))
})

test_that("aceEditor attaches code-jump dependency when code_hotkeys is set", {
  ui <- aceEditor(
    "myEditor",
    code_hotkeys = list("r", list(run_key = "Ctrl-Enter"))
  )
  deps <- htmltools::findDependencies(ui)
  dep_names <- vapply(deps, function(d) d$name, character(1))

  expect_equal(dep_names, c("ace-editor", "shinyAce", "shinyAce-code-jump-r"))
  expect_equal(deps[[3]]$script, "code-jump-r.js")
})

test_that("aceEditor dependencies copy cleanly with save_html", {
  tmp_html <- tempfile(fileext = ".html")
  tmp_lib <- tempfile()
  on.exit(unlink(c(tmp_html, tmp_lib), recursive = TRUE), add = TRUE)

  ui <- aceEditor("myEditor")
  htmltools::save_html(ui, file = tmp_html, libdir = tmp_lib)

  ace_dir <- file.path(tmp_lib, "ace-editor-1.3.0")
  sa_dir <- file.path(tmp_lib, paste0("shinyAce-", utils::packageVersion("shinyAce")))

  expect_true(file.exists(file.path(ace_dir, "ace.js")))
  expect_true(file.exists(file.path(ace_dir, "ext-language_tools.js")))
  expect_true(file.exists(file.path(ace_dir, "ext-searchbox.js")))
  expect_true(file.exists(file.path(sa_dir, "shinyAce.js")))
  expect_true(file.exists(file.path(sa_dir, "shinyAce.css")))
  expect_false(dir.exists(file.path(sa_dir, "ace")))
})
