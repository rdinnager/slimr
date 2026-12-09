#' Dataset of all recipes available in SLiM
#'
#' A Dataset containing all SLiM recipes found in the SLiM Manual
#'
#' @format A named list with 212 elements, one per recipe, each a single string
#'   of SLiM code. Names are recipe numbers, with a roman numeral for recipes in
#'   several parts (e.g. "4.1", "5.4_I").
#' @source The SLiM 6.0 recipes,
#'   \url{https://github.com/MesserLab/SLiM/releases/download/v6.0/SLiM_Recipes.zip},
#'   built by \code{data-raw/slim_recipes.R}
"slim_recipes"

#' Download and load herm.rdata file containing SNP data from Sandy Inland Mouse
#' Details can be found in the article at https://rdinnager.github.io/slimr/articles/Main_manuscript_example_v2.html
#'
#' @param file_name File name to download data file to. It is recommended to use the default.
#' @param download Should the file be downloaded? Default is `TRUE`. If `FALSE`, only the URL to
#' the file will be returned.
#'
#' @return A `genlight` object with SNP data
#' @export
#'
#' @examples
#' herm <- load_herm(download = FALSE)
#' herm
load_herm <- function(file_name = file.path(system.file(package = "slimr", "extdata"), "herm.rdata"),
                      download = TRUE) {

  if(!download) {
    return("https://figshare.com/ndownloader/files/43810926")
  }

  if(file.exists(file_name)) {
    return(readr::read_rds(file_name))
  } else {
    download.file("https://figshare.com/ndownloader/files/43810926",
                  file_name,
                  mode = "wb")
    return(readr::read_rds(file_name))
  }
}

#' Metadata for SLiM recipes converted to slimr format
#'
#' One row per SLiM 6.0 recipe. Each recipe is converted to slimr code by
#' \code{\link{as_slimr_script}()}; the converted scripts are installed in
#' \code{system.file("extdata/slim_recipes/converted", package = "slimr")} as
#' \code{recipe_<id>.R} files defining \code{recipe_<id>_script}, where
#' \code{<id>} is the recipe number with its dots replaced by underscores.
#'
#' @format A tibble with 212 rows and 8 variables:
#' \describe{
#'   \item{recipe_num}{Character. Recipe number (e.g., "4.1", "5.2.3", "5.4_I"), as in the names of \code{\link{slim_recipes}}}
#'   \item{recipe_title}{Character. Title of the recipe}
#'   \item{slim_version}{Character. SLiM release the recipe comes from ("6.0")}
#'   \item{features}{Character. Comma-separated feature tags, kept from the SLiM 5 conversion where the recipe kept its number and title; otherwise \code{NA}}
#'   \item{feature_list}{List. The feature tags as a character vector}
#'   \item{converted_date}{Date. When the converted script was generated}
#'   \item{test}{Character. How the package tests check the converted script against its original in SLiM: "compare" (same exit status and output), "exit" (same exit status only, because SLiM's output varies between runs with the same seed), "slow" (as "compare", run only with \code{TEST_RECIPES=all}) or "skip"}
#'   \item{test_note}{Character. Why a recipe is not compared in full}
#' }
#'
#' @details
#' The recipes cover a wide range of population genetics concepts including:
#' \itemize{
#'   \item Basic neutral simulations and demographic models
#'   \item Selection (directional, balancing, frequency-dependent, spatially varying)
#'   \item Population structure and migration
#'   \item Quantitative genetics and QTL models
#'   \item Sexual reproduction, recombination, and gene conversion
#'   \item Non-Wright-Fisher (nonWF) models with overlapping generations
#'   \item Spatial models with continuous space
#'   \item Tree-sequence recording
#'   \item Nucleotide-based models
#'   \item Multispecies models
#' }
#'
#' @source Converted from SLiM recipes available at \url{https://github.com/MesserLab/SLiM}
#'
#' @examples
#' # Load the metadata
#' data(slim_recipe_metadata)
#'
#' # View recipes by chapter
#' table(sub("\\..*", "", slim_recipe_metadata$recipe_num))
#'
#' # Find recipes with specific features
#' library(dplyr)
#' slim_recipe_metadata %>%
#'   filter(grepl("spatial", features)) %>%
#'   select(recipe_num, recipe_title)
#'
#' # Find recipes about selection
#' slim_recipe_metadata %>%
#'   filter(grepl("selection", features)) %>%
#'   select(recipe_num, recipe_title, features)
"slim_recipe_metadata"
