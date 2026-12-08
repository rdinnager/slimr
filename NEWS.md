# slimr (development version)

**slimr 0.6.x supports only SLiM 6.x.** Use slimr 0.5.x with SLiM 5.x and
slimr 0.4.x with SLiM 4.x. There is no compatibility layer between them.

## Breaking changes

* Updated to the SLiM 6 API. The class, method and property tables (used for
  autocomplete, `slim_load_globals()` and the help pages) were regenerated
  from the SLiM 6.0 manual. They add the `Trait` class (abbreviation `Tr`),
  `initializeTrait()`, per-trait `Mutation` and `MutationType` methods such
  as `effectSizeForTrait()` and `setEffectSizeDistributionForTrait()`,
  `calcVD()`, `calcVG()` and `calcVP()`, and drop the members SLiM 6
  removed, such as `MutationType`'s `dominanceCoeff`, `distributionType` and
  `distributionParams` and `Mutation`'s `setSelectionCoeff()`.
* Output parsing reads SLiM 6's text format (version 9), with its trait
  values. Extracted mutation tables have `effect_size`, `dominance` and
  `hemizygous_dominance` columns, following SLiM 6's names, where slimr 0.5
  had `selection` and `dominance`; in a model with several traits each gets a
  suffix (`effect_size_height`, ...). Individual tables have the trait offset
  (`offset`, or `offset_<trait>`). Output from SLiM 4 or SLiM 5 now gives an
  error that names the slimr version to use.
* `slim_make_pop_input()` writes SLiM 6's population file format (version 9),
  the only one SLiM 6 reads. New arguments `traits`, `trait_type`,
  `trait_baseline`, `ind_offset`, `mut_effect` and `mut_hemi_dom` describe
  the model's traits; `mut_sel` is deprecated in favour of `mut_effect`.
  `mut_pos` is now used as given (SLiM positions start at 0); before, every
  position was shifted by one. Within each subpopulation, individuals are
  written females first, as SLiM numbers them. `snps` values other than 0, 1
  and 2, and `ind_sex` values other than all `"H"` or all `"M"`/`"F"`, are now
  errors.
* SLiM 6 tree sequences (`.trees` files) need pyslim 1.2.0b1 or later and
  tskit 1.0.3 or later to read in Python.
* `slim_setup()` installs SLiM 6.0 by default and accepts only SLiM 6.x
  versions. slimr refuses to run with SLiM older than 6.0, and warns when
  SLiM is newer than 6.x.
* `slim_extract_full()` and `slim_extract_genome()` name the haplosome table
  `genomes` (or `haplosomes`) with columns `unique_ind_id`, `haplosome`
  (1 or 2), `is_null` and `mut_list`, replacing the SLiM 4 era `gen_id` and
  `gen_type`.

## New features

* `mutationEffect()` takes an optional `trait`, SLiM 6's trait specifier:
  `slim_block(mutationEffect(m1, trait = "height"), ...)`.
* The extraction functions read every chromosome of a multi-chromosome model
  (0.5.0 read only the first), adding `chromosome` and `chromosome_type`
  columns, and `slim_extract_genlight()` sets the genlight's chromosomes.
* `slim_extract_full()` can extract `"traits"` and `"chromosomes"`.

## Bug fixes

* `r_inline()` finds objects in the environment `slim_block()` is called from,
  such as inside a function; before, it saw only global objects. Delayed
  inlining (`delay = TRUE`) is evaluated where `slim_script_render()` is called,
  and a script whose only unrendered parts are delayed inlines is now rendered.
* `r_inline()` shows single-element matrices and arrays correctly when a script
  is printed.
* `slim_script_render()` returns a script with nothing to render unchanged
  instead of saying it has already been rendered, and `template = list()` gives
  the missing-template error rather than a subscript error.
* Integer template values stay integers and are written without scientific
  notation (`100000`, not `1e+05`).
* `slim_extract_full()` and `slim_extract_genome()` with `expand_mutations`
  keep haplosomes that carry no mutations (as a row with `mut_id` `NA`).
* `slim_extract_genlight()` orders individuals the same way on every run.
* `slim_results_to_data()` accepts a vector of generations.
* `slim_make_pop_input()` drops loci with missing values without misaligning
  the remaining loci, and works with one individual or one locus.

# slimr 0.5.0


**slimr 0.5.x supports only SLiM 5.x.** Each slimr 0.N.x release supports one
major version of SLiM: use slimr 0.4.x with SLiM 4.x. There is no
compatibility layer between them.

## Breaking changes

* Updated to the SLiM 5 API. The SLiM class, method and property tables
  (used for autocomplete, `slim_load_globals()` and the help pages) were
  regenerated from the SLiM 5 manual. The `Genome` class is now `Haplosome`,
  `genomes` properties are now `haplosomes`, and SLiM 5's new `Plot` class and
  about 60 new methods and properties are included. SLiM 4 methods removed
  in SLiM 5 (for example `outputMS()`, `outputVCF()`, `readFromMS()`,
  `readFromVCF()` on genomes) are gone from the documentation.
* slimr now requires R 4.1.0 or later (the code uses the native pipe `|>`).
* slimr now refuses to run with SLiM older than 5.0, and warns when SLiM is
  newer than 5.x.
* `slim_setup()` installs SLiM 5.2 by default (`slim_version = "stable"`) and
  accepts only SLiM 5.x versions.
* `slim_make_pop_input()` writes SLiM 5's population file format (version 8),
  because SLiM 5 cannot read older versions. Its new `chromosome_end`
  argument must match the last position of the model's chromosome (by
  default, the largest mutation position). `version` accepts only 8.
  A user-supplied `mut_pop` was previously ignored; it is now used.
  Per-locus arguments (`mut_pos`, `mut_type`, ...) of the wrong length, and
  empty `snps` matrices, are now errors; previously they were recycled and
  wrote an invalid file.
* `slim_setup(method = "binary")` no longer downloads the SLiM 4.1 Windows
  executable. It stops with advice to use `method = "conda"`, which now works
  on Windows, macOS and Linux.

## Other changes

* Output parsing reads SLiM 5's `outputFull()` and `outputHaplosomes()`
  formats (haplosomes in place of genomes, individuals without genome ids,
  one block per chromosome). `slim_extract_full()`, `slim_extract_genome()`
  and `slim_extract_genlight()` work with SLiM 5 output.
* `slim_extract_genlight()` accepts output from `outputHaplosomes()`.
* Fixed `slim_extract_genlight()` attaching locus names and positions in a
  different order from the genotype columns, and adding a spurious `NA` locus
  when a haplosome carried no mutations.
* Fixed the `print()` method for `slimr_script` objects with several code
  blocks.
* Output parsing uses `readr::read_table()` in place of `readr::read_table2()`,
  which readr 2.2.0 removed; slimr now requires readr 2.0.0 or later.
* Much larger test suite.
* The GitHub Actions checks build SLiM 5.2.

## Known issues

* For models with more than one chromosome, the extraction functions read
  only the first chromosome, with a warning.

These were found by the new tests and will be fixed in slimr 0.6.0:

* `r_inline()` cannot see variables defined inside a function that calls
  `slim_block()` or `slim_script()`, such as a `test_that()` block.
* `r_template()` can crash R when used with `unquote_strings = TRUE`, or with
  integer default values.
* `slim_extract_full()` with `expand_mutations` gives wrongly sized results
  when some haplosomes carry no mutations or mutation data contain `NA`s.

# slimr 0.4.1

* Enhanced `slim_setup()` function with improved reliability and user experience:
  - Added automatic conda Terms of Service acceptance to prevent installation failures
  - Implemented download retry logic with exponential backoff for more reliable binary downloads
  - Added structured error messages with platform-specific guidance and troubleshooting steps
  - Added post-installation verification that automatically tests the SLiM installation
  - Added informative progress messages throughout the installation process
  - `slim_version` parameter now accepts specific version numbers (e.g., "4.2.2", "5.1") in addition to "stable" (default: SLiM 4.2.2)
  - Warns users about potential compatibility issues when installing SLiM 5.x

# slimr 0.4.0

* Updated `slimr` to be fully compatible with SLiM v4.1 updates
* Changed `SLIM_HOME` environmental variable to `SLIMR_PATH`, which now should be
set with the full path to the SLiM executable, not just the directory containing it
* Updated `slim_setup()` function which now provides cross-platform automatic installation using conda via the `reticulate` package. Now it should not be necessary for users to manually install SLiM any more
* Simplified `slim_run()` API and temporarily removed ability to use R callbacks (the plan is to eventually replace this functionality with a new '`slimr` verb' function)
* Added new '`slimr` verb' `r_message()`. `r_message()` can be called in a `slim_block()` to print a message to the R console while the SLiM simulation is running. This is useful for debugging and monitoring progress of a simulation.
* `slim_run()` with `progress = TRUE` now produces a progress bar for any simulation (previously it only worked if you created output with `r_output()`) and is much more efficient (produces less overhead)
* `slim_script_render_dots()` function added. It works just like `slim_script_render()`, but accepts values to be filled in a templated `slimr_script` as named arguments. For example `slim_script_render_dots(x, mut_rate = c(1e-6, 1e-7))` will render the `slimr_script` called `x` with `mut_rate` set to `1e-6` and `1e-7`. This can sometimes be less verbose than using a list or data frame to fill in a templated `slimr_script`, especially useful when you simply want to test different values quickly.


# slimr 0.3.0

* Added `slim_auto()` function to automatically insert `r_template()` and `r_inline()` statement in useful places in a `slimr_script`, based on computational graph analysis
* Added `as_slimr_code()` function, which is similar to `as_slimr_script()`, which converts SLiM code as a character vector into a `slimr_script` object, but `as_slimr_code()` returns the code necessary to create the `slimr_script` instead. this allows copy and pasting the text into the R console or IDE so that it can be subsequently edited and modified.
* Added vignette showing how to create a multispecies model in `slimr`, and documented the multispecies feature in the documentation for `slim_block()`

# slimr 0.2.1

* allow user to manually set SLiM executable directory with `SLIM_HOME` environmental variable

# slimr 0.2.0

* all SLiM callbacks now supported
* slimr now fully supports SLiM versions 4.0 and greater, including support for 
multispecies models (though these have been extensively tested yet) and are currently undocumented
* slimr verbs are now prefixed with `r_` (e.g. `r_output`, `r_inline`, `r_template`). 
The old version `slimr_` prefixed version are still available for backwards 
compatibility, but should be considered soft-deprecated

# slimr 0.1.0

* SLiM Classes available for help with autocomplete now have nested class objects 
(e.g. `sim$subpopulations` references a `Subpopulation` object, so you can then 
autocomplete `sim$subpopulations$individuals`, for example)
* `$` accessor can now be used in place of SLiM's `.` operator. (previously
user's always had to use `%.%` to represent `.`)
* `slimr` now replaces any `<-` assignment operators in SLiM code with `=`.

# slimr 0.0.0.9001

* `slim_run()` function runs a `slimr_script` in SLiM and collects results
* `slimr` 'verbs' implemented (`slimr_template()`, `slimr_inline()`, and 
`slimr_output()`). These can be used inside SLiM coding block to powerful effect!
* `slim_block()` creates blocks of SLiM code, and `slim_script()` puts them 
together into scripts.
* Package functional


# slimr 0.0.0.9000

* Added a `NEWS.md` file to track changes to the package.
