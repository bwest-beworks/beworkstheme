#' BEworks theme for gt tables
#'
#' Off-white background, light-grey row striping, dark-grey text, bold
#' titles, and Barlow. Needs the gt package. Pipe-agnostic: works with `|>`
#' and `%>%`. This theme has not been reviewed as thoroughly as the ggplot2
#' parts.
#'
#' @param data A `gt_tbl` object.
#' @param ... Arguments to [gt::tab_options()]. Each one replaces the theme
#'   default of the same name.
#' @param font Font family for the table.
#' @return The modified `gt_tbl`.
#' @export
#' @examples
#' if (requireNamespace("gt", quietly = TRUE)) {
#'   gt::gt(head(mtcars)) |> gt_theme_beworks()
#' }
gt_theme_beworks <- function(data, ..., font = beworks_font("Barlow")) {
  if (!requireNamespace("gt", quietly = TRUE)) {
    stop("gt_theme_beworks() needs the gt package. Install it with install.packages(\"gt\").")
  }
  cols <- beworks_colors()

  # Defaults for tab_options. Anything in `...` overrides a default of the same name.
  opts <- list(
    table.background.color = unname(cols["off-white"]),
    row.striping.background_color = unname(cols["light-grey"]),
    table_body.hlines.color = unname(cols["dark-grey"]),
    table.font.color = unname(cols["dark-grey"]),
    heading.align = "left"
  )
  user <- list(...)
  opts[names(user)] <- user

  data <- gt::opt_table_font(data, font = list(font, "sans-serif", gt::default_fonts()))
  data <- gt::opt_row_striping(data)
  data <- do.call(gt::tab_options, c(list(data = data), opts))
  gt::tab_style(
    data,
    style = gt::cell_text(weight = 700),
    locations = gt::cells_title()
  )
}
