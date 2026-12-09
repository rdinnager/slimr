test_that("slim_make_pop_input works", {
  set.seed(123)
  withr::local_file("pop.txt")
  pop_file <- slim_make_pop_input(base::matrix(rbinom(1000, 2, 0.25), nrow = 100, ncol = 100),
                                  file_name = "pop.txt")
  expect_snapshot(cat(readLines(pop_file)))
})

# ============================================================================
# Edge Case Tests
# ============================================================================

# ----------------------------------------------------------------------------
# 1. genlight object input tests
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input works with genlight object", {
  skip_if_not_installed("adegenet")
  set.seed(456)

  # Create a genlight object
  snps_matrix <- matrix(rbinom(500, 2, 0.3), nrow = 50, ncol = 10)
  gl <- methods::new("genlight", snps_matrix)

  withr::local_file("pop_genlight.txt")
  pop_file <- slim_make_pop_input(gl, file_name = "pop_genlight.txt")

  expect_true(file.exists(pop_file))
  content <- readLines(pop_file)
  expect_true(length(content) > 0)
  expect_match(content[1], "#OUT: .* A")
})

# ----------------------------------------------------------------------------
# 2. Matrix validation tests
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input rejects values other than 0, 1 and 2", {
  set.seed(789)
  snps <- matrix(sample(0:3, 100, replace = TRUE), nrow = 10, ncol = 10)
  snps[1, 1] <- 3

  withr::local_file("pop_over2.txt")
  expect_error(slim_make_pop_input(snps, file_name = "pop_over2.txt"), "only 0, 1 or 2")
})

test_that("slim_make_pop_input aborts when all values are missing", {
  snps <- matrix(NA_real_, nrow = 10, ncol = 10)
  expect_error(
    suppressWarnings(slim_make_pop_input(snps)),
    "no snps left after removing positions with missing value"
  )
})

test_that("slim_make_pop_input warns and removes loci with missing values", {
  set.seed(101)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)
  snps[, 1:10] <- pmax(snps, 1)  # every locus carried
  snps[, 5] <- NA
  snps[3, 7] <- NA

  withr::local_file("pop_partial_na.txt")
  expect_warning(
    pop_file <- slim_make_pop_input(snps, file_name = "pop_partial_na.txt",
                                    mut_pos = (1:10) * 10L),
    "snp matrix has missing values"
  )

  content <- readLines(pop_file)
  mut_lines <- content[(which(content == "Mutations:") + 1):(which(content == "Haplosomes:") - 1)]
  expect_length(mut_lines, 8)
  # the remaining loci keep their own positions
  expect_identical(as.integer(sapply(strsplit(mut_lines, " "), `[`, 4)),
                   c(10L, 20L, 30L, 40L, 60L, 80L, 90L, 100L))
})

test_that("slim_make_pop_input handles empty matrix gracefully", {
  # 0 rows
  snps_0row <- matrix(numeric(0), nrow = 0, ncol = 10)
  withr::local_file("pop_0row.txt")
  # Will likely error due to n_inds = 0
  expect_error(slim_make_pop_input(snps_0row, file_name = "pop_0row.txt"))

  # 0 columns (but with monomorphic sites removed)
  snps_mono <- matrix(0, nrow = 10, ncol = 10)  # All 0s = no mutations
  withr::local_file("pop_0col.txt")
  expect_error(
    slim_make_pop_input(snps_mono, file_name = "pop_0col.txt"),
    "no snps left"
  )
})

# ----------------------------------------------------------------------------
# 3. Parameter mismatch tests
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input handles mut_pos length mismatch", {
  set.seed(202)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  # mut_pos too short - will be subset by real_snps
  withr::local_file("pop_mut_pos.txt")
  expect_error(slim_make_pop_input(snps,
                                   file_name = "pop_mut_pos.txt",
                                   mut_pos = 1:5),  # Only 5 positions
               "one value per locus")
})

test_that("slim_make_pop_input handles mut_type length mismatch", {
  set.seed(303)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_mut_type.txt")
  expect_error(slim_make_pop_input(snps,
                                   file_name = "pop_mut_type.txt",
                                   mut_type = c("m1", "m2", "m3")),
               "one value per locus")
})

test_that("slim_make_pop_input handles mut_nuc length mismatch", {
  set.seed(404)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_mut_nuc.txt")
  expect_error(slim_make_pop_input(snps,
                                   file_name = "pop_mut_nuc.txt",
                                   mut_nuc = c("A", "T", "G")),
               "one value per locus")
})

test_that("slim_make_pop_input handles ind_pops length mismatch", {
  set.seed(505)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_ind_pops.txt")
  # This will likely cause an error or unexpected behavior
  expect_error(
    slim_make_pop_input(snps,
                       file_name = "pop_ind_pops.txt",
                       ind_pops = c("p1", "p2"))  # Only 2, need 10
  )
})

test_that("slim_make_pop_input handles ind_sex length mismatch", {
  set.seed(606)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_ind_sex.txt")
  # This will likely cause an error or unexpected behavior
  expect_error(
    slim_make_pop_input(snps,
                       file_name = "pop_ind_sex.txt",
                       ind_sex = c("M", "F"))  # Only 2, need 10
  )
})

# ----------------------------------------------------------------------------
# 4. Edge cases
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input handles a single individual", {
  snps <- matrix(c(0, 1, 2, 1, 0, 2, 1, 1, 0, 2), nrow = 1)

  withr::local_file("pop_single_ind.txt")
  pop_file <- slim_make_pop_input(snps, file_name = "pop_single_ind.txt")

  content <- readLines(pop_file)
  expect_identical(content[which(content == "Populations:") + 1], "p1 1 H")
  haps <- content[(which(content == "Haplosomes:") + 1):length(content)]
  expect_length(haps, 2)
})

test_that("slim_make_pop_input handles a single SNP", {
  snps <- matrix(c(0, 1, 2, 1, 0, 0, 1, 2, 1, 0), ncol = 1)

  withr::local_file("pop_single_snp.txt")
  pop_file <- slim_make_pop_input(snps, file_name = "pop_single_snp.txt")

  content <- readLines(pop_file)
  mut_lines <- content[(which(content == "Mutations:") + 1):(which(content == "Haplosomes:") - 1)]
  expect_identical(mut_lines, "0 0 m1 0 0 0.5 1 p1 1 8")
})

test_that("slim_make_pop_input handles all homozygous reference (all 0s)", {
  snps <- matrix(0, nrow = 10, ncol = 10)

  withr::local_file("pop_all_0.txt")
  # All 0s means no mutations, should error
  expect_error(
    slim_make_pop_input(snps, file_name = "pop_all_0.txt"),
    "no snps left"
  )
})

test_that("slim_make_pop_input handles all homozygous alternate (all 2s)", {
  set.seed(909)
  snps <- matrix(2, nrow = 10, ncol = 10)

  withr::local_file("pop_all_2.txt")
  pop_file <- slim_make_pop_input(snps, file_name = "pop_all_2.txt")

  expect_true(file.exists(pop_file))
  content <- readLines(pop_file)
  # All individuals should have mutations
  expect_true(length(content) > 0)
})

test_that("slim_make_pop_input handles moderately large matrices", {
  set.seed(1010)
  # 500 individuals, 1000 SNPs
  snps <- matrix(rbinom(500000, 2, 0.2), nrow = 500, ncol = 1000)

  withr::local_file("pop_large.txt")
  pop_file <- slim_make_pop_input(snps, file_name = "pop_large.txt")

  expect_true(file.exists(pop_file))
  expect_gt(file.size(pop_file), 1000)  # Should be a substantial file
})

# ----------------------------------------------------------------------------
# 5. Population and sex combination tests
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input handles mixed populations", {
  set.seed(1111)
  snps <- matrix(rbinom(300, 2, 0.3), nrow = 30, ncol = 10)
  ind_pops <- rep(c("p1", "p2", "p3"), each = 10)

  withr::local_file("pop_mixed.txt")
  pop_file <- slim_make_pop_input(snps,
                                  file_name = "pop_mixed.txt",
                                  ind_pops = ind_pops)

  expect_true(file.exists(pop_file))
  content <- readLines(pop_file)
  # Should have 3 population lines
  pop_lines <- grep("^p[0-9]+ [0-9]", content)
  expect_equal(length(pop_lines), 3)
})

test_that("slim_make_pop_input handles different sex ratios", {
  set.seed(1212)
  snps <- matrix(rbinom(200, 2, 0.3), nrow = 20, ncol = 10)
  ind_sex <- c(rep("M", 15), rep("F", 5))  # 3:1 ratio

  withr::local_file("pop_sex_ratio.txt")
  pop_file <- slim_make_pop_input(snps,
                                  file_name = "pop_sex_ratio.txt",
                                  ind_sex = ind_sex)

  expect_true(file.exists(pop_file))
  content <- readLines(pop_file)
  # Population line should indicate sexual reproduction
  pop_line <- grep("^p1 ", content, value = TRUE)
  expect_match(pop_line[1], "S")  # Should be "S" for sexual
})

test_that("slim_make_pop_input handles all same sex", {
  set.seed(1313)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  # All males
  withr::local_file("pop_all_male.txt")
  pop_file <- slim_make_pop_input(snps,
                                  file_name = "pop_all_male.txt",
                                  ind_sex = rep("M", 10))

  expect_true(file.exists(pop_file))

  # All hermaphrodites (default)
  withr::local_file("pop_all_herm.txt")
  pop_file2 <- slim_make_pop_input(snps,
                                   file_name = "pop_all_herm.txt",
                                   ind_sex = rep("H", 10))

  expect_true(file.exists(pop_file2))
  content <- readLines(pop_file2)
  pop_line <- grep("^p1 ", content, value = TRUE)
  expect_match(pop_line[1], "H")  # Should be "H" for hermaphrodite
})

test_that("slim_make_pop_input handles invalid sex values gracefully", {
  set.seed(1414)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_invalid_sex.txt")
  expect_error(slim_make_pop_input(snps,
                                   file_name = "pop_invalid_sex.txt",
                                   ind_sex = rep("X", 10)),
               "ind_sex")
  # hermaphrodites cannot be mixed with males and females
  expect_error(slim_make_pop_input(snps, ind_sex = rep(c("H", "M"), 5)), "ind_sex")
})

test_that("slim_make_pop_input handles multiple populations with sex", {
  set.seed(1515)
  snps <- matrix(rbinom(200, 2, 0.3), nrow = 20, ncol = 10)
  ind_pops <- rep(c("p1", "p2"), each = 10)
  ind_sex <- c(rep(c("M", "F"), each = 5), rep(c("M", "F"), each = 5))

  withr::local_file("pop_multi_sex.txt")
  pop_file <- slim_make_pop_input(snps,
                                  file_name = "pop_multi_sex.txt",
                                  ind_pops = ind_pops,
                                  ind_sex = ind_sex)

  expect_true(file.exists(pop_file))
  content <- readLines(pop_file)
  # Should have 2 population lines
  pop_lines <- grep("^p[0-9]+ ", content)
  expect_equal(length(pop_lines), 2)
})

# ----------------------------------------------------------------------------
# 6. Version parameter tests
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input respects version parameter", {
  set.seed(1616)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  # SLiM 6 reads only version 9 population files
  withr::local_file("pop_v8.txt")
  expect_error(slim_make_pop_input(snps, file_name = "pop_v8.txt", version = 8),
               "version 9")

  withr::local_file("pop_v9.txt")
  pop_file_v9 <- slim_make_pop_input(snps, file_name = "pop_v9.txt")
  content_v9 <- readLines(pop_file_v9)
  expect_identical(content_v9[2], "Version: 9")
  expect_identical(content_v9[3], "Flags: TRAITS=1")
})

# ----------------------------------------------------------------------------
# 7. Additional parameter tests
# ----------------------------------------------------------------------------

test_that("slim_make_pop_input handles all mutation parameters together", {
  set.seed(1717)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_all_mut_params.txt")
  pop_file <- slim_make_pop_input(
    snps,
    file_name = "pop_all_mut_params.txt",
    mut_pos = seq(0, 900, by = 100),
    mut_type = rep(c("m1", "m2"), length.out = 10),
    mut_effect = rep(c(0, 0.1), length.out = 10),
    mut_dom = rep(c(0.5, 0.8), length.out = 10),
    mut_pop = rep("p1", 10),
    mut_gen = rep(1, 10),
    mut_nuc = rep(c("A", "T", "G", "C"), length.out = 10)
  )

  expect_true(file.exists(pop_file))
  content <- readLines(pop_file)

  expect_match(content[3], "NUC")
  mut_lines <- content[(which(content == "Mutations:") + 1):(which(content == "Haplosomes:") - 1)]
  expect_true(all(sapply(strsplit(mut_lines, " "), `[`, 11) %in% c("A", "T", "G", "C")))
})

test_that("slim_make_pop_input handles custom simulation generation", {
  set.seed(1818)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_custom_gen.txt")
  pop_file <- slim_make_pop_input(snps,
                                  file_name = "pop_custom_gen.txt",
                                  sim_gen = 5000)

  content <- readLines(pop_file)
  expect_match(content[1], "#OUT: 5000 5000 A")
})

test_that("slim_make_pop_input output file format is valid", {
  set.seed(1919)
  snps <- matrix(rbinom(100, 2, 0.3), nrow = 10, ncol = 10)

  withr::local_file("pop_format_check.txt")
  pop_file <- slim_make_pop_input(snps, file_name = "pop_format_check.txt")

  content <- readLines(pop_file)

  # Check key section headers exist
  expect_true(any(grepl("#OUT.*A", content)))
  expect_true(any(grepl("Version:", content)))
  expect_true(any(grepl("Populations:", content)))
  expect_true(any(grepl("Traits:", content)))
  expect_true(any(grepl("Mutations:", content)))
  expect_true(any(grepl("Individuals:", content)))
  expect_true(any(grepl("^Chromosome: ", content)))
  expect_true(any(grepl("Haplosomes:", content)))
})

test_that("mut_sel is a deprecated name for mut_effect", {
  snps <- matrix(c(1, 2, 0, 1), nrow = 2)
  expect_warning(f <- slim_make_pop_input(snps, mut_sel = c(0.1, 0.2)), "deprecated")
  content <- readLines(f)
  expect_true(any(grepl("^0 0 m1 0 0.1 0.5 1 p1 1 3$", content)))
  expect_error(slim_make_pop_input(snps, mut_sel = 1:2, mut_effect = 1:2), "mut_effect")
})

test_that("slim_make_pop_input writes per-trait values in braces", {
  snps <- matrix(c(1, 2, 0, 1), nrow = 2)
  f <- slim_make_pop_input(snps, traits = c("a", "b"), trait_type = c("additive", "multiplicative"),
                           mut_effect = cbind(c(0.1, 0.2), c(0.3, 0.4)),
                           mut_dom = cbind(c(NaN, NaN), c(0.5, 0.5)))
  content <- readLines(f)
  expect_identical(content[3], "Flags: TRAITS=2")
  expect_identical(content[which(content == "Traits:") + 1:2], c("trait a 0 0", "trait b 1 1"))
  expect_identical(content[which(content == "Individuals:") + 1], "p1:i0 H { 0 1 }")
  expect_true("0 0 m1 0 { 0.1 0.3 } { NAN 0.5 } { 1 1 } p1 1 3" %in% content)
})

# ----------------------------------------------------------------------------
# 8. Round trips through SLiM
# ----------------------------------------------------------------------------

pop_roundtrip <- function(snps, init, ...) {
  pop_file <- normalizePath(tempfile(fileext = ".txt"), winslash = "/", mustWork = FALSE)
  slim_make_pop_input(snps, pop_file, ...)
  # read the file, then write the population back out between slimr's output markers
  script <- c("initialize() {", init, "}",
              "1 late() {",
              paste0("  sim.readFromPopulationFile('", pop_file, "');"),
              "  cat(\"\\n<slimr_out:start>\\n1,'pop','sim.outputFull()','slim_output','\");",
              "  sim.outputFull();",
              "  cat(\"'\\n<slimr_out:end>\\n\");",
              "}")
  slim_run(paste(script, collapse = "\n"), progress = FALSE)
}

test_that("SLiM 6 reads a written population back unchanged", {
  skip_if_slim_not_installed()
  skip_if_not_installed("adegenet")
  set.seed(2020)
  snps <- matrix(rbinom(200, 2, 0.3), 20, 10)
  snps[1, ] <- 1
  res <- pop_roundtrip(snps,
                       c('initializeMutationType("m1", 0.5, "f", 0.0);',
                         'initializeGenomicElementType("g1", m1, 1.0);',
                         'initializeGenomicElement(g1, 0, 99);',
                         'initializeMutationRate(0);', 'initializeRecombinationRate(1e-8);'),
                       mut_pos = seq(5L, 95L, by = 10L), chromosome_end = 99,
                       mut_effect = seq(-0.1, 0.1, length.out = 10))
  expect_identical(res$exit_status, 0L)
  gl <- as.matrix(slim_extract_genlight(res))
  muts <- slim_extract_full(res$output_data, "mutations")
  expect_equal(unname(gl[, order(as.numeric(colnames(gl)))]), snps)
  expect_identical(sort(muts$chrome_pos), seq(5L, 95L, by = 10L))
  expect_equal(muts$effect_size[order(muts$chrome_pos)], seq(-0.1, 0.1, length.out = 10),
               tolerance = 1e-6)  # SLiM stores effects in single precision
})

test_that("SLiM 6 reads back a sexed, two-trait population", {
  skip_if_slim_not_installed()
  skip_if_not_installed("adegenet")
  set.seed(2121)
  snps <- matrix(rbinom(200, 2, 0.3), 20, 10)
  snps[1, ] <- 1
  sexes <- rep(c("M", "F"), 10)
  pops <- rep(c("a", "b"), each = 10)
  res <- pop_roundtrip(snps,
                       c('initializeSex();',
                         'initializeTrait("height", "additive");',
                         'initializeTrait("weight", "multiplicative");',
                         'initializeMutationType("m1", 0.5, "f", 0.0);',
                         'initializeGenomicElementType("g1", m1, 1.0);',
                         'initializeGenomicElement(g1, 0, 99);',
                         'initializeMutationRate(0);', 'initializeRecombinationRate(1e-8);'),
                       ind_sex = sexes, ind_pops = pops, traits = c("height", "weight"),
                       trait_type = c("additive", "multiplicative"),
                       mut_effect = cbind(seq(0, 0.9, 0.1), rep(0.5, 10)),
                       mut_dom = cbind(rep(NaN, 10), rep(0.5, 10)), chromosome_end = 99)
  expect_identical(res$exit_status, 0L)
  # SLiM numbers each subpopulation's females first
  ord <- order(pops, match(sexes, c("F", "M")))
  gl <- as.matrix(slim_extract_genlight(res))
  expect_equal(unname(gl[, order(as.numeric(colnames(gl)))]), snps[ord, ])
  inds <- slim_extract_full(res$output_data, "individuals")
  expect_identical(inds$sex, sexes[ord])
  muts <- slim_extract_full(res$output_data, "mutations")
  expect_true(all(is.nan(muts$dominance_height)))
  expect_equal(sort(muts$effect_size_height), seq(0, 0.9, 0.1), tolerance = 1e-6)
})
