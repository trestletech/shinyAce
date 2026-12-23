addShinyAceDependencies <- function(tag, code_hotkeys = NULL) {
  pkg_version <- as.character(utils::packageVersion("shinyAce"))

  deps <- list(
    htmltools::htmlDependency(
      name = "ace-editor",
      version = "1.3.0",
      src = "www/ace",
      script = c("ace.js", "ext-language_tools.js", "ext-searchbox.js"),
      package = "shinyAce",
      all_files = TRUE
    ),
    htmltools::htmlDependency(
      name = "shinyAce",
      version = pkg_version,
      src = "www",
      script = "shinyAce.js",
      stylesheet = "shinyAce.css",
      package = "shinyAce",
      all_files = FALSE
    )
  )

  if (!is.empty(code_hotkeys)) {
    cfile <- paste0("code-jump-", code_hotkeys[[1]], ".js")
    if (nzchar(system.file("www/code", cfile, package = "shinyAce"))) {
      deps <- c(
        deps,
        list(
          htmltools::htmlDependency(
            name = paste0("shinyAce-code-jump-", code_hotkeys[[1]]),
            version = pkg_version,
            src = "www/code",
            script = cfile,
            package = "shinyAce",
            all_files = FALSE
          )
        )
      )
    }
  }

  htmltools::attachDependencies(tag, deps, append = TRUE)
}
