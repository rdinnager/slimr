## Build slimr's copy of the SLiM recipes from the SLiM 6.0 release.
##
## Writes
##   data/slim_recipes.rda              the original recipe text, one element per recipe
##   data/slim_recipe_metadata.rda      one row per recipe, with how its test runs
##   inst/extdata/recipe_resources/     the data files some recipes read
##   inst/extdata/slim_recipes/converted/recipe_<id>.R
##                                      each recipe converted to slimr code by
##                                      as_slimr_script() and reconstruct()
##
## Run from the package root:  Rscript data-raw/slim_recipes.R
## The converted files are generated: fix the converter, not the files, then
## run this again. tests/testthat/test-slim_recipe_conversions.R checks that
## they match what the converter produces now, and (with TEST_RECIPES=true)
## that each runs in SLiM with the same output as its original.

devtools::load_all(".")

slim_release <- "6.0"
src <- "data-raw/SLiM_Recipes"

if (!dir.exists(src)) {
  zip_file <- tempfile(fileext = ".zip")
  utils::download.file(paste0("https://github.com/MesserLab/SLiM/releases/download/v",
                              slim_release, "/SLiM_Recipes.zip"),
                       zip_file, mode = "wb")
  utils::unzip(zip_file, exdir = "data-raw")
}

## write through a temporary file in the same folder, so an error never leaves
## a half-written file behind
write_safely <- function(lines, path) {
  tmp <- paste0(path, ".tmp")
  writeLines(lines, tmp, useBytes = TRUE)
  stopifnot(file.size(tmp) > 0)
  file.rename(tmp, path)
}

## ---- recipe identifiers ----------------------------------------------------

files <- list.files(src, "^Recipe .*[.]txt$")

## "Recipe 5.4 - The Gravel et al. (2011) model of human evolution I.txt"
## -> number "5.4", roman numeral "I"; recipe_num "5.4_I", id "5_4_I"
parts <- regmatches(files, regexec("^Recipe ([0-9.]+) - (.*)[.]txt$", files))
number <- vapply(parts, `[`, "", 2)
title <- vapply(parts, `[`, "", 3)
roman <- vapply(regmatches(title, regexec(" (I|II|III|IV|V|VI|VII|VIII|IX|X)( [(].*[)])?$", title)),
                function(x) if (length(x)) x[2] else "", "")
recipe_num <- ifelse(nzchar(roman), paste0(number, "_", roman), number)
stopifnot(!anyDuplicated(recipe_num))

num_parts <- do.call(rbind, lapply(strsplit(number, ".", fixed = TRUE),
                                   function(x) as.integer(c(x, 0, 0)[1:3])))
ord <- order(num_parts[, 1], num_parts[, 2], num_parts[, 3],
             match(roman, c("", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X")))
files <- files[ord]; title <- title[ord]; recipe_num <- recipe_num[ord]
recipe_id <- gsub(".", "_", recipe_num, fixed = TRUE)

recipe_text <- lapply(file.path(src, files),
                      function(f) paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n"))

## ---- data/slim_recipes.rda ----------------------------------------------------

slim_recipes <- stats::setNames(recipe_text, recipe_num)
tmp <- "data/slim_recipes.rda.tmp"
save(slim_recipes, file = tmp, compress = "bzip2", version = 2)
file.rename(tmp, "data/slim_recipes.rda")

## ---- resource files -------------------------------------------------------------

resources <- list.files(src, full.names = TRUE)
resources <- resources[!grepl("^Recipe |^_README", basename(resources))]
file.copy(resources, "inst/extdata/recipe_resources", overwrite = TRUE)

## a string literal naming a resource file becomes the file's path in the
## installed package
use_package_resources <- function(code) {
  for (res in basename(resources)) {
    code <- gsub(paste0('"[^"]*', gsub(".", "[.]", res, fixed = TRUE), '"'),
                 paste0('r_inline(system.file("extdata", "recipe_resources", "', res,
                        '", package = "slimr"))'),
                 code)
  }
  code
}

## ---- converted recipes ------------------------------------------------------------

out_dir <- "inst/extdata/slim_recipes/converted"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
unlink(list.files(out_dir, full.names = TRUE))

for (i in seq_along(recipe_num)) {
  script <- as_slimr_script(recipe_text[[i]])
  code <- use_package_resources(reconstruct(script))
  name <- paste0("recipe_", recipe_id[i], "_script")
  write_safely(c(paste0("## SLiM ", slim_release, " recipe ", number[ord][i], ": ", title[i]),
                 "## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.",
                 "## Do not edit by hand.",
                 "",
                 paste0(name, " <- ", code),
                 "",
                 paste0('attr(', name, ', "original_slim") <- slimr::slim_get_recipe("',
                        recipe_num[i], '")')),
               file.path(out_dir, paste0("recipe_", recipe_id[i], ".R")))
}

## ---- data/slim_recipe_metadata.rda ---------------------------------------------------

## How each recipe's test runs (tests/testthat/test-slim_recipe_conversions.R).
## "compare": the original and the converted recipe must give the same exit
##   status and the same output with the same seed.
## "exit": the same exit status only, because SLiM's output for these varies
##   between runs with the same seed.
## "slow": runs longer than about a minute; tested only with TEST_RECIPES=all.
## "skip": needs something outside the recipe.
test_mode <- c(
  "10_7" = "skip: draws plots in SLiMgui",
  "13_5" = "skip: draws plots in SLiMgui",
  "13_6" = "skip: draws plots in SLiMgui",
  "13_7" = "skip: draws plots in SLiMgui",
  "13_15" = "skip: draws plots in SLiMgui",
  "14_14" = "skip: draws plots in SLiMgui",
  "15_15" = "skip: draws plots in SLiMgui",
  "14_3_II" = "skip: reads ms.txt, written by recipe 14.3 I",
  "14_5" = "skip: needs the constant mu given on the command line",
  "14_7" = "skip: runs Rscript",
  "16_2" = "skip: reads mating.txt, which is not distributed with the recipes",
  "18_8_II" = "skip: reads a .trees file made by the recipe's Python script",
  "18_9_II" = "skip: reads a .trees file made by the recipe's Python script",
  "19_12" = "skip: reads the hs37d5 chromosome 22 FASTA file",
  "13_9_IV" = "exit: output varies between runs with the same seed",
  "13_10" = "exit: output varies between runs with the same seed",
  "15_8" = "exit: output varies between runs with the same seed",
  "15_9" = "exit: output varies between runs with the same seed"
)
slow <- c("5_3_4", "8_3_4", "8_3_5", "9_11", "9_12", "13_11", "13_13", "14_12", "14_13",
          "16_10", "17_6", "18_4_I", "18_11", "19_5", "19_7", "19_9", "19_11", "20_6", "20_8")
test_mode[slow] <- "slow: runs longer than a minute"
stopifnot(all(names(test_mode) %in% recipe_id))

mode <- ifelse(recipe_id %in% names(test_mode), test_mode[recipe_id], "compare")

## keep the hand-written feature tags of the SLiM 5 conversion where the recipe
## kept its number and title
old <- new.env()
load("data/slim_recipe_metadata.rda", envir = old)
old <- old$slim_recipe_metadata
if ("recipe_title" %in% names(old)) {
  key_old <- paste(old$recipe_num, old$recipe_title)
  key_new <- paste(recipe_num, title)
  features <- old$features[match(key_new, key_old)]
} else {
  features <- old$features[match(recipe_num, old$recipe_num)]
}

slim_recipe_metadata <- tibble::tibble(
  recipe_num = recipe_num,
  recipe_title = title,
  slim_version = slim_release,
  features = features,
  feature_list = lapply(strsplit(ifelse(is.na(features), "", features), ","),
                        function(x) trimws(x[nzchar(x)])),
  converted_date = Sys.Date(),
  test = sub(":.*$", "", mode),
  test_note = ifelse(grepl(":", mode), sub("^[^:]*: ", "", mode), NA_character_)
)
tmp <- "data/slim_recipe_metadata.rda.tmp"
save(slim_recipe_metadata, file = tmp, compress = "bzip2", version = 2)
file.rename(tmp, "data/slim_recipe_metadata.rda")

message(length(recipe_num), " recipes written; ",
        sum(!is.na(features)), " kept their feature tags")
