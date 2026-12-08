#' Create a file to initialise a population in SLiM
#'
#' Make a SLiM file in the style of \code{outputFull()} which can be read by SLiM with
#' \code{readFromPopulationFile()}. This is useful to start a simulation with a particular
#' population state that you define in R.
#'
#' @param snps R object containing SNPs. Can be a matrix with 0, 1, or 2 as its elements,
#' or a \code{genlight} object. Rows correspond to individuals, columns to loci. Loci with a
#' missing value in any individual are dropped with a warning, as are loci no individual carries.
#' @param file_name Path to file where the population input file should be saved.
#' @param sim_gen What tick to write in the file. This doesn't really do anything, but is just a
#' requirement for the format.
#' @param ind_pops An optional vector with length equal to \code{nrow(snps)} with subpopulation
#' indicators for each individual. Its distinct values become subpopulations "p1", "p2", etc.,
#' in sorted order.
#' @param ind_sex An optional character vector with length equal to \code{nrow(snps)} with the sex
#' of each individual: either all "H" (hermaphrodite, the default) or all "F" or "M" (for a model
#' that calls \code{initializeSex()}).
#' @param mut_pos An optional integer vector with length equal to \code{ncol(snps)} giving the
#' position of each locus on the chromosome. Positions are SLiM's, so they start at 0. Defaults to
#' \code{0:(ncol(snps) - 1)}.
#' @param mut_type An optional character vector with length equal to \code{ncol(snps)} with the
#' mutation type of each locus. Should be "m1", "m2", etc. as this is how mutation types are named
#' in SLiM.
#' @param mut_effect An optional numeric vector with length equal to \code{ncol(snps)}, or a matrix
#' with one row per locus and one column per trait, giving each mutation's effect size on each
#' trait. Defaults to 0.
#' @param mut_dom An optional numeric vector or matrix (as for \code{mut_effect}) giving each
#' mutation's dominance coefficient for each trait. \code{NaN} means independent dominance.
#' Defaults to 0.5.
#' @param mut_hemi_dom An optional numeric vector or matrix (as for \code{mut_effect}) giving each
#' mutation's hemizygous dominance coefficient for each trait. Defaults to 1.
#' @param mut_pop An optional character vector with length equal to \code{ncol(snps)} with the
#' subpopulation of origin for the mutation at each locus ("p1", "p2", etc.).
#' @param mut_gen An optional integer vector with length equal to \code{ncol(snps)} specifying the
#' tick of origin for the mutation at each locus.
#' @param mut_nuc An optional character vector with length equal to \code{ncol(snps)} with the
#' nucleotide of the mutation ("A", "C", "G", or "T"), for nucleotide-based models.
#' @param traits Trait names, which must match the traits the model that reads the file defines,
#' in order. A model that defines no trait has one implicit multiplicative trait named
#' \code{"simT"}, the default.
#' @param trait_type The type of each trait, \code{"multiplicative"} or \code{"additive"}, recycled
#' to the length of \code{traits}. It sets the defaults of \code{trait_baseline} and \code{ind_offset}:
#' 1 for multiplicative traits and 0 for additive ones.
#' @param trait_baseline An optional numeric vector with one baseline offset per trait.
#' @param ind_offset An optional numeric vector (one trait) or matrix (one row per individual, one
#' column per trait) of individual trait offsets.
#' @param chromosome_end The last base position of the chromosome in the simulation that will
#' read the file. It must match the model's chromosome (for an implicitly defined chromosome,
#' the end of its last genomic element). Defaults to the largest mutation position.
#' @param mut_sel Deprecated: use \code{mut_effect}. SLiM 6 calls selection coefficients effect
#' sizes.
#' @param version SLiM population file format version. SLiM 6 reads only version 9.
#'
#' @details The file is written in SLiM 6's text population format (version 9), for a model
#' with a single autosome (the implicitly defined chromosome, with id 1 and symbol "A"). A
#' heterozygous site is assigned to one of an individual's two haplosomes at random. Within each
#' subpopulation SLiM numbers females before males, so individuals are written in that order. The
#' trait names, their number and whether the model has sexes must match the model that reads
#' the file, or SLiM stops with an error.
#'
#' @return Returns the file name where the population data was saved
#' @export
#'
#' @examples
#' pop_file <- slim_make_pop_input(matrix(rbinom(1000, 2, 0.25), nrow = 100, ncol = 10))
#' cat(head(readLines(pop_file), 20), sep = "\n")
slim_make_pop_input <- function(snps, file_name = tempfile(), sim_gen = 10000, ind_pops = NULL,
                                ind_sex = NULL, mut_pos = NULL, mut_type = NULL, mut_effect = NULL,
                                mut_dom = NULL, mut_hemi_dom = NULL, mut_pop = NULL, mut_gen = NULL,
                                mut_nuc = NULL, traits = "simT", trait_type = "multiplicative",
                                trait_baseline = NULL, ind_offset = NULL, chromosome_end = NULL,
                                mut_sel = NULL, version = 9) {

  if(!identical(as.integer(version), 9L)) {
    rlang::abort(c("Only population file version 9 is supported.",
                   "i" = "SLiM 6 cannot read population files older than version 9."))
  }

  if(!is.null(mut_sel)) {
    if(!is.null(mut_effect)) {
      rlang::abort("Supply `mut_effect` only; `mut_sel` is its deprecated name.")
    }
    rlang::warn("`mut_sel` is deprecated; use `mut_effect` (SLiM 6 calls selection coefficients effect sizes).")
    mut_effect <- mut_sel
  }

  if(inherits(snps, "genlight")) {
    snps <- as.matrix(snps)
  }
  snps <- as.matrix(snps)

  if(nrow(snps) == 0 || ncol(snps) == 0) {
    rlang::abort("`snps` must have at least one individual (row) and one locus (column).")
  }

  n_inds <- nrow(snps)
  n_loci <- ncol(snps)
  n_traits <- length(traits)
  if(n_traits < 1 || anyNA(traits) || any(grepl("\\s", traits))) {
    rlang::abort("`traits` must be one or more trait names without spaces.")
  }
  trait_type <- rep_len(match.arg(trait_type, c("multiplicative", "additive"), several.ok = TRUE),
                        n_traits)

  per_locus <- list(mut_pos = mut_pos, mut_type = mut_type, mut_pop = mut_pop,
                    mut_gen = mut_gen, mut_nuc = mut_nuc)
  for(arg in names(per_locus)) {
    if(!is.null(per_locus[[arg]]) && length(per_locus[[arg]]) != n_loci) {
      rlang::abort(paste0("`", arg, "` must have one value per locus (ncol(snps) = ",
                          n_loci, "), not ", length(per_locus[[arg]]), "."))
    }
  }
  per_ind <- list(ind_pops = ind_pops, ind_sex = ind_sex)
  for(arg in names(per_ind)) {
    if(!is.null(per_ind[[arg]]) && length(per_ind[[arg]]) != n_inds) {
      rlang::abort(paste0("`", arg, "` must have one value per individual (nrow(snps) = ",
                          n_inds, "), not ", length(per_ind[[arg]]), "."))
    }
  }

  # per-locus-per-trait values: a vector (one trait, or recycled across traits) or a matrix
  locus_by_trait <- function(x, default, arg) {
    if(is.null(x)) {
      return(matrix(default, n_loci, n_traits))
    }
    if(is.null(dim(x))) {
      if(length(x) != n_loci) {
        rlang::abort(paste0("`", arg, "` must have one value per locus (ncol(snps) = ",
                            n_loci, "), not ", length(x), "."))
      }
      return(matrix(x, n_loci, n_traits))
    }
    if(nrow(x) != n_loci || ncol(x) != n_traits) {
      rlang::abort(paste0("`", arg, "` must be a matrix with one row per locus and one column per trait (",
                          n_loci, " x ", n_traits, ")."))
    }
    as.matrix(x)
  }
  mut_effect <- locus_by_trait(mut_effect, 0, "mut_effect")
  mut_dom <- locus_by_trait(mut_dom, 0.5, "mut_dom")
  mut_hemi_dom <- locus_by_trait(mut_hemi_dom, 1, "mut_hemi_dom")

  trait_default <- ifelse(trait_type == "multiplicative", 1, 0)
  if(is.null(trait_baseline)) {
    trait_baseline <- trait_default
  }
  if(length(trait_baseline) != n_traits) {
    rlang::abort("`trait_baseline` must have one value per trait.")
  }
  if(is.null(ind_offset)) {
    ind_offset <- matrix(trait_default, n_inds, n_traits, byrow = TRUE)
  } else {
    ind_offset <- if(is.null(dim(ind_offset))) matrix(ind_offset, ncol = 1) else as.matrix(ind_offset)
    if(nrow(ind_offset) != n_inds || ncol(ind_offset) != n_traits) {
      rlang::abort(paste0("`ind_offset` must have one row per individual and one column per trait (",
                          n_inds, " x ", n_traits, ")."))
    }
  }

  # drop loci with missing values, then loci nobody carries
  complete <- colSums(!is.finite(snps)) == 0
  if(any(!complete)) {
    rlang::warn("snp matrix has missing values.. snp positions with missing values have been removed.")
  }
  if(any(snps[ , complete] > 2 | snps[ , complete] < 0 | snps[ , complete] %% 1 != 0)) {
    rlang::abort("`snps` must contain only 0, 1 or 2 (copies of each mutation in a diploid individual).")
  }
  mut_prev <- colSums(snps)
  keep <- complete & !is.na(mut_prev) & mut_prev > 0
  if(!any(keep)) {
    rlang::abort("no snps left after removing positions with missing values or no copies")
  }
  snps <- snps[ , keep, drop = FALSE]
  n_mut <- sum(keep)

  if(is.null(mut_pos)) mut_pos <- seq_len(n_loci) - 1L
  if(is.null(mut_type)) mut_type <- rep("m1", n_loci)
  if(is.null(mut_pop)) mut_pop <- rep("p1", n_loci)
  if(is.null(mut_gen)) mut_gen <- rep(1L, n_loci)
  if(any(mut_pos < 0)) {
    rlang::abort("`mut_pos` must be SLiM positions, which start at 0.")
  }

  if(is.null(ind_pops)) {
    ind_pops <- rep("p1", n_inds)
  } else {
    ind_pops <- as.factor(ind_pops)
    levels(ind_pops) <- paste0("p", seq_len(nlevels(ind_pops)))
    ind_pops <- as.character(ind_pops)
  }
  if(is.null(ind_sex)) {
    ind_sex <- rep("H", n_inds)
  }
  if(!all(ind_sex %in% c("H", "M", "F")) ||
     (any(ind_sex == "H") && !all(ind_sex == "H"))) {
    rlang::abort("`ind_sex` must be all \"H\", or all \"M\" or \"F\".")
  }
  sexed <- ind_sex[1] != "H"

  fmt <- function(x) {
    out <- format(x, digits = 15, scientific = FALSE, trim = TRUE, drop0trailing = TRUE)
    out[is.nan(x)] <- "NAN"
    out
  }
  per_trait <- function(m) {
    cells <- matrix(fmt(m), nrow = nrow(m))
    txt <- apply(cells, 1, paste, collapse = " ")
    if(n_traits != 1) paste("{", txt, "}") else txt
  }

  # Populations: "p<k> <size> H" or "p<k> <size> S <fraction male>"
  pop_ids <- sort(unique(ind_pops))
  pop_size <- as.vector(table(factor(ind_pops, levels = pop_ids)))
  if(sexed) {
    male_frac <- vapply(pop_ids, function(p) mean(ind_sex[ind_pops == p] == "M"), numeric(1))
    pops_txt <- paste(pop_ids, pop_size, "S", fmt(male_frac))
  } else {
    pops_txt <- paste(pop_ids, pop_size, "H")
  }

  # Traits: "trait <name> <baseline> <substitution offset>" (male and female values if sexed)
  if(sexed) {
    traits_txt <- paste("trait", traits, fmt(trait_baseline), fmt(trait_baseline),
                        fmt(trait_default), fmt(trait_default))
  } else {
    traits_txt <- paste("trait", traits, fmt(trait_baseline), fmt(trait_default))
  }

  # Individuals: "p<k>:i<n> <sex> <offset per trait>"; ids count from 0 within each
  # subpopulation, and SLiM puts a subpopulation's females before its males
  ind_order <- order(match(ind_pops, pop_ids), match(ind_sex, c("H", "F", "M")), seq_len(n_inds))
  ind_num <- integer(n_inds)
  ind_num[ind_order] <- stats::ave(seq_len(n_inds), ind_pops[ind_order], FUN = seq_along) - 1L
  pop_ind <- paste0(ind_pops, ":i", ind_num)
  inds_txt <- paste(pop_ind, ind_sex, per_trait(ind_offset))[ind_order]

  # Mutations: "<id> <id> m<k> <pos> <effect> <dominance> <hemizygous dominance> p<k> <tick> <prevalence> [nuc]"
  ids <- seq_len(n_mut) - 1L
  muts_txt <- paste(ids, ids, mut_type[keep], as.integer(mut_pos[keep]),
                    per_trait(mut_effect[keep, , drop = FALSE]),
                    per_trait(mut_dom[keep, , drop = FALSE]),
                    per_trait(mut_hemi_dom[keep, , drop = FALSE]),
                    mut_pop[keep], as.integer(mut_gen[keep]), as.integer(colSums(snps)))
  if(!is.null(mut_nuc)) {
    muts_txt <- paste(muts_txt, mut_nuc[keep])
  }

  if(is.null(chromosome_end)) {
    chromosome_end <- max(mut_pos[keep])
  }
  if(chromosome_end < max(mut_pos[keep])) {
    rlang::abort("chromosome_end must be at least the largest mutation position.")
  }

  # Haplosomes: two lines per individual, "p<k>:i<n> [mutation ids]": a heterozygous site
  # goes to one haplosome at random, a homozygous site to both
  haps_txt <- character(2 * n_inds)
  for(i in seq_len(n_inds)) {
    het <- ids[snps[i, ] == 1]
    hom <- ids[snps[i, ] == 2]
    first <- stats::rbinom(length(het), 1, 0.5) == 1
    h1 <- sort(c(het[first], hom))
    h2 <- sort(c(het[!first], hom))
    haps_txt[2 * i - 1] <- paste(c(pop_ind[i], h1), collapse = " ")
    haps_txt[2 * i] <- paste(c(pop_ind[i], h2), collapse = " ")
  }
  haps_txt <- haps_txt[as.vector(rbind(2 * ind_order - 1, 2 * ind_order))]

  flags <- c(if(sexed) "SEX", if(!is.null(mut_nuc)) "NUC", paste0("TRAITS=", n_traits))

  full_text <- c(paste("#OUT:", sim_gen, sim_gen, "A"),
                 "Version: 9",
                 paste(c("Flags:", flags), collapse = " "),
                 "Populations:", pops_txt,
                 "Traits:", traits_txt,
                 "Individuals:", inds_txt,
                 # "Chromosome: <index> <type> <id> <last position> <symbol>"
                 paste0("Chromosome: 0 A 1 ", as.integer(chromosome_end), ' "A"'),
                 "Mutations:", muts_txt,
                 "Haplosomes:", haps_txt)

  tmp <- paste0(file_name, ".tmp")
  writeLines(full_text, tmp)
  file.rename(tmp, file_name)

  file_name
}
