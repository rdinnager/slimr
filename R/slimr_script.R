#' Internal vctrs methods
#'
#' @import vctrs
#' @keywords internal
#' @name slimrlang-vctrs
NULL

new_slimr_code <- function(x = list()) {
  assert_valid_code(x)
  new_list_of(x, ptype = character(), class = "slimr_code")
}

#' Create a \code{slimr_code} object
#'
#' @param ... A list of character vectors.
#'
#' @export
#' @examples
#' slimr_code('print("Hello")', 'print("World!")')
slimr_code <- function(...) {
  x <- list(...)
  x <- lapply(x, vec_cast, character())
  new_slimr_code(x)
}

#' @export
vec_ptype_full.slimr_code <- function(x, ...) "slimr_code"
#' @export
vec_ptype_abbr.slimr_code <- function(x, ...) "s-code"

#' @export
format.slimr_code <- function(x, ...) {
  format_one <- function(x) {
    if (length(x) == 0) {
      return(prettycode::highlight("{}"))
    } else {
      prettycode::highlight(paste0("{", paste(stringr::str_trim(x), collapse = "; "), "}"))
    }
  }
  purrr::map_chr(x,
                 ~format_one(.x))
}

#' @export
obj_print_data.slimr_code <- function(x, ...) {
  if (length(x) == 0)
    return()
  cat(format(x))
}

#' @export
vec_ptype2.slimr_code.slimr_code <- function(x, y, ...) x


#' @export
as.character.slimr_code <- function(x, as_list = FALSE, ...) {
  if(as_list) {
    unclass(x)
  } else {
    purrr::map_chr(x,
                   ~paste(.x, collapse = "\n"))
  }
}


new_slimr_script <- function(block_name = character(),
                             block_id = character(),
                             start_gen = character(),
                             end_gen = character(),
                             callback = character(),
                             code = new_slimr_code(),
                             species = NULL,
                             slimr_output = NULL,
                             slimr_inline = NULL,
                             slimr_template = NULL,
                             slimrlang_orig = NULL,
                             script_info = NULL) {

  vec_assert(block_name, ptype = character())
  vec_assert(block_id, ptype = character())
  vec_assert(start_gen, ptype = character())
  vec_assert(end_gen, ptype = character())
  vec_assert(callback, character())
  vec_assert(code, new_slimr_code())

  new_rcrd(list(block_name = block_name,
                block_id = block_id,
                start_gen = start_gen,
                end_gen = end_gen,
                callback = callback,
                code = code),
           species = species,
           slimr_output = slimr_output,
           slimr_inline = slimr_inline,
           slimr_template = slimr_template,
           slimrlang_orig = slimrlang_orig,
           script_info = script_info,
           class = "slimr_script")
}

#' @export
vec_ptype_full.slimr_script <- function(x, ...) "slimr_script"
#' @export
vec_ptype_abbr.slimr_script <- function(x, ...) "s-scrpt"
#' @export
vec_ptype2.slimr_script.slimr_script <- function(x, y, ...) {
  slimr_output <- dplyr::bind_rows(attr(x, "slimr_output"),
                                   attr(y, "slimr_output"))

  slimr_inline <- dplyr::bind_rows(attr(x, "slimr_inline"),
                                  attr(y, "slimr_inline"))

  slimr_template <- dplyr::bind_rows(attr(x, "slimr_template"),
                                     attr(y, "slimr_template"))

  species <- c(attr(x, "species"),
               attr(y, "species"))

  slimrlang_orig <- NULL

  script_info <- list()
  script_info$end_gen <- max(as.numeric(attr(x, "script_info")$end_gen),
                             as.numeric(attr(y, "script_info")$end_gen),
                             na.rm = TRUE)

  script_info$rendered <- all(attr(x, "script_info")$rendered,
                              attr(y, "script_info")$rendered)

  new_slimr_script(block_name = field(x, "block_name"),
                   block_id = field(x, "block_id"),
                   start_gen = field(x, "start_gen"),
                   end_gen = field(x, "end_gen"),
                   callback = field(x, "callback"),
                   code = field(x, "code"),
                   species = species,
                   slimr_output = slimr_output,
                   slimr_inline = slimr_inline,
                   slimr_template = slimr_template,
                   slimrlang_orig = slimrlang_orig,
                   script_info = script_info)
}

#' @export
vec_cast.slimr_script.slimr_script <- function(x, to, ...) {
  slimr_output <- dplyr::bind_rows(attr(x, "slimr_output"),
                                   attr(to, "slimr_output"))

  slimr_inline <- dplyr::bind_rows(attr(x, "slimr_inline"),
                                  attr(to, "slimr_inline"))

  slimr_template <- dplyr::bind_rows(attr(x, "slimr_template"),
                                  attr(to, "slimr_template"))

  slimrlang_orig <- NULL

  species <- c(attr(x, "species"),
               attr(to, "species"))

  script_info <- list()
  script_info$end_gen <- max(as.numeric(attr(x, "script_info")$end_gen),
                             as.numeric(attr(to, "script_info")$end_gen))

  new_slimr_script(block_name = field(x, "block_name"),
                   block_id = field(x, "block_id"),
                   start_gen = field(x, "start_gen"),
                   end_gen = field(x, "end_gen"),
                   callback = field(x, "callback"),
                   code = field(x, "code"),
                   species = species,
                   slimr_output = slimr_output,
                   slimr_inline = slimr_inline,
                   slimr_template = slimr_template,
                   slimrlang_orig = slimrlang_orig,
                   script_info = script_info)
}

#' @export
as.character.slimr_script <- function(x, for_script = FALSE, ...) {


  new_code <- as.character(code(x), as_list = TRUE) %>%
    purrr::map(~paste(.x, collapse = "\n"))

  block_names <- vctrs::field(x, "block_name")

  atts <- attributes(x)

  if(any(!is.na(atts$slimr_inline$code_for_slim))) {

    inline_df <- atts$slimr_inline %>%
      dplyr::group_by(.data$block_name)

    inline_list <- inline_df %>%
      dplyr::group_split()

    names(inline_list) <- dplyr::group_keys(inline_df) %>%
      dplyr::pull(.data$block_name)

    inline_list <- inline_list[block_names]


    if(!for_script) {
      replacements <- purrr::map(inline_list,
                                 ~stringr::fixed(.x$code_for_display) %>%
                                   stats::setNames(paste0(".__slmr_inline_object_", seq_along(.x$code_for_display),
                                                   "___")))
    } else {
      replacements <- purrr::map(inline_list,
                                 ~stringr::fixed(.x$code_for_slim) %>%
                                   stats::setNames(paste0(".__slmr_inline_object_", seq_along(.x$code_for_display),
                                                   "___")))
    }


    new_code <- purrr::map2(new_code, replacements,
                            ~ stringr::str_replace_all(.x, .y))

  }

  if(any(!is.na(atts$slimr_output$code_for_slim))) {

    output_df <- atts$slimr_output %>%
      dplyr::group_by(.data$block_name)

    output_list <- output_df %>%
      dplyr::group_split()

    names(output_list) <- dplyr::group_keys(output_df) %>%
      dplyr::pull(.data$block_name)

    output_list <- output_list[block_names]


    if(!for_script) {
      replacements <- purrr::map(output_list,
                                 ~stringr::fixed(.x$code_for_display) %>%
                                   stats::setNames(paste0(".__slmr_output_object_", seq_along(.x$code_for_display),
                                                   "___")))
    } else {
      replacements <- purrr::map(output_list,
                                 ~stringr::fixed(.x$code_for_slim) %>%
                                   stats::setNames(paste0(".__slmr_output_object_", seq_along(.x$code_for_display),
                                                   "___")))
    }


    new_code <- purrr::map2(new_code, replacements,
                            ~ stringr::str_replace_all(.x, .y))

  }

  new_code <- new_code %>%
    purrr::map(~stringr::str_split(.x, "\n")[[1]])

  code <- SLiMify_all(new_code, for_script = for_script)

  code <- fix_integers(code)

  if(is.null(atts$species)) {

    string <- paste0(ifelse(is.na(field(x, "block_id")), "", paste0(field(x, "block_id"), " ")),
                     ifelse(is.na(field(x, "start_gen")), "", field(x, "start_gen")),
                     ifelse(is.na(field(x, "end_gen")), "", paste0(":", field(x, "end_gen"))),
                     " ",
                     field(x, "callback"),
                     " {\n    ",
                     purrr::map_chr(code, ~paste(.x, collapse = "\n    ")),
                     "\n}\n") %>%
      squish_block_header()

  } else {
    token <- ifelse(field(x, "callback") %in% c("first()", "early()", "late()"),
                    "ticks",
                    "species")
    string <- paste0(ifelse(is.na(field(x, "block_id")), "", paste0(field(x, "block_id"), " ")),
                     ifelse(is.na(atts$species), "", paste0(token, " ")),
                     ifelse(is.na(atts$species), "", paste0(atts$species, " ")),
                     ifelse(is.na(field(x, "start_gen")), "", field(x, "start_gen")),
                     ifelse(is.na(field(x, "end_gen")), "", paste0(":", field(x, "end_gen"))),
                     " ",
                     field(x, "callback"),
                     " {\n    ",
                     purrr::map_chr(code, ~paste(.x, collapse = "\n    ")),
                     "\n}\n") %>%
      squish_block_header()

  }

  string
}

#' @export
format.slimr_script <- function(x, add_block_names = TRUE, ...) {

  if(length(x) == 0) {
    return("{}")
  } else {

    string <- as.character(x)

    if(add_block_names) {
      string <- paste0(field(x, "block_name"), ":\n", string)
    }

  }

  string
}

#' @export
obj_print_data.slimr_script <- function(x, add_block_names = TRUE, suppress_cat = FALSE, ...) {
  if (length(x) == 0) {
    return()
  } else {

    string <- format(x, add_block_names)
    if(add_block_names) {
      if (requireNamespace("crayon", quietly = TRUE)) {
        string <- stringr::str_replace_all(string,
                                           "(block_(.*?)\\:)\n",
                                           glue::glue("<<crayon::bold$bgCyan('\\\\1')>>\n",
                                                      .open = "<<",
                                                      .close = ">>"))
      }

    }

    code <- stringr::str_match_all(string,
                                   stringr::regex("\\{\n(.*)\n\\}$", dotall = TRUE))

    prettify_code <- function(code) {
      # Vectorized version: handle each code block independently
      purrr::map_chr(code, function(x) {
        stringr::str_split(x, "\n")[[1]] %>%
          prettycode::highlight() %>%
          paste(collapse = "\n")
      })
    }

    string <- stringr::str_replace_all(string,
                                       stringr::regex("\\{\n((.*))\n\\}$", dotall = TRUE),
                                       prettify_code)

    if (requireNamespace("crayon", quietly = TRUE)) {
      string <- stringr::str_replace_all(string,
                                         "(\\.\\.[:word:]+\\.\\.)",
                                         crayon::green)
    }

    string <- paste(string, collapse = "\n")

  }
  if(!suppress_cat) {
    cat(string)
  }
  return(invisible(string))

}

#' @export
obj_print_footer.slimr_script <- function(x, ...) {
  slimr_template_attr <- attr(x, "slimr_template")
  if(any(!is.na(slimr_template_attr$var_names))) {
    blocks_w_template <- !is.na(slimr_template_attr$var_names)

    if (requireNamespace("crayon", quietly = TRUE)) {
      template_text <- glue::glue("This slimr_script has templating in block(s)
      {paste(crayon::bold$bgCyan(unique(slimr_template_attr$block_name[blocks_w_template])),
      collapse = ' and ')} for variables
      {paste(crayon::green(slimr_template_attr$var_names[blocks_w_template]),
                                  collapse = ' and ')}.\n") %>%
      stringr::str_wrap()
    } else {
      template_text <- glue::glue("This slimr_script has templating in block(s)
      {paste(unique(slimr_template_attr$block_name[blocks_w_template]),
      collapse = ' and ')} for variables
      {paste(slimr_template_attr$var_names[blocks_w_template],
                                  collapse = ' and ')}.\n") %>%
        stringr::str_wrap()
    }
  } else {
    template_text <- ""
  }

  # inlines <- slim_detect_inline(x)
  # if(any(inlines)) {
  #   inline_blocks <- vctrs::field(x, "block_name")[inlines]
  # }

  cat(template_text)
  invisible(template_text)
}

## Collapse the runs of spaces left in a rendered block header by its empty
## parts (no block id, no ticks)
squish_block_header <- function(string) {
  header <- sub(" \\{\n.*$", "", string)
  paste0(stringr::str_squish(header), substring(string, nchar(header) + 1L))
}

## Positions of the characters of x that are outside quotes and parentheses
top_level <- function(chars) {
  depth <- 0L; quote <- ""
  out <- logical(length(chars))
  for (i in seq_along(chars)) {
    ch <- chars[i]
    if (nzchar(quote)) {
      if (ch == quote && (i == 1L || chars[i - 1L] != "\\")) quote <- ""
    } else if (ch %in% c("\"", "'")) {
      quote <- ch
    } else if (ch %in% c("(", "[")) {
      depth <- depth + 1L
    } else if (ch %in% c(")", "]")) {
      depth <- depth - 1L
    } else if (depth == 0L) {
      out[i] <- TRUE
    }
  }
  out
}

## Split a SLiM script block header,
## `[s<id>] [species|ticks <name>] [<ticks>[:[<ticks>]]] <callback>(...)`,
## or `function (<type>)<name>(<params>)`, into its parts. Tick
## specifications are kept as text: since SLiM 4 they can be expressions
## (`END`, `20*N`, `seq(10, 5000, by = 10)`) evaluated after initialize().
parse_block_head <- function(head) {
  out <- list(block_id = NA_character_, species = NA_character_,
              start = NA_character_, end = NA_character_, callback = NA_character_)
  head <- stringr::str_squish(head)
  if (is.na(head)) {
    head <- ""
  }
  if (grepl("^function\\b", head)) {
    out$block_id <- "function"
    out$callback <- sub("^function\\s*", "", head)
    return(out)
  }
  if (grepl("^s[0-9]+\\s", head)) {
    out$block_id <- sub("^(s[0-9]+)\\s.*$", "\\1", head)
    head <- sub("^s[0-9]+\\s+", "", head)
  }
  if (grepl("^(species|ticks)\\s+\\w+\\s", head)) {
    out$species <- sub("^(species|ticks)\\s+(\\w+)\\s.*$", "\\2", head)
    head <- sub("^(species|ticks)\\s+\\w+\\s+", "", head)
  }
  ## the callback is the final identifier(...) group
  chars <- strsplit(head, "")[[1]]
  n <- length(chars)
  if (n > 0 && chars[n] == ")") {
    depth <- 0L
    for (i in n:1) {
      if (chars[i] == ")") depth <- depth + 1L
      if (chars[i] == "(") depth <- depth - 1L
      if (depth == 0L) break
    }
    id_start <- i
    while (id_start > 1 && grepl("[A-Za-z0-9_]", chars[id_start - 1L])) id_start <- id_start - 1L
    out$callback <- paste(chars[id_start:n], collapse = "")
    ticks <- stringr::str_trim(paste(chars[seq_len(id_start - 1L)], collapse = ""))
  } else {
    out$callback <- "early()"
    ticks <- head
  }
  if (nzchar(ticks)) {
    tchars <- strsplit(ticks, "")[[1]]
    colon <- which(tchars == ":" & top_level(tchars))
    if (length(colon)) {
      colon <- colon[1]
      out$start <- normalise_tick(paste(tchars[seq_len(colon - 1L)], collapse = ""))
      out$end <- normalise_tick(paste(tchars[-seq_len(colon)], collapse = ""))
    } else {
      out$start <- normalise_tick(ticks)
    }
  }
  out
}

## A tick expression written the way slim_block() writes it, so that converting
## SLiM code and rebuilding it from R code give the same text (20*N becomes
## 20 * N, 1e6 becomes 1000000)
normalise_tick <- function(tick) {
  tick <- stringr::str_trim(tick)
  if (!nzchar(tick)) {
    return(tick)
  }
  expr <- tryCatch(parse(text = tick), error = function(e) NULL)
  if (length(expr) != 1L) {
    return(tick)
  }
  expr <- expr[[1]]
  if (is.numeric(expr)) {
    return(tick_text(expr))
  }
  unscientific_wholes(rlang::expr_text(expr))
}

process_code_blocks <- function(slim_script_text) {

  if(length(slim_script_text) > 1) {
    slim_script_text <- paste(slim_script_text,
                              collapse = "\n")
  }

  suppressWarnings(
    block_regx <- gregexpr("\\{(?:[^{}]*|(?R))*\\}",
                           slim_script_text,
                           perl = TRUE)
  )

  starts <- block_regx[[1]]
  match_len <- attr(block_regx[[1]], "match.length")
  ends <- starts + match_len
  starts <- c(0, ends[-length(ends)])

  blocks <- purrr::map2_chr(starts, ends, ~substr(slim_script_text, .x, .y))

  n_blocks <- length(blocks)

  ## remove comments
  blocks <- slimr_code_remove_comments(blocks)

  heads <- stringr::str_match(blocks, "([\\S\\s]*?)\\{")[ , 2]
  heads <- stringr::str_squish(heads)

  blocks <- stringr::str_trim(blocks)
  blocks <- stringr::str_remove_all(blocks, "^([\\S\\s]*?)\\{")
  blocks <- stringr::str_remove_all(blocks, "\\}$")

  parsed <- lapply(heads, parse_block_head)
  block_ids <- vapply(parsed, `[[`, "", "block_id")
  nams <- vapply(parsed, `[[`, "", "species")
  start_nums <- vapply(parsed, `[[`, "", "start")
  end_nums <- vapply(parsed, `[[`, "", "end")
  callbacks <- vapply(parsed, `[[`, "", "callback")

  max_num <- suppressWarnings(max(c(as.numeric(start_nums), as.numeric(end_nums)), na.rm = TRUE))
  if(is.infinite(max_num)) {
    max_num <- ""
  }

  block_names <- paste0("block_", stringr::str_pad(seq_along(blocks),
                                                   nchar(trunc(n_blocks)),
                                                   pad = "0"))

  block_names[callbacks == "initialize()"] <- paste0("block_init_", stringr::str_pad(seq_along(block_names[callbacks == "initialize()"]),
                                                   nchar(trunc(n_blocks)),
                                                   pad = "0"))

  blocks <- stringr::str_trim(blocks)

  list(block_names = block_names,
       block_ids = block_ids,
       start_nums = start_nums,
       end_nums = end_nums,
       callbacks = callbacks,
       blocks = blocks,
       max_num = max_num,
       species = nams)
}

#' Convert a character vector into a slim_script object
#'
#' @param slim_script_text A character vector giving the full SLiM script to
#' convert to a \code{slimr_script} object. Character vectors with length greater than
#' 1 will be concatenated with newline separators
#'
#' @return A \code{slimr_script} object
#' @export
#'
#' @examples
#' cat(slim_recipes[[1]])
#' as_slimr_script(slim_recipes[[1]])
as_slimr_script <- function(slim_script_text) {

  block_names <- block_ids <- start_nums <- end_nums <- callbacks <- blocks <- max_num <- NULL

  if(!inherits(slim_script_text, "character")) {
    rlang::abort("as_slimr_script only accepts character arguments")
  }

  c(block_names, block_ids, start_nums, end_nums, callbacks, blocks, max_num, species) %<-%
    process_code_blocks(slim_script_text)

  ## resolve fundamental type default incompatability between R and SLiM
  blocks <- slim_resolve_floats(blocks)

  ## make code parseable

  code <- slimr_code_Rify_all(blocks)
  code <- slimr_code_from_text_style_all(code)


  code <- purrr::map(code,
                     ~paste(.x, collapse = "\n"))

  code <- purrr::map(code,
                     ~slimr_code_from_text_else_overhang(.x)) %>%
    stringr::str_split(stringr::fixed("\n"))

  code <- new_slimr_code(code)

  if(all(is.na(species))) {
    species <- NULL
  }

  script <- new_slimr_script(block_name = block_names,
                             block_id = block_ids,
                             start_gen = start_nums,
                             end_gen = end_nums,
                             callback = callbacks,
                             code = code,
                             species = species,
                             script_info = list(end_gen = max_num,
                                                rendered = TRUE))

  script

}


#' Extract a single code block from a \code{slimr_script}
#'
#' @param x \code{slimr_script} object to extract block from
#'
#' @param i The block to extract. Can be either an integer specifying what block(s)
#' index to extract, or a character, in which case it pulls the block(s) with
#' the corresponding name.
#'
#' @export
#' @examples
#' script <- slim_script(
#'   slim_block_init_minimal(),
#'   slim_block_finish(100)
#' )
#' get_block(script, "block_1")
#' get_block(script, 2)
get_block <- function(x, i) {
  #vec_assert(x, new_slimr_script())
  vec_slice(x, vec_as_location(i, vec_size(x), names = field(x, "block_name")))
}

#' Extract or set code from a \code{slimr_script} object
#'
#' @param x A \code{slimr_script} object
#' @rdname code
#'
#' @export
#' @examples
#' script <- slim_script(
#'   slim_block_init_minimal(),
#'   slim_block_finish(100)
#' )
#' code(script)
code <- function(x) {
  field(x, "code")
}

#' @param x A \code{slimr_script} object
#'
#' @param value Code to replace with.
#' @rdname code
#'
#' @export
#' @examples
#' code(minimal_slimr_script())
`code<-` <- function(x, value) {
  field(x, "code") <- value
  x
}

#' Extract or set end generation
#'
#' @param x A \code{slimr_script} object
#' @rdname end_gen
#'
#' @export
#' @examples
#' script <- slim_script(
#'   slim_block_init_minimal(),
#'   slim_block(1, 100, {
#'     sim.outputFull()
#'   })
#' )
#' script
#' end_gen(script)
#' end_gen(script)[2] <- 1000
#' script
end_gen <- function(x) {
  field(x, "end_gen")
}

#' @param x A \code{slimr_script} object
#' @param value A end generation value to replace with.
#' @rdname end_gen
#'
#' @export
`end_gen<-` <- function(x, value) {
  field(x, "end_gen") <- as.character(value)
  x
}

#' @keywords internal
`modify<-` <- function(x, field, position, value) {
  UseMethod("modify<-", x)
}

#' @keywords internal
`modify<-.slimr_script` <- function(x, field, position, value) {
  if(field == "end_gen") {
    old_end_gen <- attr(x, "script_info")$end_gen
  }
  field(x, field)[position] <- value
  if(field %in% c("start_gen", "end_gen")) {
    end_gen <- max(as.numeric(c(field(x, "end_gen"), field(x, "start_gen"))), na.rm = TRUE)
    attr(x, "script_info")$end_gen <- end_gen
  }
  if(field == "end_gen") {
    field(x, "start_gen")[field(x, "start_gen") == old_end_gen] <- end_gen
    field(x, "end_gen")[field(x, "end_gen") == old_end_gen] <- end_gen
  }
  x
}

#' Set the duration of a slimr_script
#'
#' @param x slimr_script object to set the duration of
#' @param duration Final generation number to run for this simulation
#'
#' @return A \code{slimr_script} object with new duration
#' @export
#'
#' @examples
#' test_sim <- slim_script(
#'   slim_block_init_minimal(mutation_rate = 1e-6),
#'   slim_block_add_subpops(1, 100),
#'   slim_block(1, 20, late(), {
#'     slimr_output(sim.outputFull(), "out", do_every = 10)
#'   })
#' )
#'
#' slim_script_duration(test_sim, 100)
slim_script_duration <- function(x, duration) {

  start_gens <- as.numeric(vctrs::field(x, "start_gen"))
  end_gens <- as.numeric(end_gen(x))
  start_gens[start_gens > duration] <- duration
  end_gens[end_gens < duration] <- duration
  vctrs::field(x, "start_gen") <- as.character(start_gens)
  vctrs::field(x, "end_gen") <- as.character(end_gens)
  x

}

#' Convert a slimr_script to a length 1 character vector
#'
#' @param x \code{slimr_script} object to convert
#' @param ... Further arguments, passed to or from other methods.
#'
#' @return A length 1 character vector
#' @export
#'
#' @examples
#' slim_script(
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
#') -> script
#'as_slim_text(script)
as_slim_text <- function(x, ...) {
  UseMethod("as_slim_text", x)
}


#' Convert a slimr_script to a length 1 character vector
#'
#' @param x \code{slimr_script} object to convert
#' @param ... Further arguments, passed to or from other methods.
#'
#' @return A length 1 character vector
#' @export
#'
#' @examples
#' slim_script(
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
#') -> script
#'as_slim_text(script)
as_slim_text.slimr_script <- function(x, ...) {
  paste(as.character(x, for_script = TRUE, ...), collapse = "\n")
}

#' Write a slimr_script object to a text file
#'
#' Write a slimr_script object to a text file, which can be run in
#' SLiM as a SLiM script
#'
#' @param x \code{slimr_script} object to write to file
#' @param file File path to write to
#' @param ... Further arguments to be passed to or from other objects
#'
#' @return Returns \code{x}, invisibly
#' @export
#'
#' @examples
#' slim_script(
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
#') -> script
#'temp_file <- tempfile(fileext = ".txt")
#'slimr_write(script, temp_file)
#'readLines(temp_file)
slimr_write <- function(x, file, ...) {
  UseMethod("slimr_write", x)
}

#' @export
slimr_write.slimr_script <- function(x, file, ...) {

  script <- as.character(x)

  writeLines(script, file)

}

#' @export
slimr_write.character <- function(x, file, ...) {

  readr::write_lines(x, file)

}

#' Reconstruct slimrlang code to make this slimr_script
#'
#' This reconstructs a \code{slimrlang} input sequence to regenerate the given \code{slimr_script}
#' object. This is useful if you want to edit the SLiM script to add additional functionality,
#' for example, where you want to incorporate the results of \code{slimrlang}'s internal edits, e.g.
#' such as removing \code{\link{\%.\%}} special operators, etc. It is also useful when the
#' \code{slimr_script} object has been created from converting a text-based SLiM script, such as when
#' using \code{\link[slimr]{as_slimr_script}} from the \code{slimr} package on a character variable.
#'
#' @param x slimr_script object to reconstruct
#' @param ... Further arguments, passed to or from other methods.
#'
#' @return A character vector of length one containing the reconstructed code.
#' @export
#'
#' @examples
#'slim_script(
#'     slim_block(initialize(),
#'          {
#'               .Init$initializeMutationRate(1e-7);
#'               .Init$initializeMutationType("m1", 0.5, "f", 0.0);
#'               .Init$initializeGenomicElementType("g1", m1, 1.0);
#'               .Init$initializeGenomicElement(g1, 0, 99999);
#'               .Init$initializeRecombinationRate(1e-8);
#'          }),
#'            slim_block(1,
#'            {
#'               sim%.%.SS$addSubpop("p1", 500);
#'            }),
#'    slim_block(10000,
#'          {
#'               sim%.%.SS$simulationFinished();
#'          })
#') -> script
#'reconstruct(script)
reconstruct <- function(x, ...) {
  UseMethod("reconstruct", x)
}

#' Reconstruct slimrlang code to make this slimr_script
#'
#' This reconstructs a \code{slimrlang} input sequence to regenerate the given \code{slimr_script}
#' object. This is useful if you want to edit the SLiM script to add additional functionality,
#' for example, where you want to incorporate the results of \code{slimrlang}'s internal edits, e.g.
#' such as removing \code{\link{\%.\%}} special operators, etc. It is also useful when the
#' \code{slimr_script} object has been created from converting a text-based SLiM script, such as when
#' using \code{\link[slimr]{as_slimr_script}} from the \code{slimr} package on a character variable.
#'
#' @param x slimr_script object to reconstruct
#' @param ... Further arguments, passed to or from other methods.
#'
#' @return A character vector of length one containing the reconstructed code.
#' @export
#'
#' @examples
#'slim_script(
#'     slim_block(initialize(),
#'          {
#'               .Init$initializeMutationRate(1e-7);
#'               .Init$initializeMutationType("m1", 0.5, "f", 0.0);
#'               .Init$initializeGenomicElementType("g1", m1, 1.0);
#'               .Init$initializeGenomicElement(g1, 0, 99999);
#'               .Init$initializeRecombinationRate(1e-8);
#'          }),
#'            slim_block(1,
#'            {
#'               sim%.%.SS$addSubpop("p1", 500);
#'            }),
#'    slim_block(10000,
#'          {
#'               sim%.%.SS$simulationFinished();
#'          })
#') -> script
#'reconstruct(script)
reconstruct.slimr_script <- function(x, ...) {

  species <- attr(x, "species")
  if(is.null(species)) {
    species <- rep(NA_character_, length(x))
  }
  species <- unlist(species)

  block_id <- field(x, "block_id")
  start_gen <- field(x, "start_gen")
  end_gen <- field(x, "end_gen")
  callback <- field(x, "callback")
  code <- purrr::map_chr(field(x, "code"), ~paste(paste0("    ", .x),
                                                 collapse = "\n    "))

  blocks <- purrr::map_chr(seq_along(callback), function(i) {
    if(isTRUE(block_id[i] == "function")) {
      return(reconstruct_function(callback[i], code[i]))
    }
    args <- c(
      if(!is.na(block_id[i])) paste0("\"", block_id[i], "\""),
      if(!is.na(start_gen[i])) start_gen[i],
      if(!is.na(end_gen[i])) {
        ## an open range (`1000: late()`) is end tick Inf
        if(end_gen[i] == "") "Inf" else end_gen[i]
      },
      callback[i]
    )
    if(!is.na(species[i])) {
      args[1] <- paste0(species[i], " = ", args[1])
    }
    paste0("    slim_block(", paste(args, collapse = ", "), ", {\n    ",
           code[i], "\n    })")
  })

  paste0("slim_script(\n\n",
         paste(blocks, collapse = ",\n\n"),
         "\n)")
}

## slim_function() call for a SLiM function block whose header was
## `function (<return type>)<name>(<params>)`
reconstruct_function <- function(signature, code) {
  return_type <- sub("^\\(([^)]*)\\).*$", "\\1", signature)
  rest <- sub("^\\([^)]*\\)\\s*", "", signature)
  name <- sub("^([A-Za-z0-9_]+)\\(.*$", "\\1", rest)
  params <- sub("^[A-Za-z0-9_]+\\((.*)\\)$", "\\1", rest)
  chars <- strsplit(params, "")[[1]]
  commas <- which(chars == "," & top_level(chars))
  params <- if(length(commas)) {
    stringr::str_trim(substring(params, c(1, commas + 1), c(commas - 1, nchar(params))))
  } else {
    stringr::str_trim(params)
  }
  params <- params[nzchar(params)]
  args <- c(if(length(params)) paste0("\"", gsub("\"", "\\\\\"", params), "\""),
            paste0("name = \"", name, "\""),
            paste0("return_type = \"", return_type, "\""))
  paste0("    slim_function(", paste(args, collapse = ", "), ", body = {\n    ",
         code, "\n    })")
}


#' Make a new \code{slimr_script_coll} object
#'
#' @param x A list of \code{slir_script} objects
#' @return A \code{slimr_script_coll} object
new_slimr_script_coll <- function(x = list()) {
  new_list_of(x, ptype = new_slimr_script(), class = "slimr_script_coll")
}

#' Make a new \code{slimr_script_coll} object
#'
#' @param ... A list of \code{slir_script} objects
#' @return A \code{slimr_script_coll} object
slimr_script_coll <- function(...) {
  x <- list(...)
  x <- lapply(x, vec_cast, new_slimr_script())
  new_slimr_script_coll(x)
}

#' @export
format.slimr_script_coll <- function(x, add_block_names = TRUE, ...) {

  if(length(x) == 0) {
    return("{}")
  } else {

    string <- vapply(x, format, character(), add_block_names = add_block_names)

  }

  paste(string, collapse = "\n\n")
}

#' @export
obj_print_data.slimr_script_coll <- function(x, add_block_names = TRUE, max_show = 3, ...) {

  max_exceeded <- FALSE

  if(length(x) == 0) {
    return("{}")
  } else {

    if(length(x) > max_show) {
      max_exceeded <- TRUE
      how_many_more <- length(x) - max_show
      x <- x[1:max_show]
    }

    string <- vapply(x, obj_print_data, character(1),
                     add_block_names = add_block_names,
                     suppress_cat = TRUE)

  }

  if (!requireNamespace("crayon", quietly = TRUE)) {
    string <- paste0(crayon::red(paste0("<", 1:length(x), ">")),
                     "\n\n",
                     string)
  } else {
    string <- paste0(paste0("<", 1:length(x), ">"),
                     "\n\n",
                     string)
  }
  string <- paste(string, collapse = "\n")
  if(max_exceeded) {
    if (!requireNamespace("crayon", quietly = TRUE)) {
      string <- paste0(string,
                       "\n\n",
                       crayon::red("<...>"),
                       "\n\n",
                       glue::glue("and {crayon::cyan(how_many_more)} more."),
                       "\n")
    } else {
      string <- paste0(string,
                       "\n\n",
                       "<...>",
                       "\n\n",
                       glue::glue("and {how_many_more} more."),
                       "\n")
    }
  }
  cat(string)
}

#' @export
vec_ptype_full.slimr_script_coll <- function(x, ...) "slimr_script_coll"
#' @export
vec_ptype_abbr.slimr_script_coll <- function(x, ...) "s-s-col"

slimr_script_find_setup_block <- function(slimr_script) {

  callback <- vctrs::field(slimr_script, "callback")
  start_gen <- vctrs::field(slimr_script, "start_gen")
  end_gen <- vctrs::field(slimr_script, "end_gen")
  spec <- attr(slimr_script, "species")

  if(is.null(spec)) {
    setup_block <- callback == "early()" & start_gen == 1 & is.na(end_gen)
  } else {
    setup_block <- callback == "early()" & start_gen == 1 & is.na(end_gen) & unlist(spec) == "all"
  }


  if(any(setup_block)) {
    return(which(setup_block))
  } else {
    return(NULL)
  }

}

slim_detect_inline <- function(code) {

}
