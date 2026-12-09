
SLiMify <- function(code, for_script = FALSE) {
  code <- slimr_code_add_semicolons(code, for_script = for_script) %>%
    slimr_code_replace_arrows() %>%
    slimr_code_remove_special_classes() %>%
    slimr_code_replace_dollars() %>%
    slimr_code_replace_dots(for_script = for_script)

  if(for_script) {
    code <- slimr_code_replace_ternary(code) %>%
      slimr_code_replace_multi_for() %>%
      slimr_code_replace_modulus() %>%
      slimr_code_replace_returns() %>%
      slimr_code_remove_slimr_special()
  }

  code
}


SLiMify_all <- function(code, for_script = FALSE) {

  code <- purrr::map(code,
                     ~SLiMify(.x, for_script = for_script))

  code
}

slimr_code_add_semicolons <- function(code_one, for_script = FALSE) {
  brace_lines <- stringr::str_detect(code_one,
                                     "(\\{|\\}|\\+|\\,|\\-|\\*|\\/)[:blank:]*$")
  do_lines <- stringr::str_detect(code_one,
                                  "do$")
  # if_lines <- stringr::str_detect(code_one,
  #                                 "if[:blank:]*\\((.*?)\\)[:blank:]*$")
  #
  # get_semi <- which(!brace_lines & !if_lines)
  get_semi <- which(!brace_lines & !do_lines)
  code_one[get_semi] <- paste0(code_one[get_semi], ";")
  if(for_script) {
    #code_one <- stringr::str_replace_all(code_one, "^(.*?[^\\}])[:space:]+\\Qelse\\E(.*?)", "\\1; else\\2")
    code_one <- purrr::map(code_one,
                           function(code1) {
                             else_split <- stringr::str_split_1(code1, "[:blank:]+else")
                             brace_lines <- stringr::str_detect(else_split,
                                                                "(\\{|\\}|\\+|\\,|\\-|\\*|\\/)[:blank:]*$")
                             do_lines <- stringr::str_detect(else_split,
                                                             "do$")
                             get_semi <- !brace_lines & !do_lines
                             get_semi[length(get_semi)] <- FALSE
                             if(any(get_semi)) {
                               else_split[get_semi] <- paste0(else_split[get_semi], "; ")
                               code1 <- paste(else_split, collapse = " else")
                             }
                             code1
                           })

  }
  code_one
}

slimr_code_replace_arrows <- function(code_one) {
  stringr::str_replace_all(code_one, stringr::fixed("<-"), stringr::fixed("="))
}

slimr_code_replace_dollars <- function(code_one) {
  stringr::str_replace_all(code_one, stringr::fixed("$"), stringr::fixed(" %.% "))
}


slimr_code_replace_dots <- function(code_one, for_script = FALSE) {

  if(for_script) {
    code <- stringr::str_replace_all(code_one,
                                     glue::glue(" \\%\\.\\% {.resources$classes_regex}\\$"),
                                     ".")
    code <- stringr::str_replace_all(code,
                             " \\%\\.\\% ",
                             ".")
  } else {
    code <- stringr::str_replace_all(code_one,
                                     glue::glue("([^\\]\\)]) \\%\\.\\% {.resources$classes_regex}\\$"),
                                     "\\1.")
    code <- stringr::str_replace_all(code,
                             "([^\\]\\)]) \\%\\.\\% ",
                             "\\1.")
  }

  code

}

slimr_code_remove_special_classes <- function(code_one) {
  code <- stringr::str_remove_all(code_one,
                           "(\\Init|Initialize|\\SB|SLiMBuiltin)\\$")
  code <- stringr::str_remove_all(code,
                                   glue::glue("{.resources$classes_regex}\\$"))
  code
}

slimr_code_remove_slimr_special <- function(code_one) {
  stringr::str_remove_all(code_one,
                          "slimr_special__")
}

slimr_code_replace_ternary <- function(code_one) {
  code_one <- stringr::str_replace_all(code_one,
                                   "\\%\\?\\%",
                                   "?")
  stringr::str_replace_all(code_one,
                           "\\%else\\%",
                           "else")
}

slimr_code_replace_modulus <- function(code_one) {
  ## turn R modulus %% back into SLiM modulus %
  stringr::str_replace_all(code_one,
                           "([^.])%%([^.])",
                           "\\1%\\2")
}

slimr_code_replace_returns <- function(code_one) {
  ## turn R's return(...) syntax back into SLiM's return ...; syntax.
  stringr::str_replace_all(code_one,
                           "return\\(([^;]+)\\)",
                           "return \\1")
}


slimr_code_remove_comments <- function(code_one) {
  #code <- stringr::str_replace_all(code_one, "//([^\"]+?)(\\n|$)", "\n")
  code <- stringr::str_replace_all(code_one, '(?<!")//(.*?)(\\n|$)', "\n")
  stringr::str_remove_all(code, stringr::regex("/\\*(.*?)\\*/", dotall = TRUE))

}

slimr_code_from_text_modulus <- function(code) {
  ## replace SLiM modulus % with R modulus %%
  stringr::str_replace_all(code,
                           "([^.])%([^.])",
                           "\\1%%\\2")
}

slimr_code_from_text_ternary <- function(code) {
  ## replace ? else with fake operators
  stringr::str_replace_all(code,
                           "(.*?)\\?(.*?)else(.*?)",
                           "\\1%?%\\2%else%\\3")
}

slimr_code_from_text_else_overhang <- function(code) {
  ## remove overhanging elses and ; elses
  code <- stringr::str_replace_all(code,
                                   "\n+[:blank:]*\\Qelse\\E",
                                   " else")

  stringr::str_replace_all(code,
                           ";[:blank:]*\\Qelse\\E",
                           " else")
}

slimr_code_from_text_dos <- function(code) {
  ## make sure do statements are on their own line (R treats it as a variable then)
  code <- stringr::str_replace_all(code,
                                   "do[:blank:]+(.*?);",
                                   "do\n{\\1;}")

  stringr::str_replace_all(code,
                           "do[:blank:]*\\{",
                           "do\n{")
}

slimr_code_from_text_returns <- function(code) {
  ## convert return x; to return(x);
  stringr::str_replace_all(code,
                           "return[:space:]+?(.*)(;| else)",
                           "return(\\1)\\2")
}

slimr_code_from_text_dots <- function(code) {
  ## replace . with %.% (shim operator)
  # stringr::str_replace_all(code,
  #                          "([^[:digit:]%])\\.([^[:digit:]%])",
  #                          "\\1%.%\\2")

  stringr::str_replace_all(code,
                           "([\\]\\)])\\.([:alnum:])",
                           "\\1%.%\\2")
}

slimr_code_from_text_whiles <- function(code) {
  ## add slimr_special__ keyword to while statements to make R parse it OK.
  stringr::str_replace_all(code,
                           "(while[:blank:]*\\((.*?)\\))[:blank:]*;",
                           "\n\\1slimr_special__")
}

slimr_code_from_text_primes <- function(code) {
  ## add slimr_special__ keyword to while statements to make R parse it OK.
  stringr::str_replace_all(code,
                           "\\u2032",
                           "_prime")
}

## Position of the parenthesis closing the one at `open` in string s
match_paren <- function(s, open) {
  chars <- strsplit(s, "")[[1]]
  depth <- 0L; quote <- ""
  for (i in open:length(chars)) {
    ch <- chars[i]
    if (nzchar(quote)) {
      if (ch == quote && chars[i - 1L] != "\\") quote <- ""
    } else if (ch %in% c("\"", "'")) {
      quote <- ch
    } else if (ch == "(") {
      depth <- depth + 1L
    } else if (ch == ")") {
      depth <- depth - 1L
      if (depth == 0L) return(i)
    }
  }
  NA_integer_
}

## Split s at its top-level commas
split_top_commas <- function(s) {
  chars <- strsplit(s, "")[[1]]
  if (!length(chars)) return(character())
  commas <- which(chars == "," & top_level(chars))
  stringr::str_trim(substring(s, c(1, commas + 1), c(commas - 1, nchar(s))))
}

## Rewrite every `for (` header in s with fn(var, iterators, header text)
rewrite_for_headers <- function(s, fn) {
  pos <- 1L
  repeat {
    m <- regexpr("\\bfor[[:blank:]]*\\(", substring(s, pos))
    if (m < 0) break
    start <- pos + m - 1L
    open <- start + attr(m, "match.length") - 1L
    close <- match_paren(s, open)
    if (is.na(close)) break
    inner <- substr(s, open + 1L, close - 1L)
    new_inner <- fn(inner)
    s <- paste0(substr(s, 1L, open), new_inner, substring(s, close))
    pos <- open + nchar(new_inner) + 1L
  }
  s
}

slimr_code_from_text_multi_for <- function(code) {
  ## SLiM's `for (a in A, b in B)` -> `for (a in slimr_zip(A, b = B))`
  purrr::map_chr(code, function(s) {
    rewrite_for_headers(s, function(inner) {
      parts <- split_top_commas(inner)
      if (length(parts) < 2) return(inner)
      vars <- stringr::str_trim(sub("^([^[:blank:]]+)[[:blank:]]+in[[:blank:]]+.*$", "\\1", parts))
      seqs <- stringr::str_trim(sub("^[^[:blank:]]+[[:blank:]]+in[[:blank:]]+", "", parts))
      paste0(vars[1], " in slimr_zip(", seqs[1], ", ",
             paste0(vars[-1], " = ", seqs[-1], collapse = ", "), ")")
    })
  })
}

slimr_code_replace_multi_for <- function(code_one) {
  ## `for (a in slimr_zip(A, b = B))` -> SLiM's `for (a in A, b in B)`
  purrr::map_chr(code_one, function(s) {
    if (!grepl("slimr_zip(", s, fixed = TRUE)) return(s)
    rewrite_for_headers(s, function(inner) {
      m <- regexpr("^[[:blank:]]*([^[:blank:]]+)[[:blank:]]+in[[:blank:]]+slimr_zip[[:blank:]]*\\(", inner)
      if (m < 0) return(inner)
      var <- sub("^[[:blank:]]*([^[:blank:]]+)[[:blank:]]+in.*$", "\\1", inner)
      open <- m + attr(m, "match.length") - 1L
      close <- match_paren(inner, open)
      parts <- split_top_commas(substr(inner, open + 1L, close - 1L))
      named <- grepl("^[A-Za-z_.][A-Za-z0-9_.]*[[:blank:]]*=[^=]", parts)
      its <- c(paste0(var, " in ", parts[!named][1]),
               sub("^([A-Za-z_.][A-Za-z0-9_.]*)[[:blank:]]*=[[:blank:]]*", "\\1 in ", parts[named]))
      paste(its, collapse = ", ")
    })
  })
}

slimr_code_from_text_style <- function(code) {
  rlang::parse_exprs(code) %>%
    purrr::map_chr(~expr_deparse_fast(.x) %>%
                     paste(collapse = "\n"))
}

slimr_code_from_text_style_all <- function(code) {
  purrr::map(code,
             ~slimr_code_from_text_style(.x))
}


#' Rify some SLiM code
#'
#' Utility code to convert SLiM code into a form that can be parsed by R
#' (e.g. in \code{styler} or \code{prettycode}). Don't forget to re-SLiMify
#' afterwards (via \code{\link{slim_code_SLiMify}})!
#'
#' @param code_snippet SLiM code to Rify as a character vector
#'
#' @noRd
#'
#' @return Rified code snippet
slimr_code_Rify <- function(code) {

  code <- code %>%
    slimr_code_from_text_modulus() %>%
    slimr_code_from_text_multi_for() %>%
    slimr_code_from_text_ternary() %>%
    slimr_code_from_text_else_overhang() %>%
    slimr_code_from_text_dos() %>%
    slimr_code_from_text_returns() %>%
    slimr_code_from_text_dots() %>%
    slimr_code_from_text_whiles() %>%
    slimr_code_from_text_primes()

  code

}

slimr_code_Rify_all <- function(code) {

  code %>%
    purrr::map(~slimr_code_Rify(.x))

}

assert_valid_code <- function(code_txt) {
  code <- try(parse(text = code_txt))
  if(inherits(code, "try-error")) {
    rlang::abort(paste("Not valid R code; something went wrong in translation.", "error:", code))
  }
  code_txt
}

slimr_code_detect_output <- function(code) {
  any(stringr::str_detect(code,
                          "(output|cat\\(|catn\\()"))
}

slimr_code_detect_nucleotides <- function(code) {
  any(stringr::str_detect(code,
                          "nucleotide"))
}


#' Convert SLiM code text into equivalent `slimr` code to produce the same model
#'
#' This function print the equivalent `slimr` code to the console where it can easily
#' be copied and pasted into an R script.
#'
#' @param code_txt SLiM code as a character vector.
#'
#' @return `slimr` code as a character vector, invisibly
#' @export
#'
#' @examples
#' as_slimr_code(slim_recipes$`5.3.4`)
as_slimr_code <- function(code_txt) {
  new_code <- reconstruct(as_slimr_script(code_txt))
  cat(new_code)
  invisible(new_code)
}
