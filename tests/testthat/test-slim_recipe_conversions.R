## The converted SLiM recipes in inst/extdata/slim_recipes/converted are made by
## data-raw/slim_recipes.R. These tests check that they are in step with the
## converter, and (with TEST_RECIPES=true, or TEST_RECIPES=all to include the
## slow ones) that each runs in SLiM with the same output as its original.

recipe_file <- function(recipe_num) {
  system.file("extdata", "slim_recipes", "converted",
              paste0("recipe_", gsub(".", "_", recipe_num, fixed = TRUE), ".R"),
              package = "slimr")
}

load_converted_recipe <- function(recipe_num) {
  env <- new.env(parent = globalenv())
  suppressWarnings(sys.source(recipe_file(recipe_num), envir = env))
  get(paste0("recipe_", gsub(".", "_", recipe_num, fixed = TRUE), "_script"), envir = env)
}

## run SLiM on a script text with seed 1, in a fresh folder holding the recipe
## resource files; returns the exit status and the output
run_slim_text <- function(text) {
  dir <- withr::local_tempdir(.local_envir = parent.frame())
  file.copy(list.files(system.file("extdata", "recipe_resources", package = "slimr"),
                       full.names = TRUE), dir)
  writeLines(text, file.path(dir, "script.slim"))
  res <- processx::run(get_slim_call()$call, c("-s", "1", "script.slim"),
                       wd = dir, error_on_status = FALSE)
  list(status = res$status, stdout = res$stdout)
}

meta <- slim_recipe_metadata

test_that("there is a converted file for every recipe", {
  expect_setequal(meta$recipe_num, names(slim_recipes))
  expect_true(all(nzchar(vapply(meta$recipe_num, recipe_file, ""))))
})

test_that("the converted recipes match what the converter makes now", {
  for (num in meta$recipe_num) {
    shipped <- as_slim_text(load_converted_recipe(num))
    now <- as_slim_text(as_slimr_script(slim_get_recipe(num)))
    ## both give resource files as paths in the installed package
    expect_identical(shipped, now, info = num)
  }
})

test_that("converted recipes run in SLiM like their originals", {
  skip_on_cran()
  skip_if_slim_not_installed()
  skip_if_not(Sys.getenv("TEST_RECIPES") %in% c("true", "all"),
              "Set TEST_RECIPES=true (or all) to run the SLiM recipes")
  run_slow <- Sys.getenv("TEST_RECIPES") == "all"

  for (i in seq_len(nrow(meta))) {
    num <- meta$recipe_num[i]
    mode <- meta$test[i]
    if (mode == "skip" || (mode == "slow" && !run_slow)) next
    original <- run_slim_text(slim_get_recipe(num))
    converted <- run_slim_text(as_slim_text(load_converted_recipe(num)))
    expect_identical(converted$status, original$status, info = num)
    if (mode %in% c("compare", "slow")) {
      expect_identical(converted$stdout, original$stdout, info = num)
    }
  }
})
