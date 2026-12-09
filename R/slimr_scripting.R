#' Create a SLiMR script
#'
#' Setup a SLiMR script. Each argument should be a call to \code{\link{slim_block}}.
#' See details for more information.
#'
#' @param ... A list of \code{\link{slim_block}} objects comprising a SLiM script
#' (written in slimr code)
#'
#' @return A \code{slim_script} object that can be used with
#' \code{\link{slim_run}} or converted into a text file for use with
#' SLiM directly using \code{\link{as_slim_text}}.
#' @export
#'
#' @examples
#'slim_script(
#'    slim_block(initialize(),
#'           {
#'             initializeMutationRate(1e-7);
#'             initializeMutationType("m1", 0.5, "f", 0.0);
#'             initializeGenomicElementType("g1", m1, 1.0);
#'             initializeGenomicElement(g1, 0, 99999);
#'             initializeRecombinationRate(1e-8);
#'           }),
#'    slim_block(1,
#'           {
#'             sim.addSubpop("p1", 500);
#'           }),
#'    slim_block(10000,
#'           {
#'             sim.simulationFinished();
#'           })
#')
slim_script <- function(...) {

  slimr_template_attr <- slimr_inline_attr <- slimr_output_attr <- NULL

  script_list <- list(...)

  classes <- purrr::map_lgl(script_list,
                                 ~inherits(.x, "slimr_block"))

  if(!any(classes)) {
    rlang::abort("slim_script only accepts arguments that are slim_block function calls or their results.")
  }

  .call <- sys.call()

  inline_envs <- block_envs(script_list, rlang::caller_env())

  n_row <- length(script_list)

  script <- script_list %>%
    purrr::transpose() %>%
    purrr::simplify_all()

  block_names = paste0("block_", stringr::str_pad(seq_len(n_row),
                                                 nchar(trunc(n_row)),
                                                 pad = "0"))

  # block_names = ifelse(script$callback == "initialize()",
  #                      "block_init",
  #                      block_names)
  #
  # if(!"block_init" %in% block_names) {
  #   rlang::warn("The arguments do not include an initialize block (use an initialize()
  #           callback to create one) and so the resulting script will not be a valid SLiM
  #           script. You can add an initialize block later through concatenation (using c())")
  # }


  suppressWarnings(end_gen <- max(as.numeric(c(script$start_gen, script$end_gen)), na.rm = TRUE))
  if(is.infinite(end_gen)) {
    end_gen <- ""
  }

  script$end_gen <- purrr::map_chr(script$end_gen,
                              ~glue::glue(.x, .na = NULL) %>%
                                as.character())

  code <- vctrs::list_unchop(script$code)

  ## process inlining
  c(code, slimr_inline_attr) %<-% process_inline(code, block_names,
                                                 slimr_inline_attr =
                                                   dplyr::tibble(block_name = block_names,
                                                                 code_for_slim = NA,
                                                                 code_for_display = NA),
                                                 envs = inline_envs)

  code <- new_slimr_code(code)

  ## process for template
  c(code, slimr_template_attr) %<-% process_template(code, block_names)

  code <- new_slimr_code(code)

  ## process for output

  c(code, slimr_output_attr) %<-% process_output(code, block_names)

  code <- purrr::map(code,
                     ~unlist(.x))

  #code <- SLiMify_all(code)


  code <- new_slimr_code(code)


  species <- purrr::map(script_list, ~attr(.x, "species"))
  spec_null <- purrr::map_lgl(species, is.null)
  if(all(spec_null)) {
    species <- NULL
  } else {
    species <- purrr::map_if(species,
                             is.null,
                             ~ NA_character_,
                             .else = ~ .x)
  }

  script <- new_slimr_script(block_name = block_names,
                             block_id = script$block_id,
                             start_gen = script$start_gen,
                             end_gen = script$end_gen,
                             callback = script$callback,
                             code = code,
                             species = species,
                             slimr_inline = slimr_inline_attr,
                             slimr_output = slimr_output_attr,
                             slimr_template = slimr_template_attr,
                             slimrlang_orig = .call,
                             script_info = list(end_gen = as.numeric(end_gen),
                                                rendered = FALSE))

  if(!has_delayed_inline(code) &
     !any(!is.na(slimr_template_attr$var_names))) {
    attr(script, "script_info")$rendered <- TRUE
  }

  script
}


#' Setup a SLiM code block
#'
#' \code{slim_block} sets up and Eidos event code block. See details for how to specify the arguments correctly.
#'
#' @param ... A list of arguments corresponding to elements in SLiM code blocks.
#' See details for more information on how to specify these arguments.
#'
#' @details  An Eidos event is a block of Eidos code that
#' is executed every generation, within a generation range, to perform a desired task. The syntax of an
#' Eidos event declaration in \code{slimr} mimics that of the Eidos (e.g. SLiM) language itself (see SLiM manual).
#' It looks like this:
#'   \code{slim_block([species_id = ][id,] [start_gen, [end_gen,]], [slim_callback,] \{ ... \})}
#'   where [ ] specifies that the code is optional.
#' The minimum required is a single argument containing Eidos code. This will be run in every generation
#' with slim_callback \code{early()}, the default for Eidos events. You can also optionally specify an id
#' for the SLiM code block, which will be the first argument. This is optionally followed by a starting
#' generation (start_gen). If only a starting generation is specified, the event will run only in that generation. Next
#' comes an optional end generation (end_gen), which, if specified, will tell SLiM to run the event every generation
#' between start_gen and end_gen. The special value of \code{..} can be used for end_gen instead, which is shorthand for
#' the last generation (in other words, run the event every generation between start_gen and the last generation used else
#' where in the script). After end_gen is an optional callback, which corresponds to an Eidos callback. The following are
#' valid Eidos callbacks:
#' \itemize{
#' \item{\code{early()}}
#' \item{\code{late()}}
#' \item{\code{initialize()}}
#' \item{\code{fitness(mut_type_id, subpop_id)}}
#' \item{\code{mateChoice(subpop_id)}}
#' \item{\code{modifyChild(subpop_id)}}
#' \item{\code{recombination(subpop_id)}}
#' \item{\code{interaction(int_type_id, subpop_id)}}
#' \item{\code{reproduction(subpop_id, sex)}}
#' }
#'
#' Multispecies models are supported (if using SLiM >= 4.0), by using a single named argument where the argument name is
#' a species id (e.g. \code{slim_block(species_id = early())} would create a block that would run early in every generation and
#' apply only to species \code{species_id}). Note that any of the arguments can be named, but only one. It is usually easiest to
#' name the first argument specified in \code{slim_block()}. This may seem a somewhat unusual way to specify a species id but it
#' was the simplest way to support multispecies models without changing the syntax of \code{slim_block()} much and maintaining
#' the conciseness of block declarations which is a hallmark of SLiM and \code{slimr}.
#'
#' @return A slimr_block object. This is of little use outside a \code{\link{slim_script}}
#' function call.
#' @export
#'
#' @examples
#' slim_script(slim_block("s1", 1, 10000, late(), {print("Hello World!")}))
slim_block <- function(...) {

  args <- rlang::enexprs(...)

  n_args <- length(args)

  if(n_args > 5) {
    rlang::abort("You've provided too many arguments. There shouldn't be more than 5 at max (block id, start generation, end generation, callback function, and slimr_code block expression)")
  }

  if(n_args < 1) {
    rlang::abort("slim_block requires at least one argument")
  }

  if(!is.call(args[[n_args]])) {
    rlang::abort("The last argument of slim_block should be a valid slimr_code block expression.")
  }

  spec <- names(args)[names(args) != ""]
  if(length(spec) == 0) {
    spec <- NULL
  }
  if(length(spec) > 1) {
    rlang::abort("If any arguments are named it should be exactly one argument (and the name should be the name of a species in the SLiM model)")
  }

  #code <- deparse(args[[n_args]], width.cutoff = 500, control = NULL)
  code <- expr_deparse_fast(args[[n_args]]) # %>%
    # slimr_code_replace_arrows() %>%
    # slimr_code_replace_dollars()

  if(code[1] == "{") {
    code <- code[-c(1L, length(code))]
  }

  #code <- SLiMify(code)

  code <- new_slimr_code(list(code))

  if(n_args > 1L) {
    other_args <- args[-n_args]

    ddots <- unlist(lapply(other_args, function(x) class(x) == "name" & x == ".."))
    if(sum(ddots) > 1) {
      rlang::abort(".. can only be used once in a slim_block function call")
    }

    if(sum(ddots) == 1) {
      other_args[[which(ddots)]] <- ".."
    }

    args_eval <- lapply(other_args, eval_block_arg)
    if(sum(ddots) == 1) {
      class(args_eval[[which(ddots)]]) <- "na"
    }
    arg_signature <- lapply(args_eval, class)
    arg_signature <- lapply(arg_signature, function(x) ifelse(x %in% c("integer", "slimr_ticks"), "numeric", x))

    if(any(unlist(arg_signature) == "name")) {
      if(any(unlist(arg_signature)[unlist(arg_signature) == "name"] != "")) {
        rlang::abort(paste0("Invalid use of a name in arguments. Problem argument(s) are ",
                    paste(which(unlist(arg_signature)[unlist(arg_signature) == "name"] != ".."))))
      }
    }

    arg_signature <- purrr::map_chr(arg_signature,
                                    ~stringr::str_sub(.x, 1, 2)) %>%
      paste0(collapse = "")

    block_row <- switch(
      arg_signature,
      chnunuca = list(block_id = args_eval[[1]],
                      start_gen = tick_text(args_eval[[2]]),
                      end_gen = tick_text(args_eval[[3]]),
                      callback = args_eval[[4]],
                      code = code),

      chnunaca = list(block_id = args_eval[[1]],
                      start_gen = tick_text(args_eval[[2]]),
                      end_gen = "{end_gen}",
                      callback = args_eval[[4]],
                      code = code),

      nunuca = list(block_id = NA_character_,
                    start_gen = tick_text(args_eval[[1]]),
                    end_gen = tick_text(args_eval[[2]]),
                    callback = args_eval[[3]],
                    code = code),

      nunaca = list(block_id = NA_character_,
                    start_gen = tick_text(args_eval[[1]]),
                    end_gen = "{end_gen}",
                    callback = args_eval[[3]],
                    code = code),

      chnuca = list(block_id = args_eval[[1]],
                    start_gen = tick_text(args_eval[[2]]),
                    end_gen = NA_character_,
                    callback = args_eval[[3]],
                    code = code),

      chnunu = list(block_id = args_eval[[1]],
                    start_gen = tick_text(args_eval[[2]]),
                    end_gen = tick_text(args_eval[[3]]),
                    callback = "early()",
                    code = code),

      chnuna = list(block_id = args_eval[[1]],
                    start_gen = tick_text(args_eval[[2]]),
                    end_gen = "{end_gen}",
                    callback = "early()",
                    code = code),

      nunu = list(block_id = NA_character_,
                  start_gen = tick_text(args_eval[[1]]),
                  end_gen = tick_text(args_eval[[2]]),
                  callback = callbacks$early(),
                  code = code),

      nuna = list(block_id = NA_character_,
                  start_gen = tick_text(args_eval[[1]]),
                  end_gen = "{end_gen}",
                  callback = callbacks$early(),
                  code = code),

      chnu = list(block_id = args_eval[[1]],
                  start_gen = tick_text(args_eval[[2]]),
                  end_gen = NA_character_,
                  callback = callbacks$early(),
                  code = code),

      chca = list(block_id = args_eval[[1]],
                  start_gen = NA_character_,
                  end_gen = NA_character_,
                  callback = args_eval[[2]],
                  code = code),

      nuca = list(block_id = NA_character_,
                  start_gen = tick_text(args_eval[[1]]),
                  end_gen = NA_character_,
                  callback = args_eval[[2]],
                  code = code),

      ch = list(block_id = args_eval[[1]],
                start_gen = NA_character_,
                end_gen = NA_character_,
                callback = callbacks$early(),
                code = code),

      nu = list(block_id = NA_character_,
                start_gen = tick_text(args_eval[[1]]),
                end_gen = NA_character_,
                callback = callbacks$early(),
                code = code),

      ca = list(block_id = NA_character_,
                start_gen = NA_character_,
                end_gen = NA_character_,
                callback = args_eval[[1]],
                code = code),

      list(block_id = NA,
           start_gen = NA,
           end_gen = NA,
           callback = NA,
           code = NA)
    )

  } else {

    ## no ticks given: the block runs in every tick
    block_row <- list(block_id = NA_character_,
                      start_gen = NA_character_,
                      end_gen = NA_character_,
                      callback = "early()",
                      code = code)

  }

  if(all(sapply(block_row, is.na))) {
    rlang::abort("You have input an invalid combination of arguments, please see documentation of slim_block for details on how to specify its arguments.")
  }

  ## an end tick of Inf leaves the range open (`1000: late()` in SLiM)
  if(identical(block_row$end_gen, "Inf")) {
    block_row$end_gen <- ""
  }

  if(block_row$callback == "initialize()") {
    block_row$start_gen <- NA_character_
    block_row$end_gen <- NA_character_
  }

  attr(block_row, "species") <- spec
  ## where r_inline() looks up the objects it inlines
  attr(block_row, "env") <- rlang::caller_env()

  class(block_row) <- "slimr_block"

  block_row

}

#' Specify an Eidos function to be included in the SLiM script
#'
#' @param ... List of arguments specified using Eidos's argument syntax (which includes type specification; see details)
#' @param name Name of function being created.
#' @param return_type Type of the functions return, using Eidos' type syntax (see details)
#' @param body SLiM / Eidos code to be executed in the body of the function.
#' Can also be an R function, in which case the body of the R function is
#' used.
#'
#' @return A \code{slimr_block} object (only useful with the context of a \code{\link{slim_script}}) call.
#' @export
#' @examples
#' test_sim <- slim_script(
#'   slim_function("o<Subpopulation>$ subpop1", "o<Subpopulation>$ subpop2",
#'                name = "calculateFST",
#'                return_type = "f$", body = function(subpop1, subpop2) {
#'                  p1_p = sim.mutationFrequencies(subpop1);
#'                  p2_p = sim.mutationFrequencies(subpop2);
#'                  mean_p = (p1_p + p2_p) / 2.0;
#'                  H_t = 2.0 * mean_p * (1.0 - mean_p);
#'                  H_s = p1_p * (1.0 - p1_p) + p2_p * (1.0 - p2_p);
#'                  fst = 1.0 - H_s/H_t;
#'                  fst = fst[isFinite(fst)]; ## exclude muts where mean_p is 0.0 or 1.0
#'                  return(mean(fst));
#'                }),
#'   slim_block_init_minimal(mutation_rate = 1e-6),
#'   slim_block_add_subpops(2, 100),
#'   slim_block(1, 20, late(), {
#'     r_output(calculateFST(p1, p2), "out", do_every = 10)
#'   })
#' )
#' test_sim
slim_function <- function(..., name, return_type = "f$", body) {
  args <- list(...)

  ## body is SLiM code: capture it unevaluated, whether it is given as
  ## `{ ... }`, a `function(...) { ... }` expression or a function object
  body_expr <- rlang::enexpr(body)
  if(rlang::is_call(body_expr, "function")) {
    body <- body_expr[[3]]
  } else if(rlang::is_call(body_expr, "{")) {
    body <- body_expr
  } else if(inherits(body, "function")) {
    body <- rlang::fn_body(body)
  } else {
    body <- body_expr
  }

  if(!is.call(body)) {
    rlang::abort("body argument of slim_block should be a valid slimr_code block expression.")
  }

  code <- deparse(body, width.cutoff = 500, control = NULL)

  if(code[1] == "{") {
    code <- code[-c(1L, length(code))]
  }

  code <- new_slimr_code(list(code))

  block_row <- list(block_id = "function",
                    start_gen = NA_character_,
                    end_gen = NA_character_,
                    callback = paste0(paste0("(", return_type, ")"),
                                      name,
                                      paste0("(", paste(args, collapse = ", "), ")")),
                    code = code)
  class(block_row) <- "slimr_block"

  block_row
}

#' slimrlang stub for the SLiM '.' operator
#'
#' Use this in place of '.' from SLiM to specify a method or a property coming from a
#' particular SLiM class. Note that the R function is a stub, it does not do anything in R
#' (except bring up this documentation). It will only do anything useful when used inside
#' a \code{\link{slim_block}} function further nested in a \code{\link{slim_script}}
#' function call, where it will be translated into valid SLiM code as part of a full SLiM script.
#'
#' @param lhs Object of class \code{rhs}, to extract methods or properties from
#' @param rhs SLiM class R object (such as \code{Subpopulation}, \code{.M}, etc.). Type \code{\link{slim_classes}} for a table of possible values.
#'
#' @export
#'
#' @section Copyright:
#'  This is documentation for a function in the SLiM software, and has been reproduced from the official manual,
#'  which can be found here: \url{http://benhaller.com/slim/SLiM_Manual.pdf}. This documentation is
#'  Copyright © 2016–2020 Philipp Messer. All rights reserved. More information about SLiM can be found
#'  on the official website: \url{https://messerlab.org/slim/}
#' @author Benjamin C Haller (\email{bhaller@benhaller.com}) and Philipp W Messer (\email{messer@cornell.edu})
#' @examples
#' slim_script(
#'   slim_block_init_minimal(mutation_rate = 1e-6),
#'   slim_block(1, early(), {
#'     sim%.%Sp$addSubpop("p1", 100);
#'   })
#' )
`%.%` <- function(lhs, rhs) {
  print(paste0(lhs, ".", rhs))
  ?`%.%`
}

#' slimrlang stub for the first part of the SLiM ternary operator (\code{condition ? yes else no}).
#'
#' This is used in conjunction with %else% to use the SLiM ternary operator in \code{slimrlang}
#' which will make the code valid in R. Note that the R function is a stub, it does not do anything in R
#' (except bring up this documentation). It will only do anything useful when used inside
#' a \code{\link{slim_block}} function further nested in a \code{\link{slim_script}}
#' function call, where it will be translated into valid SLiM code as part of a full SLiM script.
#'
#' @param lhs A condition
#' @param rhs A SLiM expression to be executed if the condition is \code{TRUE}
#'
#' @export
#'
#' @section Copyright:
#'  This is documentation for a function in the SLiM software, and has been reproduced from the official manual,
#'  which can be found here: \url{http://benhaller.com/slim/SLiM_Manual.pdf}. This documentation is
#'  Copyright © 2016–2020 Philipp Messer. All rights reserved. More information about SLiM can be found
#'  on the official website: \url{https://messerlab.org/slim/}
#' @author Benjamin C Haller (\email{bhaller@benhaller.com}) and Philipp W Messer (\email{messer@cornell.edu})
#' @examples
#' slim_script(slim_block_init_minimal(),
#'             slim_block(cat(fixed %?% "FIXED\\n" %else% "LOST\\n"))) |>
#'   as_slim_text() |>
#'   cat()
`%?%` <- function(lhs, rhs) {
  print(paste0(lhs, " ? ", rhs))
  ?`%?%`
}

#' slimrlang stub for the second part of the SLiM ternary operator (\code{condition ? yes else no}).
#'
#' This is used in conjunction with %?% to use the SLiM ternary operator in \code{slimrlang}
#' which will make the code valid in R. Note that the R function is a stub, it does not do anything in R
#' (except bring up this documentation). It will only do anything useful when used inside
#' a \code{\link{slim_block}} function further nested in a \code{\link{slim_script}}
#' function call, where it will be translated into valid SLiM code as part of a full SLiM script.
#'
#' @param lhs A SLiM expression to be executed if the condition (before the companion %?%)
#' is \code{TRUE}
#' @param rhs A SLiM expression to be executed if the condition (before the companion %?%)
#' is \code{FALSE}
#'
#' @export
#'
#' @section Copyright:
#'  This is documentation for a function in the SLiM software, and has been reproduced from the official manual,
#'  which can be found here: \url{http://benhaller.com/slim/SLiM_Manual.pdf}. This documentation is
#'  Copyright © 2016–2020 Philipp Messer. All rights reserved. More information about SLiM can be found
#'  on the official website: \url{https://messerlab.org/slim/}
#' @author Benjamin C Haller (\email{bhaller@benhaller.com}) and Philipp W Messer (\email{messer@cornell.edu})
#' @inherit %?% examples
`%else%` <- function(lhs, rhs) {
  print(paste0(lhs, " ? ", rhs))
  ?`%?%`
}

#' Render a SLiM script with special slimrlang formatting
#'
#' If your \code{slimr_script} object has made use of special \code{slimrlang}
#' syntax \code{\link{slimr_template}}, this function will 'render' the \code{slimr_script}
#' into valid SLiM syntax, ready to be run with SLiM or \code{\link{slim_run}}
#'
#' @param slimr_script The \code{slimr_script} object to be rendered
#' @param template A list or data.frame containing values for any templated variables. If a list,
#' it must be named, where the names correspond to the variables. If a list of lists, the inner
#' lists must be named with the variable names, and \code{slim_script_render} will render a
#' separate \code{slimr_script} for each top-level list element and return it as a \code{slimr_script_coll}
#' object. If a \code{data.frame} (or \code{tibble}), then the column names should match the templated
#' variables, and \code{slim_script_render} will render a separate \code{slimr_script} for each row
#' and return it as a \code{slimr_script_coll} object.
#' @param replace_NAs Should \code{NA} values in the template be replaced by their default values?
#' @param reps Should the rendered script be replicated? If greater than 1, a \code{slimr_script_coll}
#' will be returned. This can also be used with a \code{slimr_script} object that has already been
#' rendered, in which case it will just repeat the rendered script in the result.
#' @param parallel Should the rendering be done in parallel when rendering multiple scripts? Requires
#' the \code{furrr} package and will use the plan set by \code{future::\link[future]{plan}}
#' @param portable If `TRUE`, the the script will be rendered in a 'portable' format, which allows
#' the script to be modified in another program such as SLiMGUI, and then reimported into R, while maintaining
#' `slimr` features. This has not been implemented yet and so this is currently not used.
#'
#' @return A rendered `slimr_script_coll` object
#' @export
#'
#' @examples
#' test_sim <- slim_script(
#'   slim_block_init_minimal(mutation_rate = r_template("mu", 1e-7)),
#'   slim_block_add_subpops(1, 100),
#'   slim_block(1, 20, late(), {
#'     r_output(sim.outputFull(), "out", do_every = 10)
#'   })
#' ) %>%
#'   slim_script_render(data.frame(mu = c(1e-7, 1e-6, 1e-5)))
#' test_sim
slim_script_render <- function(slimr_script, template = NULL, replace_NAs = TRUE,
                                reps = 1, parallel = FALSE, portable = FALSE) {

  if(parallel) {
    assert_package("furrr")
  }

  ## where delayed r_inline() calls look up their objects
  render_env <- rlang::caller_env()

  if(length(template) == 0) {
    template <- NULL
  }

  script_info <- attr(slimr_script, "script_info")
  if(script_info$rendered && !isTRUE(script_info$render_done) && is.null(template)) {
    ## nothing to render (no templating, no delayed inlining)
    if(reps > 1) {
      return(new_slimr_script_coll(replicate(reps, slimr_script, simplify = FALSE)))
    }
    return(slimr_script)
  }

  if(script_info$rendered) {
    if(reps > 1) {
      new_scripts <- replicate(reps, slimr_script, simplify = FALSE) %>%
        new_slimr_script_coll()
      return(new_scripts)
    } else {
      rlang::abort("This script has already been rendered. Rendering twice is not supported. To create a new version of the script rerender the unrendered script.")
    }
  }

  list_length_1 <- FALSE
  slimr_template_attr <- attr(slimr_script, "slimr_template")
  slimr_output_attr <- attr(slimr_script, "slimr_output")
  # if(any(!is.na(slimr_output_attr$file_name))) {
  #   output_templating <- any(stringr::str_detect(slimr_output_attr$file_name, "..(.*?).."))
  # } else {
    output_templating <- FALSE
  #}
  if(any(!is.na(slimr_template_attr$var_names)) | output_templating) {
    if(is.null(template)) {
      not_all_defaults <- any(is.na(unlist(slimr_template_attr$defaults)[!is.na(slimr_template_attr$var_names)]))
      if(not_all_defaults) {
        rlang::abort("This slimr_script has templated variables without defaults, so you must provide a template argument (a list or a data.frame).")
      }
    } else {
      if(inherits(template, "data.frame")) {
        template <- purrr::transpose(template)
      } else {
        if(!inherits(template, "list")) {
          rlang::abort("The template argument must be a list or inherit from a data.frame")
        }
      }
    }

    if(!inherits(template[[1]], "list")) {
      list_length_1 <- TRUE
      template <- list(template)
    }

    if(parallel) {
      new_scripts <- furrr::future_map(template,
                                ~replace_double_dots(slimr_script,
                                                     .x,
                                                     slimr_template_attr = slimr_template_attr,
                                                     replace_NAs = replace_NAs),
                                .options = furrr::furrr_options(globals = FALSE,
                                                                seed = TRUE))
    } else {
      new_scripts <- purrr::map(template,
                                ~replace_double_dots(slimr_script,
                                                     .x,
                                                     slimr_template_attr = slimr_template_attr,
                                                     replace_NAs = replace_NAs))
    }

    ## templating in output?
    if(output_templating) {
      file_names <- purrr::map(template,
                               ~slimr_replace_file_names(.x, slimr_output_attr$file_name))
      new_scripts <- purrr::map2(new_scripts, file_names,
                                ~{attr(.x, "slimr_output")$file_name <- dplyr::na_if(.y, "NA"); .x})
    }

    if(parallel) {
      new_scripts <- furrr::future_map(new_scripts,
                                       ~reprocess_script(.x, env = render_env),
                                       .options = furrr::furrr_options(globals = FALSE,
                                                                       seed = TRUE))
    } else {
      new_scripts <- purrr::map(new_scripts,
                                ~reprocess_script(.x, env = render_env))
    }

    if(list_length_1) {
      new_scripts <- new_scripts[[1]]
    }

  } else {

    ## no templating: only delayed r_inline() calls are left to evaluate
    new_scripts <- reprocess_script(slimr_script, env = render_env)
    list_length_1 <- TRUE

  }

  if(!list_length_1) {
    new_scripts <- new_slimr_script_coll(new_scripts)
  }

  if(reps > 1) {
    if(inherits(new_scripts, "slimr_script")) {
      new_scripts <- replicate(reps, new_scripts, simplify = FALSE) %>%
        new_slimr_script_coll()
    } else {
      new_scripts <- replicate(reps, new_scripts, simplify = FALSE) %>%
        vctrs::list_unchop()
    }
  }

  attr(new_scripts, "script_info")$rendered <- TRUE
  attr(new_scripts, "script_info")$render_done <- TRUE

  new_scripts

}

## does the code still hold r_inline() calls made with delay = TRUE?
has_delayed_inline <- function(code) {
  any(stringr::str_detect(as.character(code), "(?<![A-Za-z0-9_.])(slimr_)?r_inline\\("))
}

#' Version of `slim_script_render()` that takes dots (named arguments) instead of a
#' template list
#'
#' @inheritParams slim_script_render
#' @param ... Named arguments that will be used to replace templated variables in
#' the script. The names of the arguments must match the names of the templated
#' variables.
#'
#' @return A rendered `slimr_script_coll` object
#'
#' @export
#'
#' @examples
#' test_sim <- slim_script(
#'   slim_block_init_minimal(mutation_rate = r_template("mu", 1e-7)),
#'   slim_block_add_subpops(1, 100),
#'   slim_block(1, 20, late(), {
#'     r_output(sim.outputFull(), "out", do_every = 10)
#'   })
#' ) %>%
#'   slim_script_render_dots(mu = c(1e-7, 1e-6, 1e-5))
#' test_sim
slim_script_render_dots <- function(slimr_script, ..., replace_NAs = TRUE,
                                    reps = 1, parallel = FALSE, portable = FALSE) {

  dots <- rlang::list2(...)

  slim_script_render(slimr_script, template = purrr::transpose(dots),
                     replace_NAs = replace_NAs,
                     reps = reps, parallel = parallel, portable = portable)

}

slimr_replace_file_names <- function(template, file_name) {
  purrr::map_chr(file_name,
             ~glue::glue_data(.x = template,
                              .x,
                              .open = "..",
                              .close = "..",
                              .na = NA_character_))
}

reprocess_script <- function(script, env = rlang::global_env()) {

  slimr_inline_attr <- NULL

  code <- code(script)

  block_names <- vctrs::field(script, "block_name")

  ## process inlining
  c(code, slimr_inline_attr) %<-% process_inline(code, block_names,
                                                 slimr_inline_attr =
                                                   attr(script, "slimr_inline"),
                                                 envs = env)

  code <- new_slimr_code(code)

  ## process for template
  c(code, slimr_template_attr) %<-% process_template(code, block_names)

  code <- new_slimr_code(code)

## process for output

  c(code, slimr_output_attr) %<-% process_output(code, block_names)

  code <- purrr::map(code,
                     ~unlist(.x))

  code <- new_slimr_code(code)

  block_id <- vctrs::field(script, "block_id")
  start_gen <- vctrs::field(script, "start_gen")
  end_gen <- vctrs::field(script, "end_gen")
  callback <- vctrs::field(script, "callback")
  species <- attr(script, "species")
  slimr_output_attr <- attr(script, "slimr_output")
  slimr_template_attr <- attr(script, "slimr_template")
  slimr_lang_orig <- attr(script, "slimr_lang_orig")
  script_info <- attr(script, "script_info")

  script <- new_slimr_script(block_name = block_names,
                             block_id = block_id,
                             start_gen = start_gen,
                             end_gen = end_gen,
                             callback = callback,
                             code = code,
                             species = species,
                             slimr_inline = slimr_inline_attr,
                             slimr_output = slimr_output_attr,
                             slimr_template = slimr_template_attr,
                             slimrlang_orig = slimr_lang_orig,
                             script_info = script_info)

  script

}

#' @export
print.slimr_block <- function(x, ...) {
  cat("A slimr_block:\n")
  print(suppressWarnings(slim_script(x)))
}

## Evaluate a non-code argument of slim_block(): callbacks such as early(),
## block ids and tick numbers. A tick argument that R can't reduce to one
## number (a SLiM constant like END, `20 * N`, `seq(10, 5000, by = 10)`) is
## kept as SLiM code, which SLiM evaluates after initialize().
## A tick as SLiM text: numbers without scientific notation (100000, not
## 1e+05), expressions as written
tick_text <- function(x) {
  if(is.numeric(x) && length(x) == 1L && is.finite(x) && x == round(x)) {
    return(format(x, scientific = FALSE, trim = TRUE))
  }
  as.character(x)
}

eval_block_arg <- function(arg) {
  val <- tryCatch(eval(arg, envir = callbacks), error = function(e) {
    ## an unknown function is most likely a misspelt callback
    if(grepl("could not find function", conditionMessage(e), fixed = TRUE)) {
      rlang::abort(conditionMessage(e))
    }
    NULL
  })
  if(is.character(val) || inherits(val, "callback") ||
     (is.numeric(val) && length(val) == 1L)) {
    return(val)
  }
  structure(rlang::expr_text(arg), class = "slimr_ticks")
}

## The environment each block's r_inline() calls are evaluated in: the one
## slim_block() was called from, unless that was a slimr helper (such as
## slim_block_init_minimal()), in which case the caller of slim_script().
block_envs <- function(script_list, default_env) {
  purrr::map(script_list, function(block) {
    env <- attr(block, "env")
    if(!is.environment(env) ||
       identical(topenv(env), topenv(environment(block_envs)))) {
      default_env
    } else {
      env
    }
  })
}
