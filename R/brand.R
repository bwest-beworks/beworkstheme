# Brand colors: read from inst/brand/_brand.yml so hex values live in one place.

#' Folder holding the brand files
#'
#' Returns the folder that holds `_brand.yml` and `plot-palette.yml`. By
#' default this is the `brand` folder installed with the package. Set
#' `options(beworks.brand_dir = "<path>")` to use a different copy, for
#' example while testing a palette change.
#'
#' @return Path to the brand folder.
#' @export
#' @examples
#' beworks_brand_dir()
beworks_brand_dir <- function() {
  dir <- getOption("beworks.brand_dir")
  if (!is.null(dir)) return(dir)
  system.file("brand", package = "beworkstheme", mustWork = TRUE)
}

#' Brand colors
#'
#' Hex values from `_brand.yml`, named by brand color.
#'
#' @param ... Color names, such as `"blue"` or `"orange"`. Leave empty for
#'   all colors.
#' @return A named character vector of hex values.
#' @export
#' @examples
#' beworks_colors()
#' beworks_colors("blue", "orange")
beworks_colors <- function(...) {
  brand <- yaml::read_yaml(file.path(beworks_brand_dir(), "_brand.yml"))
  pal <- unlist(brand$color$palette)
  nm <- c(...)
  if (is.null(nm)) return(pal)
  missing <- setdiff(nm, names(pal))
  if (length(missing)) stop("Unknown brand color(s): ", paste(missing, collapse = ", "))
  pal[nm]
}

.beworks_plot_spec <- function() {
  yaml::read_yaml(file.path(beworks_brand_dir(), "plot-palette.yml"))
}

#' Qualitative plot palette
#'
#' Colors for unordered groups, in plot order: blue, orange, dark-green,
#' blue-grey, yellow, soft-teal. The control grey is not included. See
#' [beworks_control_color()].
#'
#' @param n Number of colors. Leave `NULL` for all six. More than six is an
#'   error.
#' @return An unnamed character vector of hex values.
#' @export
#' @examples
#' beworks_palette(3)
beworks_palette <- function(n = NULL) {
  cols <- unname(beworks_colors(unlist(.beworks_plot_spec()$qualitative)))
  if (is.null(n)) return(cols)
  if (n > length(cols)) {
    stop("Requested ", n, " colors but the qualitative palette has ", length(cols), ".")
  }
  cols[seq_len(n)]
}

#' Control-condition color
#'
#' The grey reserved for a control condition. Default scales never use it.
#'
#' @return A hex value.
#' @export
#' @examples
#' beworks_control_color()
beworks_control_color <- function() unname(beworks_colors(.beworks_plot_spec()$control))

#' Map factor levels to brand colors
#'
#' Builds a named palette for `scale_*_manual(values = ...)`. With `control`,
#' that level gets the control grey and the other levels get the qualitative
#' palette in order. Without it, all levels get the qualitative palette.
#'
#' @param levels Factor levels, usually `levels(x)`.
#' @param control The control level, or `NULL`. Must be one of `levels`.
#' @return A named character vector of hex values, control level first.
#' @export
#' @examples
#' beworks_map_levels(c("Control", "A", "B"), control = "Control")
beworks_map_levels <- function(levels, control = NULL) {
  levels <- as.character(levels)
  if (!is.null(control)) {
    if (!control %in% levels) {
      stop("Control level '", control, "' is not in `levels`.")
    }
    others <- setdiff(levels, control)
    vals <- c(beworks_control_color(), beworks_palette(length(others)))
    levels <- c(control, others)
  } else {
    vals <- beworks_palette(length(levels))
  }
  stats::setNames(vals, levels)
}
