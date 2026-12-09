# Parsing of SLiM 6 text output (population file format version 9).
#
# The layout below is taken from SLiM 6.0's writer, Individual::PrintIndividuals_SLiM()
# in core/individual.cpp, and Polymorphism::Print_ID() in core/polymorphism.cpp.
#
# outputFull() / outputIndividuals():
#   #OUT: <tick> <cycle> A            (IS for outputIndividuals())
#   Version: 9
#   Flags: [SPACE=n] [AGES] [PEDIGREES] [NUC] [ANC_SEQ] [OBJECT_TAGS] [SUBSTITUTIONS] [SEX]
#          [SPECIES_TAG=x] TRAITS=n
#   Populations:                      (outputFull() only)
#   p<k> <size> H [tag]  |  p<k> <size> S <sex ratio> [tag]
#   Traits:
#   trait <name> <baseline> <substitution offset> [tag]                  (no sexes)
#   trait <name> <baseline M> <baseline F> <subst. M> <subst. F> [tag]   (sexes)
#   Individuals:
#   p<k>:i<n> [pedigree id] <sex> <offset per trait> [x [y [z]]] [age] [tags]
#   then, for each chromosome:
#   Chromosome: <index> <type> <id> <last position> "<symbol>" [tag]
#   Mutations:
#   <poly id> <mutation id> m<k> <position> <effect size per trait> <dominance per trait>
#     <hemizygous dominance per trait> p<k> <origin tick> <prevalence> [nucleotide] [tag]
#   Haplosomes:
#   p<k>:i<n> [tag] <poly ids> | <null>
#   [Ancestral sequence:]
#   and at the end, if requested, Substitutions:
#
# outputHaplosomes():
#   #OUT: <tick> <cycle> HS <n haplosomes> <chromosome type> "<symbol>"
#   Mutations: ... Haplosomes: ...    (as above, no Flags line)
#
# Per-trait values are wrapped in "{ }" when a species has a number of traits other than one.

slim_text_sections <- c("Version", "Flags", "Populations", "Traits", "Individuals",
                        "Chromosome", "Mutations", "Haplosomes", "Ancestral sequence",
                        "Substitutions")

# Integer if it fits, double otherwise (SLiM ids and positions are 64-bit)
as_slim_id <- function(x) {
  d <- as.numeric(x)
  if (all(is.na(d) | abs(d) <= .Machine$integer.max)) as.integer(d) else d
}

as_slim_num <- function(x) {
  x[x == "NAN"] <- "NaN"
  as.numeric(x)
}

# Split lines into a character matrix of tokens, dropping the "{" and "}" that
# bracket per-trait values; short rows are padded with NA
slim_token_matrix <- function(lines) {
  if (length(lines) == 0) {
    return(matrix(character(0), nrow = 0, ncol = 0))
  }
  toks <- strsplit(trimws(lines), " +")
  toks <- lapply(toks, function(v) v[v != "{" & v != "}"])
  n <- max(lengths(toks))
  do.call(rbind, lapply(toks, function(v) c(v, rep(NA_character_, n - length(v)))))
}

slim_parse_flags <- function(line) {
  toks <- strsplit(trimws(sub("^Flags:", "", line)), " +")[[1]]
  toks <- toks[toks != ""]
  val <- function(key) {
    hit <- grep(paste0("^", key, "="), toks, value = TRUE)
    if (length(hit) == 0) NA_character_ else sub("^[^=]*=", "", hit[1])
  }
  list(space = if (is.na(val("SPACE"))) 0L else as.integer(val("SPACE")),
       ages = "AGES" %in% toks,
       pedigrees = "PEDIGREES" %in% toks,
       nucleotides = "NUC" %in% toks,
       ancestral_sequence = "ANC_SEQ" %in% toks,
       object_tags = "OBJECT_TAGS" %in% toks,
       substitutions = "SUBSTITUTIONS" %in% toks,
       sex = "SEX" %in% toks,
       traits = if (is.na(val("TRAITS"))) 1L else as.integer(val("TRAITS")))
}

slim_trait_suffix <- function(n_traits, trait_names) {
  if (n_traits == 1) {
    return("")
  }
  if (length(trait_names) != n_traits) {
    trait_names <- as.character(seq_len(n_traits))
  }
  paste0("_", trait_names)
}

slim_parse_populations <- function(lines) {
  m <- slim_token_matrix(lines)
  if (nrow(m) == 0) {
    return(dplyr::tibble(subpop = character(), n_ind = integer(),
                         sex_type = character(), sex_ratio = double()))
  }
  sexed <- m[, 3] == "S"
  dplyr::tibble(subpop = m[, 1],
                n_ind = as.integer(m[, 2]),
                sex_type = m[, 3],
                sex_ratio = ifelse(sexed, suppressWarnings(as.numeric(m[, 4])), NA_real_))
}

slim_parse_traits <- function(lines, sex) {
  m <- slim_token_matrix(lines)
  if (nrow(m) == 0) {
    return(dplyr::tibble(trait = character()))
  }
  if (sex) {
    dplyr::tibble(trait = m[, 2],
                  baseline_offset_M = as.numeric(m[, 3]),
                  baseline_offset_F = as.numeric(m[, 4]),
                  substitution_offset_M = as.numeric(m[, 5]),
                  substitution_offset_F = as.numeric(m[, 6]))
  } else {
    dplyr::tibble(trait = m[, 2],
                  baseline_offset = as.numeric(m[, 3]),
                  substitution_offset = as.numeric(m[, 4]))
  }
}

slim_parse_individuals <- function(lines, flags, trait_names) {
  m <- slim_token_matrix(lines)
  n_traits <- flags$traits
  if (nrow(m) == 0) {
    return(dplyr::tibble(unique_ind_id = character(), pop_id = character(),
                         ind_id = character(), sex = character()))
  }
  col <- 1L
  out <- dplyr::tibble(unique_ind_id = m[, col])
  out$pop_id <- sub(":.*$", "", out$unique_ind_id)
  out$ind_id <- sub("^.*:", "", out$unique_ind_id)
  col <- col + 1L
  if (flags$pedigrees) {
    out$pedigree_id <- as_slim_id(m[, col])
    col <- col + 1L
  }
  out$sex <- m[, col]
  col <- col + 1L
  sfx <- slim_trait_suffix(n_traits, trait_names)
  for (t in seq_len(n_traits)) {
    out[[paste0("offset", sfx[t])]] <- as.numeric(m[, col])
    col <- col + 1L
  }
  for (d in c("x", "y", "z")[seq_len(flags$space)]) {
    out[[d]] <- as.numeric(m[, col])
    col <- col + 1L
  }
  if (flags$ages) {
    out$age <- as.integer(m[, col])
  }
  out
}

slim_parse_mutations <- function(lines, n_traits, trait_names) {
  m <- slim_token_matrix(lines)
  if (nrow(m) == 0) {
    return(NULL)
  }
  if (is.na(n_traits)) {
    # outputHaplosomes() has no Flags line: count the per-trait values,
    # which sit between the position and the origin subpopulation
    k <- which(grepl("^p[0-9]+$", m[1, ]) & seq_len(ncol(m)) > 4)[1]
    n_traits <- as.integer((k - 5L) / 3L)
    if (is.na(k) || (k - 5L) %% 3L != 0L || n_traits < 1L) {
      rlang::abort(c("Can't read the Mutations section: malformed mutation line.",
                     "x" = lines[1]))
    }
  }
  if (ncol(m) < 7L + 3L * n_traits || any(is.na(m[, 7L + 3L * n_traits]))) {
    rlang::abort(c(paste0("Can't read the Mutations section: expected at least ", 7L + 3L * n_traits,
                          " fields per line for ", n_traits, " trait(s)."),
                   "x" = lines[1]))
  }
  sfx <- slim_trait_suffix(n_traits, trait_names)
  out <- dplyr::tibble(mut_id = as_slim_id(m[, 1]),
                       unique_mut_id = as_slim_id(m[, 2]),
                       mut_type = m[, 3],
                       chrome_pos = as_slim_id(m[, 4]))
  col <- 5L
  for (field in c("effect_size", "dominance", "hemizygous_dominance")) {
    for (t in seq_len(n_traits)) {
      out[[paste0(field, sfx[t])]] <- as_slim_num(m[, col])
      col <- col + 1L
    }
  }
  out$subpop <- m[, col]
  out$first_gen <- as_slim_id(m[, col + 1L])
  out$prevalence <- as.integer(m[, col + 2L])
  nuc <- if (ncol(m) >= col + 3L) m[, col + 3L] else rep(NA_character_, nrow(m))
  nuc[!nuc %in% c("A", "C", "G", "T")] <- NA_character_
  out$nucleotide <- nuc
  out
}

slim_parse_haplosomes <- function(lines, object_tags) {
  if (length(lines) == 0) {
    return(NULL)
  }
  toks <- strsplit(trimws(lines), " +")
  id <- vapply(toks, `[`, character(1), 1L)
  rest <- lapply(toks, function(v) {
    v <- v[-1]
    if (object_tags && length(v) > 0) v <- v[-1]
    v
  })
  is_null <- vapply(rest, function(v) length(v) == 1 && v[1] == "<null>", logical(1))
  mut_list <- lapply(rest, function(v) if (length(v) == 1 && v[1] == "<null>") integer(0) else as_slim_id(v))
  dplyr::tibble(unique_ind_id = id,
                haplosome = as.integer(stats::ave(seq_along(id), id, FUN = seq_along)),
                is_null = is_null,
                mut_list = mut_list)
}

#' Parse one block of SLiM 6 text output
#'
#' @param string A single string holding the text written by \code{outputFull()},
#' \code{outputIndividuals()} or \code{outputHaplosomes()} in SLiM 6.
#'
#' @return A list with elements \code{header}, \code{flags}, \code{populations},
#' \code{traits}, \code{individuals} and \code{chromosomes}; each chromosome holds
#' \code{info}, \code{mutations} and \code{haplosomes}.
#' @noRd
slim_parse_text <- function(string) {
  lines <- strsplit(string, "\n", fixed = TRUE)[[1]]
  lines <- sub("[ \r]+$", "", lines)

  out_line <- lines[grepl("^#OUT:", lines)][1]
  if (is.na(out_line)) {
    rlang::abort("This is not SLiM text output: no \"#OUT:\" line found.")
  }
  out_toks <- strsplit(out_line, " +")[[1]]
  header <- list(tick = as_slim_id(out_toks[2]),
                 cycle = as_slim_id(out_toks[3]),
                 kind = out_toks[4],
                 n_haplosomes = if (identical(out_toks[4], "HS")) as.integer(out_toks[5]) else NA_integer_,
                 chromosome_type = if (identical(out_toks[4], "HS")) out_toks[6] else NA_character_,
                 chromosome = if (identical(out_toks[4], "HS")) gsub('"', "", out_toks[7]) else NA_character_)

  if (identical(header$kind, "GS") || any(lines == "Genomes:")) {
    rlang::abort(paste("This is SLiM 4 output (\"GS\" or \"Genomes:\"), which slimr 0.6 cannot read.",
                       slimr_series_hint(4L)))
  }
  version_line <- lines[grepl("^Version:", lines)][1]
  if (identical(header$kind, "A") && is.na(version_line)) {
    rlang::abort(paste("This outputFull() text has no \"Version:\" line, so it predates SLiM 5.",
                       slimr_series_hint(NA_integer_)))
  }
  if (!is.na(version_line)) {
    version <- as.integer(sub("^Version: *", "", version_line))
    if (!identical(version, 9L)) {
      rlang::abort(paste0("slimr 0.6 reads SLiM 6 output (format version 9), but this output is version ",
                          version, ". ", slimr_series_hint(if (version == 8L) 5L else NA_integer_)))
    }
  }

  flags_line <- lines[grepl("^Flags:", lines)][1]
  flags <- if (is.na(flags_line)) NULL else slim_parse_flags(flags_line)

  section_pattern <- paste0("^(", paste(slim_text_sections, collapse = "|"), "):")
  heads <- which(grepl(section_pattern, lines))
  starts <- heads + 1L
  ends <- c(heads[-1] - 1L, length(lines))
  block <- function(i) {
    if (starts[i] > ends[i]) return(character(0))
    x <- lines[starts[i]:ends[i]]
    x[x != ""]
  }
  name_of <- function(i) sub(":.*$", "", lines[heads[i]])

  res <- list(header = header, flags = flags, populations = NULL, traits = NULL,
              individuals = NULL, chromosomes = list())
  trait_names <- character(0)
  current <- NULL
  new_chromosome <- function(info) list(info = info, mutations = NULL, haplosomes = NULL)
  if (identical(header$kind, "HS")) {
    current <- new_chromosome(dplyr::tibble(chromosome = header$chromosome,
                                            chromosome_index = NA_integer_,
                                            chromosome_type = header$chromosome_type,
                                            chromosome_id = NA_integer_,
                                            last_position = NA_integer_))
  }
  flush <- function() {
    if (!is.null(current)) res$chromosomes[[length(res$chromosomes) + 1L]] <<- current
  }

  for (i in seq_along(heads)) {
    nm <- name_of(i)
    if (nm == "Populations") {
      res$populations <- slim_parse_populations(block(i))
    } else if (nm == "Traits") {
      res$traits <- slim_parse_traits(block(i), isTRUE(flags$sex))
      trait_names <- res$traits$trait
    } else if (nm == "Individuals") {
      res$individuals <- slim_parse_individuals(block(i), flags, trait_names)
    } else if (nm == "Chromosome") {
      flush()
      toks <- strsplit(trimws(sub("^Chromosome:", "", lines[heads[i]])), " +")[[1]]
      current <- new_chromosome(dplyr::tibble(chromosome = gsub('"', "", toks[5]),
                                              chromosome_index = as.integer(toks[1]),
                                              chromosome_type = toks[2],
                                              chromosome_id = as_slim_id(toks[3]),
                                              last_position = as_slim_id(toks[4])))
    } else if (nm == "Mutations") {
      current$mutations <- slim_parse_mutations(block(i),
                                                if (is.null(flags)) NA_integer_ else flags$traits,
                                                trait_names)
    } else if (nm == "Haplosomes") {
      current$haplosomes <- slim_parse_haplosomes(block(i), isTRUE(flags$object_tags))
    } else if (nm == "Ancestral sequence") {
      current$ancestral_sequence <- paste(block(i), collapse = "")
    }
  }
  flush()
  res
}

# Empty tables with the right columns, for outputs with no mutations
slim_empty_mutations <- function() {
  dplyr::tibble(mut_id = integer(), unique_mut_id = integer(), mut_type = character(),
                chrome_pos = integer(), effect_size = double(), dominance = double(),
                hemizygous_dominance = double(), subpop = character(), first_gen = integer(),
                prevalence = integer(), nucleotide = character())
}

# Tables of one kind from a parsed block, with chromosome columns where they apply
slim_parsed_table <- function(parsed, type) {
  chrom_tables <- function(what) {
    tabs <- lapply(parsed$chromosomes, function(ch) {
      x <- ch[[what]]
      if (is.null(x)) {
        x <- if (what == "mutations") slim_empty_mutations() else NULL
      }
      if (is.null(x)) return(NULL)
      dplyr::bind_cols(dplyr::tibble(chromosome = rep(ch$info$chromosome, nrow(x)),
                                     chromosome_type = rep(ch$info$chromosome_type, nrow(x))),
                       x)
    })
    dplyr::bind_rows(tabs)
  }
  switch(type,
         populations = parsed$populations,
         traits = parsed$traits,
         individuals = parsed$individuals,
         chromosomes = dplyr::bind_rows(lapply(parsed$chromosomes, `[[`, "info")),
         mutations = chrom_tables("mutations"),
         genomes = chrom_tables("haplosomes"),
         rlang::abort(paste0("Unknown output type \"", type, "\".")))
}
