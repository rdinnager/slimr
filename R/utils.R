# modified from drake::assert_pkg
assert_package <- function (pkg, version = NULL, install = "install.packages") {

  if (!requireNamespace(pkg, quietly = TRUE)) {
    rlang::abort(paste0("This function requires the ", pkg, " package, which is not installed. Install with ",
         install, "(\"", pkg, "\")."))
  }
  if (!is.null(version)) {

    installed_version <- as.character(utils::packageVersion(pkg))
    is_too_old <- utils::compareVersion(installed_version, version) < 0
    if (is_too_old) {
      rlang::abort(paste0("This function package requires the ", pkg, " package to be version ",
           version, " or higher. ", "Found version ",
           version, " installed.", "Update it with ",
           install, "(\"", pkg, "\")."))
    }
  }

  invisible()

}

#' Function to return the OS
#'
#' This function shamelessly stolen from: https://www.r-bloggers.com/identifying-the-os-from-r/
#'
#' @return Lowercase character stating the OS: linux, windows, or osx
#' @noRd
get_os <- function(){
  sysinf <- Sys.info()
  if (!is.null(sysinf)){
    os <- sysinf['sysname']
    if (os == 'Darwin')
      os <- "osx"
  } else { ## mystery machine
    os <- .Platform$OS.type
    if (grepl("^darwin", R.version$os))
      os <- "osx"
    if (grepl("linux-gnu", R.version$os))
      os <- "linux"
  }
  os <- tolower(os)

  if(!os %in% c("windows", "linux", "osx")) {
    rlang::abort("Couldn't detect OS.")
  }

  os
}

#' Get the proper path for the SLiM executable. Returns "" if it cannot be found
#'
#' @param slim_path Path to SLiM executable
#' @param os What operating system are we working in? Must be "windows", "osx", or "linux#', if left blank slimr will try and detrmine it automatically
#' @return The full path to the executable as a character, or "" if not found.
#' @noRd
slimr_which <- function(slim_path) {
  here_it_is <- Sys.which(path.expand(slim_path))
  here_it_is
}

#' Compares two sets and returns TRUE if they are the same.
#'
#' This code modified from code (by fangly) found here: https://github.com/r-lib/testthat/issues/473. Should be equivalent to the test performed in testthat::expect_setequal
#'
#' @param actual The actual set.
#' @param expected The expected set.
#'
#' @return A logical scalar, TRUE if the sets are equal, FALSE if they are not equal
#' @noRd
sets_equal <- function(actual, expected) {
  differences <- setdiff(actual, expected)
  sets_equal  <- length(differences) == 0
  sets_equal
}


#' Convert a path into a path that works inside Windows Subsystem for Linux
#'
#' WSL can access windows files through a directory mounted in the /mnt directory. This function converts a windows path from outside WSL to point to the correct directory inside WSL
#'
#' @param windows_path The windows path to convert.
#'
#' @return The modified path.
#' @noRd
convert_to_wsl_path <- function(windows_path) {
  windows_path <- suppressWarnings(normalizePath(windows_path, winslash = "/"))
  drive_letter <- stringr::str_match(windows_path, "^([A-Za-z]):")
  stringr::str_replace(windows_path, drive_letter[ , 1], paste0("/mnt/", tolower(drive_letter[ , 2])))
}

#' Make sure a file name is compatible with using in a SLiM script.
#'
#' This generally only need to be used if you are using Windows, where
#' this function will convert the file name into a path that can be accessed
#' inside Windows Subsystem for Linux (WSL).
#'
#' @param file_name The name of the file to convert
#'
#' @return The converted filename that will ensure SLiM can access the file.
slim_file <- function(file_name) {
  os <- get_os()
  if(os == "windows") {
    #return(convert_to_wsl_path(file_name))
    return(file_name)
  } else {
    return(file_name)
  }
}


#' Glue two strings together.
#'
#' @param a First string
#' @param b Second sring
#'
#' @return New string with a and b pasted together with a space in between.
#' @noRd
`%+%` <- function(a, b) {
  stringr::str_c(a, b, sep = " ")
}

#' Glue two string together with a newline separator
#'
#' @param a First string
#' @param b Second sring
#'
#' @return New string with a and b pasted together with a newline in between.
#' @noRd
`%+n%` <- function(a, b) {
  stringr::str_c(a, b, sep = "\n")
}

fix_integers <- function(code) {

  purrr::map(code,
             ~stringr::str_replace_all(.x,
             "([:digit:]+)L([^\\.[:alnum:]])",
             "\\1\\2") %>%
               ## asFloat() of a plain whole number (put there by the converter,
               ## or written by hand) is a float literal: write it as one
               purrr::map_chr(~replace_outside_strings(.x,
                                                       "(?<![[:alnum:]_.])asFloat\\(([[:digit:]]+)\\)",
                                                       "\\1.0")))

}

## R deparses whole numbers such as 100000 as 1e+05; write them out in full
## (outside strings), as they would appear in SLiM code
unscientific_wholes <- function(text) {
  purrr::map_chr(text, function(line) {
    replace_outside_strings(line,
                            "(?<![[:alnum:]_.])[[:digit:]]+(\\.[[:digit:]]+)?e\\+[[:digit:]]+(?![[:alnum:]_.])",
                            function(x) {
                              vapply(x, function(tok) {
                                value <- as.numeric(tok)
                                if (value == round(value) && value < 1e15) {
                                  format(value, scientific = FALSE, trim = TRUE)
                                } else {
                                  tok
                                }
                              }, "", USE.NAMES = FALSE)
                            })
  })
}

expr_deparse_fast <- function(expr) {
  ini <- rlang::expr_text(expr, width = 500L) %>%
    unscientific_wholes() %>%
    stringr::str_replace_all("[^[:alnum:]](if[:blank:]*\\((.*?)\\)[:blank:]*)\n[:blank:]*",
                             " \\1") %>%
    stringr::str_replace_all("\n[:blank:]*(else[:blank:]*(.*?)\n[:blank:]*)",
                             " \\1")
  lines <- stringr::str_split(ini, "\n")[[1]]
  ## a line starting with else can't stand alone (R reads each block's lines
  ## at top level), so join it to the line before; this covers else-if chains
  out <- character()
  for (ln in lines) {
    if (length(out) && grepl("^[[:blank:]]*else\\b", ln)) {
      out[length(out)] <- paste(out[length(out)], stringr::str_trim(ln))
    } else {
      out <- c(out, ln)
    }
  }
  out
}


