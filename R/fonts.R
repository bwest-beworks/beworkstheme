# Font handling for figures and tables. Use ragg devices (ragg::agg_png, or
# knitr dev = "ragg_png") so system fonts render in figures.

#' Check and resolve fonts
#'
#' `beworks_font_available()` reports whether `systemfonts` can see a font
#' family. `beworks_font()` returns `family` if it is installed, otherwise
#' `fallback`, with a message once per session.
#'
#' @param family Font family name.
#' @param fallback Family to use when `family` is not installed.
#' @return `beworks_font_available()` returns `TRUE` or `FALSE`.
#'   `beworks_font()` returns a family name.
#' @export
#' @examples
#' beworks_font_available("Barlow")
#' beworks_font()
beworks_font <- function(family = "Barlow", fallback = "sans") {
  if (beworks_font_available(family)) return(family)
  if (!isTRUE(getOption("beworks.font_warned"))) {
    message("Font '", family, "' not found by systemfonts. Using '", fallback, "'.")
    options(beworks.font_warned = TRUE)
  }
  fallback
}

#' @rdname beworks_font
#' @export
beworks_font_available <- function(family) {
  fonts <- systemfonts::system_fonts()
  family %in% fonts$family
}
