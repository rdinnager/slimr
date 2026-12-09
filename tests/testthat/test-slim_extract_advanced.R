# Tests for parsing SLiM 6 text output (format version 9) with mock data whose
# layout is copied from real SLiM 6.0 output. Each test checks parsed values, not
# just table shapes.

mock_output <- function(txt, expression = "sim.outputFull()", generation = 10L, name = "full") {
  out <- tibble::tibble(type = "slim_output", expression = expression,
                        generation = generation, name = name, data = list(txt))
  class(out) <- c("slimr_output_data", class(out))
  out
}

# outputHaplosomes() from a model with one implicit chromosome and one trait:
# no Flags line, and no chromosome type or symbol on the #OUT line
mock_v9_haplosomes <- function() {
  paste0(
    "#OUT: 10 10 HS 4\n",
    "Mutations:\n",
    "0 101 m1 50000 0.1 0.5 1 p1 1 3\n",
    "1 102 m1 75000 -0.2 NAN 1 p1 2 1\n",
    "Haplosomes:\n",
    "p1:i0 0 1\n",
    "p1:i0 0\n",
    "p1:i1 0\n",
    "p1:i1\n"
  )
}

# outputFull() from a model with one implicit chromosome and the default trait
mock_v9_full <- function() {
  paste0(
    "#OUT: 100 100 A\n",
    "Version: 9\n",
    "Flags: TRAITS=1\n",
    "Populations:\n",
    "p1 2 H\n",
    "Traits:\n",
    "trait simT 1 1\n",
    "Individuals:\n",
    "p1:i0 H 1\n",
    "p1:i1 H 1\n",
    "Chromosome: 0 A 1 99999 \"A\"\n",
    "Mutations:\n",
    "0 101 m1 50000 0 0.5 1 p1 1 3\n",
    "1 102 m1 75000 0.05 0.5 1 p1 2 1\n",
    "Haplosomes:\n",
    "p1:i0 0 1\n",
    "p1:i0 0\n",
    "p1:i1 0\n",
    "p1:i1\n"
  )
}

# outputFull() from a sexed, 2D, nucleotide model with two traits and two
# chromosomes, the second an X (males carry a null second X)
mock_v9_full_traits <- function() {
  paste0(
    "#OUT: 10 10 A\n",
    "Version: 9\n",
    "Flags: SPACE=2 NUC SEX TRAITS=2\n",
    "Populations:\n",
    "p1 2 S 0.5\n",
    "Traits:\n",
    "trait height 0 0 -0.1 -0.1\n",
    "trait weight 1 1 1.5 1.5\n",
    "Individuals:\n",
    "p1:i0 F { 0 1 } 0.25 0.75\n",
    "p1:i1 M { 0.5 2 } 1 2\n",
    "Chromosome: 0 A 1 999 \"1\"\n",
    "Mutations:\n",
    "1 11 m1 627 { 0.02 0.01 } { 0.5 NAN } { 1 1 } p1 4 1 T\n",
    "0 13 m1 175 { 0.19 -0.06 } { 0.5 0.5 } { 1 1 } p1 4 2 A\n",
    "Haplosomes:\n",
    "p1:i0 0\n",
    "p1:i0\n",
    "p1:i1 0 1\n",
    "p1:i1\n",
    "Chromosome: 1 X 2 999 \"X\"\n",
    "Mutations:\n",
    "0 20 m1 5 { 0.05 -0.13 } { 0.5 0.5 } { 1 1 } p1 6 2 G\n",
    "Haplosomes:\n",
    "p1:i0 0\n",
    "p1:i0 0\n",
    "p1:i1\n",
    "p1:i1 <null>\n"
  )
}

# ==============================================================================
# outputHaplosomes()
# ==============================================================================

test_that("slim_extract_genome reads SLiM 6 mutation lines", {
  od <- mock_output(mock_v9_haplosomes(), "p1.individuals.haplosomes.outputHaplosomes()")
  muts <- slim_extract_genome(od, type = "mutations")

  expect_s3_class(muts, "slimr_genome_output_joined")
  expect_identical(muts$mut_id, c(0L, 1L))
  expect_identical(muts$unique_mut_id, c(101L, 102L))
  expect_identical(muts$chrome_pos, c(50000L, 75000L))
  expect_equal(muts$effect_size, c(0.1, -0.2))
  expect_equal(muts$dominance, c(0.5, NaN))
  expect_equal(muts$hemizygous_dominance, c(1, 1))
  expect_identical(muts$subpop, c("p1", "p1"))
  expect_identical(muts$first_gen, c(1L, 2L))
  expect_identical(muts$prevalence, c(3L, 1L))
  expect_false("selection" %in% names(muts))
})

test_that("slim_extract_genome reads haplosomes, including empty ones", {
  od <- mock_output(mock_v9_haplosomes(), "p1.individuals.haplosomes.outputHaplosomes()")
  haps <- slim_extract_genome(od, type = "genomes")

  expect_identical(nrow(haps), 4L)
  expect_identical(haps$unique_ind_id, c("p1:i0", "p1:i0", "p1:i1", "p1:i1"))
  expect_identical(haps$haplosome, c(1L, 2L, 1L, 2L))
  expect_type(haps$mut_list, "list")
  expect_identical(haps$mut_list, list(c(0L, 1L), 0L, 0L, integer(0)))
  # "haplosomes" is an alias for "genomes"
  expect_identical(slim_extract_genome(od, type = "haplosomes"), haps)
})

test_that("expand_mutations gives one row per carried mutation and keeps empty haplosomes", {
  od <- mock_output(mock_v9_haplosomes(), "p1.individuals.haplosomes.outputHaplosomes()")
  expanded <- slim_extract_genome(od, type = "genomes", expand_mutations = TRUE)

  expect_false("mut_list" %in% names(expanded))
  expect_type(expanded$mut_id, "integer")
  # 4 mutation copies, plus one row for the empty haplosome
  expect_identical(nrow(expanded), 5L)
  expect_identical(sum(is.na(expanded$mut_id)), 1L)
  # copies of each mutation equal SLiM's prevalence
  expect_identical(as.vector(table(expanded$mut_id)), c(3L, 1L))
})

test_that("slim_extract_genome joins haplosomes to mutations", {
  od <- mock_output(mock_v9_haplosomes(), "p1.individuals.haplosomes.outputHaplosomes()")
  full <- slim_extract_genome(od, type = "full")

  expect_s3_class(full, "slimr_genome_output_joined")
  expect_identical(nrow(full), 5L)
  carried <- full[!is.na(full$mut_id), ]
  expect_identical(carried$unique_mut_id[carried$mut_id == 1L], 102L)

  both <- slim_extract_genome(od, type = c("mutations", "genomes"), join = FALSE)
  expect_s3_class(both, "slimr_genome_output_list")
  expect_named(both, c("mutations", "genomes"))
})

test_that("an empty Mutations section gives an empty table", {
  od <- mock_output(paste0("#OUT: 10 10 HS 2\n", "Mutations:\n", "Haplosomes:\n",
                           "p1:i0\n", "p1:i1\n"),
                    "p1.individuals.haplosomes.outputHaplosomes()")
  expect_identical(nrow(slim_extract_genome(od, type = "mutations")), 0L)
  haps <- slim_extract_genome(od, type = "genomes")
  expect_identical(nrow(haps), 2L)
  expect_true(all(lengths(haps$mut_list) == 0L))
})

test_that("SLiM 4 and malformed output fail with a clear error", {
  slim4 <- mock_output(paste0("#OUT: 10 10 GS 2\n", "Mutations:\n",
                              "1 101 m1 50000 0.0 0.5 p1 1 5\n", "Genomes:\n",
                              "p1:0 A 1\n", "p1:1 A\n"),
                       "p1.genomes.outputMS()")
  expect_error(slim_extract_genome(slim4, type = "mutations"), "SLiM 4")

  slim5_full <- mock_output(sub("Version: 9", "Version: 8", mock_v9_full(), fixed = TRUE))
  expect_error(slim_extract_full(slim5_full, type = "mutations"), "slimr 0.5")

  malformed <- mock_output(paste0("#OUT: 10 10 HS 1\n", "Mutations:\n",
                                  "malformed mutation line\n", "Haplosomes:\n", "p1:i0\n"),
                           "p1.individuals.haplosomes.outputHaplosomes()")
  expect_error(slim_extract_genome(malformed, type = "mutations"), "malformed")
})

# ==============================================================================
# outputFull()
# ==============================================================================

test_that("slim_extract_full reads every section of single-trait output", {
  od <- mock_output(mock_v9_full(), generation = 100L)

  pops <- slim_extract_full(od, type = "populations")
  expect_identical(pops$subpop, "p1")
  expect_identical(pops$n_ind, 2L)

  traits <- slim_extract_full(od, type = "traits")
  expect_identical(traits$trait, "simT")
  expect_equal(traits$baseline_offset, 1)

  inds <- slim_extract_full(od, type = "individuals")
  expect_s3_class(inds, "slimr_outputFull_joined")
  expect_identical(inds$unique_ind_id, c("p1:i0", "p1:i1"))
  expect_identical(inds$sex, c("H", "H"))
  expect_equal(inds$offset, c(1, 1))

  chroms <- slim_extract_full(od, type = "chromosomes")
  expect_identical(chroms$chromosome, "A")
  expect_identical(chroms$last_position, 99999L)

  muts <- slim_extract_full(od, type = "mutations")
  expect_identical(muts$generation, c(100L, 100L))
  expect_equal(muts$effect_size, c(0, 0.05))
  expect_identical(muts$prevalence, c(3L, 1L))

  haps <- slim_extract_full(od, type = "genomes")
  expect_identical(haps$mut_list, list(c(0L, 1L), 0L, 0L, integer(0)))
})

test_that("slim_extract_full reads multiple traits, sexes, space and chromosomes", {
  od <- mock_output(mock_v9_full_traits())

  muts <- slim_extract_full(od, type = "mutations")
  expect_identical(muts$chromosome, c("1", "1", "X"))
  expect_identical(muts$chromosome_type, c("A", "A", "X"))
  expect_equal(muts$effect_size_height, c(0.02, 0.19, 0.05))
  expect_equal(muts$effect_size_weight, c(0.01, -0.06, -0.13))
  expect_equal(muts$dominance_weight, c(NaN, 0.5, 0.5))
  expect_identical(muts$nucleotide, c("T", "A", "G"))

  inds <- slim_extract_full(od, type = "individuals")
  expect_identical(inds$sex, c("F", "M"))
  expect_equal(inds$offset_height, c(0, 0.5))
  expect_equal(inds$offset_weight, c(1, 2))
  expect_equal(inds$x, c(0.25, 1))
  expect_equal(inds$y, c(0.75, 2))

  coords <- slim_extract_full(od, type = "coordinates")
  expect_named(coords, c("generation", "unique_ind_id", "pop_id", "ind_id", "x", "y"))
  expect_error(slim_extract_full(od, type = "ages"), "age")

  traits <- slim_extract_full(od, type = "traits")
  expect_identical(traits$trait, c("height", "weight"))
  expect_equal(traits$substitution_offset_M, c(-0.1, 1.5))

  haps <- slim_extract_full(od, type = "genomes")
  x <- haps[haps$chromosome == "X", ]
  expect_identical(x$is_null, c(FALSE, FALSE, FALSE, TRUE))
})

test_that("joined outputFull tables keep chromosomes apart", {
  od <- mock_output(mock_v9_full_traits())
  ind <- slim_extract_full(od, type = "full_individual")

  expect_s3_class(ind, "slimr_outputFull_joined")
  # mutation 0 on chromosome "1" and mutation 0 on "X" are different mutations
  carried <- ind[!is.na(ind$mut_id), ]
  expect_identical(sort(unique(carried$unique_mut_id[carried$chromosome == "X"])), 20L)
  expect_identical(sort(unique(carried$unique_mut_id[carried$chromosome == "1"])), c(11L, 13L))
  # each mutation appears as often as SLiM's prevalence says
  counts <- table(carried$unique_mut_id)
  muts <- slim_extract_full(od, type = "mutations")
  expect_identical(as.vector(counts[as.character(muts$unique_mut_id)]), muts$prevalence)

  tabs <- slim_extract_full(od, type = c("mutations", "individuals"), join = FALSE)
  expect_s3_class(tabs, "slimr_outputFull_list")
  expect_named(tabs, c("mutations", "individuals"))
  expect_error(slim_extract_full(od, type = c("mutations", "individuals")), "no key")
})

test_that("slim_extract_genlight builds genotypes that match SLiM's prevalences", {
  skip_if_not_installed("adegenet")
  od <- mock_output(mock_v9_full_traits())
  gl <- slim_extract_genlight(od)
  m <- as.matrix(gl)
  muts <- slim_extract_full(od, type = "mutations")

  expect_identical(dim(m), c(2L, 3L))
  expect_equal(as.vector(colSums(m)), muts$prevalence[match(colnames(m), muts$unique_mut_id)])
  expect_identical(as.character(adegenet::chromosome(gl)), c("1", "1", "X"))
  expect_identical(adegenet::position(gl), c(175L, 627L, 5L))
})

# ==============================================================================
# Output capture
# ==============================================================================

test_that("handles incomplete output markers", {
  incomplete_output <- c(
    "<slimr_out:start>",
    "1,'test','expr()','data'",
    "more data"
  )
  result <- slim_extract_output_data(incomplete_output)
  expect_s3_class(result$data, "tbl_df")
})

test_that("handles multiple output blocks in sequence", {
  multi_output <- c(
    "<slimr_out:start>", "1,'test1','expr1()','data1'", "<slimr_out:end>",
    "<slimr_out:start>", "2,'test2','expr2()','data2'", "<slimr_out:end>",
    "<slimr_out:start>", "3,'test3','expr3()','data3'", "<slimr_out:end>"
  )
  result <- slim_extract_output_data(multi_output)
  expect_s3_class(result$data, "tbl_df")
  expect_equal(nrow(result$data), 3)
})

test_that("handles single-line output", {
  single_line <- c("<slimr_out:start>", "1,'test','expr()','single_value'", "<slimr_out:end>")
  result <- slim_extract_output_data(single_line)
  expect_s3_class(result$data, "tbl_df")
  expect_equal(nrow(result$data), 1)
})

# ==============================================================================
# Against SLiM itself
# ==============================================================================

test_that("slim_extract_genlight converts outputFull to genlight", {
  skip_if_not_installed("adegenet")
  skip_if_slim_not_installed()

  if(!on_covr()) {
    test_sim <- slim_script(
      slim_block_init_minimal(seed = 456, mutation_rate = 1e-6),
      slim_block_add_subpops(1, 50),
      slim_block(50, late(), {
        slimr_output(sim$outputFull(), "output")
      })
    ) %>%
      slim_run()

    if(on_ci()) {
      readr::write_rds(test_sim, file.path(covr_test_folder, "slim_extract_adv_gl_1.rds"))
    }
  } else {
    test_sim <- readr::read_rds(file.path(covr_test_folder, "slim_extract_adv_gl_1.rds"))
  }

  gl <- slim_extract_genlight(test_sim)
  muts <- slim_extract_full(test_sim$output_data, "mutations")

  expect_s4_class(gl, "genlight")
  expect_identical(adegenet::nInd(gl), 50L)
  expect_identical(adegenet::nLoc(gl), nrow(muts))
  m <- as.matrix(gl)
  expect_equal(as.vector(colSums(m)),
                   muts$prevalence[match(colnames(m), muts$unique_mut_id)])
})

test_that("slim_extract_genlight handles multiple generations with by parameter", {
  skip_if_not_installed("adegenet")
  skip_if_slim_not_installed()

  if(!on_covr()) {
    test_sim <- slim_script(
      slim_block_init_minimal(seed = 789, mutation_rate = 1e-6),
      slim_block_add_subpops(1, 50),
      slim_block(1, 100, late(), {
        slimr_output(sim$outputFull(), "output", do_every = 25)
      })
    ) %>%
      slim_run()

    if(on_ci()) {
      readr::write_rds(test_sim, file.path(covr_test_folder, "slim_extract_adv_gl_2.rds"))
    }
  } else {
    test_sim <- readr::read_rds(file.path(covr_test_folder, "slim_extract_adv_gl_2.rds"))
  }

  gl_by_gen <- slim_extract_genlight(test_sim, by = "generation")

  expect_s3_class(gl_by_gen, "tbl_df")
  expect_identical(gl_by_gen$generation, c(25L, 50L, 75L, 100L))
  expect_true(all(purrr::map_int(gl_by_gen$genlight, adegenet::nInd) == 50L))
})

test_that("slim_extract_genlight handles haplosome output", {
  skip_if_not_installed("adegenet")
  skip_if_slim_not_installed()

  if(!on_covr()) {
    test_sim <- slim_script(
      slim_block_init_minimal(seed = 321, mutation_rate = 1e-6),
      slim_block_add_subpops(1, 50),
      slim_block(50, late(), {
        slimr_output(p1$individuals$haplosomes$outputHaplosomes(), "genomes")
      })
    ) %>%
      slim_run()

    if(on_ci()) {
      readr::write_rds(test_sim, file.path(covr_test_folder, "slim_extract_adv_gl_3.rds"))
    }
  } else {
    test_sim <- readr::read_rds(file.path(covr_test_folder, "slim_extract_adv_gl_3.rds"))
  }

  gl <- slim_extract_genlight(test_sim)
  muts <- slim_extract_genome(test_sim$output_data, "mutations")

  expect_s4_class(gl, "genlight")
  expect_identical(adegenet::nInd(gl), 50L)
  m <- as.matrix(gl)
  expect_equal(as.vector(colSums(m)),
                   muts$prevalence[match(colnames(m), muts$unique_mut_id)])
})

test_that("slim_extract_genlight with name parameter filters correctly", {
  skip_if_not_installed("adegenet")
  skip_if_slim_not_installed()

  if(!on_covr()) {
    test_sim <- slim_script(
      slim_block_init_minimal(seed = 654, mutation_rate = 1e-6),
      slim_block_add_subpops(1, 50),
      slim_block(50, late(), {
        slimr_output(sim$outputFull(), "full_output")
        slimr_output(p1$individuals$haplosomes$outputHaplosomes(), "genome_output")
      })
    ) %>%
      slim_run()

    if(on_ci()) {
      readr::write_rds(test_sim, file.path(covr_test_folder, "slim_extract_adv_gl_4.rds"))
    }
  } else {
    test_sim <- readr::read_rds(file.path(covr_test_folder, "slim_extract_adv_gl_4.rds"))
  }

  gl_full <- slim_extract_genlight(test_sim, name = "full_output")
  expect_s4_class(gl_full, "genlight")
  expect_identical(adegenet::nInd(gl_full), 50L)
})

test_that("slim_results_to_data filters generations", {
  skip_if_slim_not_installed()

  if(!on_covr()) {
    test_sim <- slim_script(
      slim_block_init_minimal(seed = 999),
      slim_block_add_subpops(1, 50),
      slim_block(1, 100, late(), {
        slimr_output(p1$individualCount, "pop_size", do_every = 20)
      })
    ) %>%
      slim_run()

    if(on_ci()) {
      readr::write_rds(test_sim, file.path(covr_test_folder, "slim_extract_adv_gen_1.rds"))
    }
  } else {
    test_sim <- readr::read_rds(file.path(covr_test_folder, "slim_extract_adv_gen_1.rds"))
  }

  result_last <- slim_results_to_data(test_sim, generations = 0)
  expect_equal(nrow(result_last), 1)
  expect_equal(result_last$generation[1], 100)

  result_specific <- slim_results_to_data(test_sim, generations = c(20, 60))
  expect_equal(nrow(result_specific), 2)
  expect_true(all(result_specific$generation %in% c(20, 60)))
})
