#' Extract data produced by SLiM
#'
#' This function takes output produced from a \code{slimr_script} which uses
#' \code{\link{r_output}}, and converts it into a \code{tibble}
#'
#' @param output Character vector produced from SLiM run.
#'
#' @return A \code{tibble} with four columns:
#' \describe{
#' \item{generation}{A vector of generations where output was produced.}
#' \item{name}{Names of the output data.}
#' \item{expression}{The SLiM expression used to generate the output.}
#' \item{data}{The raw data output from SLiM as a character vector.}
#' }
#' @export
#'
#' @examples
#' if(slim_is_avail()) {
#'   test_sim <- slim_script(
#'     slim_block_init_minimal(),
#'     slim_block_add_subpops(1, 100),
#'     slim_block(1, 20, late(), {
#'       r_output(p1$size(), "MS", do_every = 10)
#'     })
#'   ) %>%
#'     slim_run(simple = TRUE)
#'   slim_extract_output_data(test_sim$output)
#' }
slim_extract_output_data <- function(output) {

  slim_process_output(output, data_only = TRUE)

}

#' Convert output data from a slimr_results object to a tibble
#'
#' This function tries to automate the process of converting
#' output in the \code{slimr_results} object returned by
#' \code{\link{slim_run}} function into usable data in the
#' form of a \code{tibble}. If this process fails you will
#' end up with the data as a character string, and you will
#' have to manually convert this into something you can use.
#'
#' @param dat A \code{slimr_results} object to extract data from.
#' You can alternatively specify the \code{output_data} from the \code{slimr_results}
#' directly in this parameter.
#' @param generations For what generations do you want to extract data?
#' Default is all generations that have data. The special value \code{0}
#' can be used to specify just the most recent generation in the data.
#'
#' @return A tibble with three columns, name: the name of the outputs,
#' generation: the generations of the outputs, and data: the outputs as converted data.
#' This final column will be a list column, where each element will usually
#' be a vector or a tibble, depending on what kind of data was returned
#' by the simulation.
#'
#' @export
#' @examples
#' if(slim_is_avail()) {
#'   test_sim <- slim_script(
#'     slim_block_init_minimal(),
#'     slim_block_add_subpops(1, 100),
#'     slim_block(1, 20, late(), {
#'       r_output(sim.outputFull(), "out", do_every = 10)
#'     })
#'   ) %>%
#'     slim_run()
#'   slim_results_to_data(test_sim)
#' }
slim_results_to_data <- function(dat, generations = NULL) {

  if(inherits(dat, "slimr_results")) {
    dat <- dat$output_data
  }

  if(!is.null(generations)) {
    if(length(generations) == 1 && generations == 0) {
      generations <- max(dat$generation, na.rm = TRUE)
    }
    dat <- dat %>%
      dplyr::filter(.data$generation %in% generations)
  }

  res_dat <- dat %>%
    dplyr::mutate("ord" := seq_len(dplyr::n())) %>%
    dplyr::group_by(.data$type, .data$expression) %>%
    dplyr::group_modify(~slim_extract_to_data(.x, unlist(.y$type[1]))) %>%
    dplyr::ungroup() %>%
    dplyr::arrange(.data$ord) %>%
    dplyr::select(-"ord")

  return(res_dat)

}

slim_extract_to_data <- function(dat, type) {

  if(type == "slim_output") {
    first_line <- readr::read_lines(I(dat$data[[1]]),
                                    n_max = 1L) %>%
      stringr::str_split(" ") %>%
      .[[1]]

    output_type <- first_line[4]

    res <- switch(output_type,
                  A = purrr::map(purrr::transpose(dat),
                                 ~slim_extract_full(.x,
                                                          type = "full_individual",
                                                          join = FALSE)),
                  HS = purrr::map(purrr::transpose(dat),
                                  ~slim_extract_genome(.x,
                                                       type = "full",
                                                       join = FALSE))
                  )

  } else {
    res <- slim_to_Rob(dat$data, type)
  }

  #print(dplyr::glimpse(res))

  dat <- dat %>%
    dplyr::mutate("data" := res)

  if(type == "slim_nucleotides") {
    assert_package("Biostrings", install = "BiocManager::install")
    if(any(stringr::str_detect(dat$name, "_subpops"))) {
      name_name <- dat$name[stringr::str_which(dat$name, "_subpops")][1]
      seq_name <- stringr::str_remove(name_name, "_subpops")
      subpops <- dat %>%
        dplyr::filter(.data$name == name_name) %>%
        dplyr::pull(.data$data)
    } else {
      seq_name <- dat$name[1]
      subpops <- rep("1", length(dat$data[1]))
    }

    seq_dat <- dat %>%
      dplyr::filter(.data$name == seq_name)

    dna <- purrr::map(seq_dat %>%
                        dplyr::pull(.data$data),
                      ~ Biostrings::DNAStringSet(.x))

    dat <- seq_dat %>%
      dplyr::mutate("data" := dna,
                    "subpops" = subpops)

  }

  if(type == "slim_nucleotides_both") {
    assert_package("Biostrings", install = "BiocManager::install")
    if(any(stringr::str_detect(dat$name, "_subpops"))) {
      name_name <- dat$name[stringr::str_which(dat$name, "_subpops")][1]
      seq_name <- stringr::str_remove(name_name, "_subpops")
      subpops <- dat %>%
        dplyr::filter(.data$name == name_name) %>%
        dplyr::pull(.data$data)
      subpops <- rep(subpops, each = 2)
    } else {
      seq_name <- dat$name[1]
      subpops <- NULL
    }

    seq_dat <- dat %>%
      dplyr::filter(.data$name == seq_name)

    dna <- purrr::map(seq_dat %>%
                        dplyr::pull(.data$data),
                      ~ Biostrings::DNAStringSet(.x))

    dat <- seq_dat %>%
      dplyr::mutate("data" := dna,
                    "subpops" = subpops)

  }

  if(type == "slim_snp") {

    if(any(stringr::str_detect(dat$name, "_subpops"))) {
      name_name <- dat$name[stringr::str_which(dat$name, "_subpops")][1]
      seq_name <- stringr::str_remove(name_name, "_subpops")
      subpops <- dat %>%
        dplyr::filter(.data$name == name_name) %>%
        dplyr::pull(.data$data)
    } else {
      seq_name <- dat$name[1]
      subpops <- NULL
    }

    pos_dat <- dat %>%
      dplyr::filter(.data$name == paste0(seq_name, "_pos")) %>%
      dplyr::pull(.data$data)

    seq_dat <- dat %>%
      dplyr::filter(.data$name == seq_name)

    snp <- purrr::map(seq_dat %>%
                        dplyr::pull(.data$data),
                      ~ slim_make_snp_matrix(.x))

    dat <- seq_dat %>%
      dplyr::mutate("data" := snp,
                    "pos" := pos_dat,
                    "subpops" = subpops)

  }

  dat
}

slim_to_Rob <- function(dat, type) {
  dat_res <- stringr::str_split(dat, " ")
  # dat_res <- switch(type,
  #                   )
  dat_res
}

slim_make_snp_matrix <- function(dat) {

  ninds <- as.numeric(dat[1])
  nsnps <- as.numeric(dat[2])

  snp_mat <- matrix(as.numeric(as.logical(dat[c(-1, -2)])),
                    nrow = ninds * 2,
                    ncol = nsnps,
                    byrow = TRUE)

  snp_mat <- rowsum(snp_mat,
                    rep(1:ninds, each = 2),
                    reorder = FALSE)

  snp_mat

}


#' Extract Elements from SLiM's outputFull()
#'
#' Reads the text written by \code{outputFull()} (or \code{outputIndividuals()}) in
#' SLiM 6 into tables.
#'
#' @param output_full A tibble of output data, as in the \code{output_data} element of a
#' \code{slimr_results} object, whose \code{data} column holds the results of calls to
#' \code{outputFull()} in SLiM.
#' @param type Which type of data to return: "mutations", "individuals", "genomes"
#' (or its synonym "haplosomes"), "populations", "traits", "chromosomes", "coordinates",
#' "sexes" or "ages", or "full_individual" for individuals, haplosomes and mutations
#' together.
#' @param join If asking for multiple output types, should they be joined into one tibble
#' (\code{join = TRUE}) or left as separate tibbles returned in a list (\code{join = FALSE})?
#' Individuals and haplosomes are joined by \code{unique_ind_id}, haplosomes and mutations by
#' \code{chromosome} and \code{mut_id} (which needs \code{expand_mutations = TRUE}, and is
#' switched on automatically when both are requested).
#' @param expand_mutations If asking for "genomes" output, should each mutation get its own row
#' (\code{expand_mutations = TRUE}) or be left as a vector of mutation ids in a list column
#' (\code{expand_mutations = FALSE})? Haplosomes carrying no mutations keep one row, with
#' \code{mut_id} \code{NA}.
#'
#' @details Mutation tables hold one row per mutation per chromosome, with the per-trait values
#' \code{effect_size}, \code{dominance} and \code{hemizygous_dominance}. In models with more than one
#' trait these columns are suffixed with the trait name (for example \code{effect_size_height}); in
#' output from \code{outputHaplosomes()}, which does not name traits, with the trait's position.
#' Individual tables hold each individual's trait \code{offset} (likewise suffixed in multi-trait
#' models), and spatial positions, ages and pedigree ids when the output includes them.
#'
#' @return A tibble, or a list of tibbles.
#' @export
#'
#' @examples
#' if(slim_is_avail()) {
#'   test_sim <- slim_script(
#'     slim_block_init_minimal(mutation_rate = 1e-6),
#'     slim_block_add_subpops(1, 100),
#'     slim_block(1, 20, late(), {
#'       r_output(sim.outputFull(), "out", do_every = 10)
#'     })
#'   ) %>%
#'     slim_run()
#'   slim_extract_full(test_sim$output_data, type = "mutations")
#' }
slim_extract_full <- function(output_full, type = c("mutations", "individuals",
                                                    "genomes", "haplosomes",
                                                    "populations", "traits", "chromosomes",
                                                    "coordinates", "sexes", "ages",
                                                    "full_individual"),
                              join = TRUE,
                              expand_mutations = FALSE) {

  if (length(type) == 1) {
    type <- match.arg(type)
    if (type == "full_individual") {
      type <- c("individuals", "genomes", "mutations")
    }
  } else {
    type <- type[type != "full_individual"]
  }
  type[type == "haplosomes"] <- "genomes"

  slim_extract_tables(output_full, type, join, expand_mutations,
                      classes = c("slimr_outputFull_joined", "slimr_outputFull_list"))

}

#' Extract Elements from SLiM's outputHaplosomes()
#'
#' @param output A tibble of output data, as in the \code{output_data} element of a
#' \code{slimr_results} object, whose \code{data} column holds the results of calls to
#' \code{outputHaplosomes()} in SLiM 6.
#' @param type Which type of data to return: "mutations", "genomes" (or its synonym
#' "haplosomes"), or "full" for both.
#' @param join If asking for both, should they be joined into one tibble (\code{join = TRUE})
#' or left as separate tibbles returned in a list (\code{join = FALSE})? Joining needs
#' \code{expand_mutations = TRUE}, which is switched on automatically.
#' @param expand_mutations Should each mutation carried by a haplosome get its own row
#' (\code{expand_mutations = TRUE}) or be left as a vector of mutation ids in a list column
#' (\code{expand_mutations = FALSE})?
#'
#' @details Haplosomes are identified by the individual they belong to (\code{unique_ind_id})
#' and their position within it (\code{haplosome}). See \code{\link{slim_extract_full}} for the
#' mutation columns.
#'
#' @return A tibble, or a list of tibbles.
#' @export
#'
#' @examples
#' if(slim_is_avail()) {
#'   test_sim <- slim_script(
#'     slim_block_init_minimal(mutation_rate = 1e-6),
#'     slim_block_add_subpops(1, 100),
#'     slim_block(1, 20, late(), {
#'       r_output(p1.individuals.haplosomes.outputHaplosomes(), "out", do_every = 10)
#'     })
#'   ) %>%
#'     slim_run()
#'   slim_extract_genome(test_sim$output_data, type = "mutations")
#' }
slim_extract_genome <- function(output, type = c("mutations",
                                                 "genomes",
                                                 "haplosomes",
                                                 "full"),
                                join = TRUE,
                                expand_mutations = FALSE) {

  if (length(type) == 1) {
    type <- match.arg(type)
    if (type == "full") {
      type <- c("genomes", "mutations")
    }
  } else {
    type <- type[type != "full"]
  }
  type[type == "haplosomes"] <- "genomes"

  slim_extract_tables(output, type, join, expand_mutations,
                      classes = c("slimr_genome_output_joined", "slimr_genome_output_list"))

}

slim_join_keys <- c("generation", "unique_ind_id", "chromosome", "chromosome_type", "mut_id")

slim_extract_tables <- function(output, type, join, expand_mutations, classes) {

  if (join && length(type) > 1 && all(c("genomes", "mutations") %in% type)) {
    expand_mutations <- TRUE
  }

  parsed <- lapply(output$data, slim_parse_text)
  generation <- output$generation
  if (is.null(generation)) {
    generation <- vapply(parsed, function(p) as.numeric(p$header$tick), numeric(1))
  }

  get_one <- function(type) {
    tabs <- Map(function(p, g) {
      tab <- slim_extract_type(p, type, expand_mutations)
      if (is.null(tab)) return(NULL)
      dplyr::bind_cols(dplyr::tibble(generation = rep(g, nrow(tab))), tab)
    }, parsed, generation)
    dplyr::bind_rows(tabs)
  }

  dat <- lapply(type, get_one)
  names(dat) <- type

  if (length(dat) == 1) {
    dat <- dat[[1]]
    class(dat) <- c(classes[1], class(dat))
    return(dat)
  }

  if (join) {
    dat <- Reduce(function(x, y) {
      keys <- intersect(intersect(names(x), names(y)), slim_join_keys)
      if (length(setdiff(keys, "generation")) == 0) {
        rlang::abort(c("These output types share no key to join them by.",
                       "i" = "Use `join = FALSE` to get them as a list."))
      }
      dplyr::left_join(x, y, by = keys, relationship = "many-to-many")
    }, dat)
    class(dat) <- c(classes[1], class(dat))
  } else {
    class(dat) <- c(classes[2], class(dat))
  }

  dat

}

slim_extract_type <- function(parsed, type, expand_mutations) {

  id_cols <- c("unique_ind_id", "pop_id", "ind_id")

  need_individuals <- function(cols, what) {
    ind <- parsed$individuals
    if (is.null(ind)) {
      rlang::abort("This output has no individuals; it was not written by outputFull() or outputIndividuals().")
    }
    if (!all(cols %in% names(ind))) {
      rlang::abort(paste0("This output has no ", what, "."))
    }
    ind[, c(id_cols, cols)]
  }

  dat <- switch(type,
                coordinates = {
                  cols <- intersect(c("x", "y", "z"), names(parsed$individuals))
                  if (length(cols) == 0) cols <- "x"
                  need_individuals(cols, "spatial positions")
                },
                sexes = need_individuals("sex", "sexes"),
                ages = need_individuals("age", "ages (only nonWF models output ages)"),
                slim_parsed_table(parsed, type))

  if (type == "genomes" && !is.null(dat)) {
    if (expand_mutations) {
      dat <- tidyr::unnest_longer(dat, col = "mut_list", values_to = "mut_id",
                                  indices_include = FALSE, keep_empty = TRUE)
    }
  }

  dat
}


slim_extract_individuals <- function(output_data, format = c("genlight", "tibble")) {

  format <- match.arg(format)

  if(inherits(output_data, "slimr_results")) {
    output_data <- output_data$output_data
  }

  dat <- purrr::pmap_dfr(list(output_data$expression, output_data$data, output_data$generation),
                        ~slim_extract_individuals_one(..1, ..2, ..3)) %>%
    dplyr::select("generation", dplyr::everything())

  if(format == "genlight") {
    assert_package("adegenet")

    alleles <- dat %>%
      dplyr::select(dplyr::all_of(c("ind_id", "mut_id"))) %>%
      dplyr::group_by(.data$ind_id, .data$mut_id)

    dat_gen <- methods::new("genlight", gen = dat %>%
                   dplyr::select(dplyr::starts_with("i", ignore.case = FALSE)) %>%
                   as.matrix() %>%
                     t(),
                   position = dat$POS,
                   loc.names = dat$MID,
                   other = dat %>%
                     dplyr::select("generation", "S":"MULTIALLELIC"))
    adegenet::pop(dat_gen) <- dat$pop_id
    dat <- dat_gen
  }

  dat

}

slim_extract_individuals_one <- function(expression, data, generation) {
  if(any(stringr::str_detect(expression, "outputVCF"))) {
    dat <- read_VCF(data)
  } else {
    if(any(stringr::str_detect(expression, "outputFull"))) {
      dat <- slim_extract_full(dplyr::tibble(generation = generation,
                                                   expression = expression,
                                                   data = data),
                                     c("individuals", "genomes", "mutations"),
                                     join = TRUE, expand_mutations = TRUE)
    } else {
      rlang::abort(glue::glue("slimr currently doesn't support extracting individual data produced by {expression}"))
    }
  }

  dat

}

read_VCF <- function(string) {
  all_lines <- readr::read_lines(string)
  meta <- stringr::str_detect(all_lines, stringr::regex("^#"))
  meta_rle <- rle(meta)

  n_pos <- sum(meta_rle$values)

  dat_indices <- matrix(cumsum(meta_rle$lengths),
                         nrow = n_pos, byrow = TRUE)

  meta_indices <- cbind(c(1L, dat_indices[-n_pos, 2] + 1L), dat_indices[ , 1] - 1L)

  pops <- stringr::str_split(all_lines[meta_indices[ , 1]], " ") %>%
    purrr::map_chr(4)



  data <- purrr::map2_dfr(purrr::array_branch(dat_indices, 1), pops,
                          ~readr::read_tsv(all_lines[.x[1]:.x[2]]) %>%
                            dplyr::rename_at(dplyr::vars(dplyr::starts_with("i", ignore.case = FALSE)),
                                             function(z) paste0(.y, "_", z))) %>%
    dplyr::mutate("INFO" := purrr::map(.data$INFO,
                                    ~eval(rlang::parse_expr(paste0("c(",
                                                                   stringr::str_replace_all(.x, c(";" = ",", "MULTIALLELIC" = "MULTIALLELIC = 1")),
                                                                   ")"))))) %>%
    tidyr::unnest_wider(col = .data$INFO) %>%
    dplyr::mutate("MULTIALLELIC" := ifelse(is.na(.data$MULTIALLELIC), 0, .data$MULTIALLELIC)) %>%
    dplyr::mutate_at(dplyr::vars(dplyr::starts_with("p", ignore.case = FALSE)),
                     ~stringr::str_split(.x, "\\|", simplify = TRUE) %>%
                       apply(2, as.numeric) %>% rowSums())

  data

}

#' Extract data into a genlight object
#'
#' @param x \code{slimr_results} object containing data generated by \code{r_output}
#' using \code{outputFull()} in SLiM
#' @param ... Arguments passed to or from other methods.
#' @return A \code{genlight} object
#' @export
#' @examples
#' if(slim_is_avail()) {
#'   test_sim <- slim_script(
#'     slim_block_init_minimal(mutation_rate = 1e-6),
#'     slim_block_add_subpops(1, 100),
#'     slim_block(1, 20, late(), {
#'       r_output(sim.outputFull(), "out", do_every = 10)
#'     })
#'   ) %>%
#'     slim_run()
#'   if(require("adegenet", quietly = TRUE)) {
#'     plot(slim_extract_genlight(test_sim$output_data))
#'   }
#' }
slim_extract_genlight <- function(x, ...) {
  UseMethod("slim_extract_genlight", x)
}

#' @export
slim_extract_genlight.slimr_results_coll <- function(x, name = NULL, by = NULL, ...) {
  if(is.null(names(x))) {
    names(x) <- paste0("rep_", seq_along(x))
  }
  furrr::future_imap_dfr(x, ~ slim_extract_genlight(.x, name = name, by = by, ...) %>%
                       dplyr::mutate(rep = .y),
                       .options = furrr::furrr_options(seed = TRUE))
}

#' @export
slim_extract_genlight.slimr_results <- function(x, name = NULL, by = NULL, ...) {

  assert_package("adegenet")

  output_data <- x$output_data

  if(!is.null(name)) {
    output_data <- output_data %>%
      dplyr::filter(.data$name == !!name)
  }

  if(!is.null(by)) {
    output_data_grouped <- output_data %>%
      dplyr::group_by(!!!rlang::syms(by))

    data_split <- output_data_grouped %>%
      dplyr::group_split() %>%
      purrr::map(~{class(.x) <- c("slimr_output_data",
                                 class(.x)); .x})

    gls <- purrr::map(data_split,
                      ~slim_extract_genlight(.x))

    dat <- dplyr::group_keys(output_data_grouped) %>%
      dplyr::mutate(genlight = gls)

  } else {
    dat <- slim_extract_genlight(output_data)
  }

  dat

}

#' @export
slim_extract_genlight.slimr_output_data <- function(x, ...) {

  assert_package("adegenet")

  alleles <- mut_dat <- NULL

  output_full <- x %>%
    dplyr::filter(stringr::str_detect(expression, "outputFull"))

  output_VCF <- x %>%
    dplyr::filter(stringr::str_detect(expression, "outputVCF"))

  output_GS <- x %>%
    dplyr::filter(stringr::str_detect(expression, "outputHaplosomes\\(|\\.output\\("))

  if(nrow(output_full) == 0 && nrow(output_VCF) == 0 && nrow(output_GS) == 0) {
    rlang::abort("You must have output generated by outputFull(), outputVCF(), or outputHaplosomes() to extract a genlight object.")
  }

  if(nrow(output_full) > 0) {
    c(alleles, mut_dat) %<-% slim_extract_genlight_tibble_full(output_full)
    dat_gen_full <- methods::new("genlight", gen = alleles %>%
                                   dplyr::select(-dplyr::any_of(c("generation",
                                                                  "pop_id",
                                                                  "ind_id"))) %>%
                                   as.matrix(),
                                 position = mut_dat$chrome_pos,
                                 loc.names = mut_dat$unique_mut_id,
                                 ind.names = paste0("generation_", alleles$generation,
                                                    alleles$pop_id, ":", alleles$ind_id),
                                 other = mut_dat %>%
                                   dplyr::select(dplyr::all_of(c("mut_type", "prevalence"))))
    if(!anyNA(mut_dat$chromosome)) {
      adegenet::chromosome(dat_gen_full) <- mut_dat$chromosome
    }
    adegenet::pop(dat_gen_full) <- alleles$pop_id
  } else {
    dat_gen_full <- NULL
  }
  if(nrow(output_VCF) > 0) {

    rlang::abort("Sorry, VCF output not yet supported.")
    #dat_VCF <- slim_extract_genlight_tibble_VCF(output_VCF)
    # dat_gen_VCF <- methods::new("genlight", gen = alleles %>%
    #                               dplyr::select(-.data$pop_id, -.data$ind_id) %>%
    #                               as.matrix(),
    #                             position = mut_dat$chrome_pos,
    #                             loc.names = mut_dat$unique_mut_id,
    #                             ind.names = paste0(alleles$pop_id, ":", alleles$ind_id),
    #                             other = mut_dat %>%
    #                               dplyr::select(.data$mut_type, .data$prevalence))
    # adegenet::pop(dat_gen_VCF) <- alleles$pop_id
  } else {
    dat_gen_VCF <- NULL
  }

  if(nrow(output_GS) > 0) {
    c(alleles, mut_dat) %<-% slim_extract_genlight_tibble_GS(output_GS)
    dat_gen_GS <- methods::new("genlight", gen = alleles %>%
                                   dplyr::select(-dplyr::any_of(c("generation", "unique_ind_id"))) %>%
                                   as.matrix(),
                                 position = mut_dat$chrome_pos,
                                 loc.names = mut_dat$unique_mut_id,
                                 ind.names = paste0("generation_", alleles$generation,
                                                    alleles$unique_ind_id),
                                 other = mut_dat %>%
                                   dplyr::select(dplyr::all_of(c("mut_type", "prevalence"))))
  } else {
    dat_gen_GS <- NULL
  }


  if(!is.null(dat_gen_full)) {
    if(!is.null(dat_gen_VCF)) {
      if(!is.null(dat_gen_GS)) {
        dat <- list(full = dat_gen_full, VCF = dat_gen_VCF,
                    GS = dat_gen_GS)
      } else {
        dat <- list(full = dat_gen_full, VCF = dat_gen_VCF)
      }
    } else {
      if(!is.null(dat_gen_GS)) {
        dat <- list(full = dat_gen_full, GS = dat_gen_GS)
      } else {
        dat <- dat_gen_full
      }
    }
  } else {
    if(!is.null(dat_gen_VCF)) {
      if(!is.null(dat_gen_GS)) {
        dat <- list(VCF = dat_gen_VCF, GS = dat_gen_GS)
      } else {
        dat <- dat_gen_VCF
      }
    } else {
      if(!is.null(dat_gen_GS)) {
        dat <- dat_gen_GS
      } else {
        dat <- list()
      }
    }
  }

  dat

}

# Genotype counts per individual and mutation, plus mutation data, for genlight objects.
# `haps` is an expanded haplosome table (one row per mutation, mut_id NA for empty
# haplosomes); `muts` a mutation table; `ind_cols` the columns that identify an individual.
slim_genlight_tables <- function(haps, muts, ind_cols) {

  keys <- c("generation", "chromosome", "mut_id")
  alleles <- haps %>%
    dplyr::left_join(muts %>% dplyr::select(dplyr::all_of(c(keys, "unique_mut_id"))),
                     by = keys) %>%
    dplyr::count(dplyr::across(dplyr::all_of(c(ind_cols, "unique_mut_id"))), name = "count")

  mut_dat <- muts %>%
    dplyr::filter(.data$unique_mut_id %in% alleles$unique_mut_id) %>%
    dplyr::group_by(.data$unique_mut_id) %>%
    dplyr::summarise(chromosome = dplyr::first(.data$chromosome),
                     chrome_pos = dplyr::first(.data$chrome_pos),
                     mut_type = dplyr::first(.data$mut_type),
                     prevalence = mean(.data$prevalence),
                     .groups = "drop") %>%
    dplyr::arrange(.data$chromosome, .data$chrome_pos)

  alleles <- alleles %>%
    tidyr::pivot_wider(id_cols = dplyr::all_of(ind_cols),
                       names_from = "unique_mut_id",
                       values_from = "count",
                       values_fill = 0)

  # One column per mutation, in the same order as mut_dat, so that locus names and
  # positions line up with the genotype columns. Haplosomes carrying no mutations
  # produce an "NA" column, which is dropped; their individuals keep a row of zeros.
  for (m in setdiff(as.character(mut_dat$unique_mut_id), names(alleles))) {
    alleles[[m]] <- 0
  }
  alleles <- alleles[ , c(ind_cols, as.character(mut_dat$unique_mut_id))]

  list(alleles = alleles, mut_dat = mut_dat)

}

slim_extract_genlight_tibble_full <- function(output_full) {

  tabs <- slim_extract_full(output_full, c("individuals", "genomes", "mutations"),
                            join = FALSE, expand_mutations = TRUE)

  haps <- tabs$genomes %>%
    dplyr::left_join(tabs$individuals %>%
                       dplyr::select(dplyr::all_of(c("generation", "unique_ind_id", "pop_id", "ind_id"))),
                     by = c("generation", "unique_ind_id"))

  res <- slim_genlight_tables(haps, tabs$mutations, c("generation", "pop_id", "ind_id"))
  ord <- order(res$alleles$generation, res$alleles$pop_id,
               as.integer(sub("^i", "", res$alleles$ind_id)))
  res$alleles <- res$alleles[ord, ]
  res

}

slim_extract_genlight_tibble_GS <- function(output_GS) {

  tabs <- slim_extract_genome(output_GS, c("genomes", "mutations"),
                              join = FALSE, expand_mutations = TRUE)

  res <- slim_genlight_tables(tabs$genomes, tabs$mutations, c("generation", "unique_ind_id"))
  ord <- order(res$alleles$generation, sub(":.*$", "", res$alleles$unique_ind_id),
               as.integer(sub("^.*:i", "", res$alleles$unique_ind_id)))
  res$alleles <- res$alleles[ord, ]
  res

}
