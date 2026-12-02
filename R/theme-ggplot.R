# ggplot2 theme and scales.

#' BEworks ggplot2 theme
#'
#' A `theme_classic()` base with transparent backgrounds, titles centred
#' across the whole plot, unboxed facet strips, brand colours for layers with
#' no colour or fill mapping, and default brand palettes for mapped colour and
#' fill.
#'
#' Mapped discrete colour and fill use the qualitative palette with no
#' `scale_*` call. More than six levels is an error that says how to fix it.
#' Continuous and binned mappings use the sequential ramp. Ordered factors
#' need [scale_fill_beworks_o()], and the control grey needs
#' [beworks_map_levels()]. Any explicit `scale_*` call overrides the defaults.
#'
#' `beworks_set_theme()` makes the theme the session default. Loading the
#' package does not change the session theme.
#'
#' @param base_size Base font size in points.
#' @param base_family Font family. Falls back to `"sans"` if Barlow is not
#'   installed.
#' @param ... Arguments passed to `theme_beworks()`.
#' @return A ggplot2 theme. `beworks_set_theme()` returns the previous theme
#'   invisibly.
#' @export
#' @examples
#' # Draw with a ragg device so Barlow renders. The pdf() device cannot use
#' # system fonts, so printing there fails when Barlow is installed.
#' library(ggplot2)
#' p <- ggplot(mpg, aes(drv, fill = drv)) +
#'   geom_bar() +
#'   theme_beworks()
theme_beworks <- function(base_size = 12, base_family = beworks_font("Barlow")) {
  th <- ggplot2::theme_classic(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "transparent", color = NA),
      panel.background = ggplot2::element_rect(fill = "transparent", color = NA),
      legend.background = ggplot2::element_rect(fill = "transparent", color = NA),
      legend.key = ggplot2::element_rect(fill = "transparent", color = NA),
      axis.title.y = ggplot2::element_text(margin = ggplot2::margin(r = 12), angle = 90),
      # Titles span the whole plot width, so long titles get the full figure.
      # Title and subtitle centered, caption right. Wrap long titles with beworks_wrap().
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.title = ggplot2::element_text(
        face = "bold",
        size = ggplot2::rel(1.35),
        hjust = 0.5,
        # 12pt gap below the title when there is no subtitle.
        margin = ggplot2::margin(b = 12)
      ),
      plot.subtitle = ggplot2::element_text(
        size = ggplot2::rel(1.05),
        hjust = 0.5,
        # Negative top margin pulls the subtitle up under the title (net 5pt gap).
        margin = ggplot2::margin(t = -7, b = 8)
      ),
      plot.caption = ggplot2::element_text(
        size = ggplot2::rel(5 / 6),
        hjust = 1,
        margin = ggplot2::margin(t = 10)
      ),
      axis.text = ggplot2::element_text(size = ggplot2::rel(5 / 6)),
      # Facet strips: no box, bold label. Extra space separates the panels.
      strip.background = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold", size = ggplot2::rel(1), margin = ggplot2::margin(b = 6)),
      strip.text.y.right = ggplot2::element_text(angle = -90, margin = ggplot2::margin(l = 6)),
      strip.text.y.left = ggplot2::element_text(angle = 90, margin = ggplot2::margin(r = 6)),
      # Switched strips (facet_grid(switch = ...)) go outside the axis, away from the data.
      strip.placement = "outside",
      panel.spacing = ggplot2::unit(14, "pt")
    )

  # Geom defaults and default palettes. These theme elements need ggplot2 4.0,
  # which DESCRIPTION requires.
  cols <- beworks_colors()
  seq_ramp <- .beworks_ramp_oklab("sequential")
  th + ggplot2::theme(
    # Layers with no colour/fill mapping. Points and outlines use dark-grey,
    # smooth lines use blue, and unmapped fills (bars, histograms, boxplots,
    # areas, smooth bands) use blue, matching the first palette slot.
    geom = ggplot2::element_geom(
      ink = unname(cols["dark-grey"]),
      paper = unname(cols["off-white"]),
      accent = unname(cols["blue"]),
      fill = unname(cols["blue"])
    ),
    # Mapped colour/fill with no scale_* call. Discrete uses the qualitative
    # palette (no control grey). Continuous and binned use the sequential
    # ramp. Ordered factors are not covered (use scale_*_beworks_o()), and
    # any explicit scale_* call overrides these.
    palette.fill.discrete = .beworks_default_discrete,
    palette.colour.discrete = .beworks_default_discrete,
    palette.fill.continuous = seq_ramp,
    palette.colour.continuous = seq_ramp
  )
}

#' @rdname theme_beworks
#' @export
beworks_set_theme <- function(...) {
  ggplot2::theme_set(theme_beworks(...))
}

# Default discrete palette for theme_beworks(). Fails with instructions when a
# plot has more levels than the palette, instead of falling back to off-brand
# colours that a report with warning: false would never flag.
.beworks_default_discrete <- function(n) {
  pal <- beworks_palette()
  if (n > length(pal)) {
    stop(
      "theme_beworks() has ", length(pal), " qualitative colours, but this plot needs ", n, ". ",
      "Combine levels, use facets, or add an explicit scale such as scale_fill_hue() or scale_colour_hue().",
      call. = FALSE
    )
  }
  pal[seq_len(n)]
}

#' Wrap long plot text
#'
#' ggplot2 does not wrap titles. Wrap them before passing to `labs()`. At the
#' default size, about 70 title characters fit on one line of a 7-inch
#' figure. Single line breaks already in `x` are treated as spaces and
#' re-wrapped.
#'
#' @param x Character vector.
#' @param width Target line width in characters.
#' @return A character vector with `"\n"` line breaks. `NA` stays `NA`.
#' @export
#' @examples
#' beworks_wrap("Treatment B raised mean ratings by about a point relative to control", 40)
beworks_wrap <- function(x, width = 60) {
  vapply(
    x,
    function(s) if (is.na(s)) NA_character_ else paste(strwrap(s, width = width), collapse = "\n"),
    character(1),
    USE.NAMES = FALSE
  )
}

#' BEworks colour scales
#'
#' Each scale has `fill`, `color`, and `colour` versions.
#'
#' * `_d`: discrete groups, qualitative palette in order. The control grey is
#'   never used. To give a control level the grey, use
#'   `scale_fill_manual(values = beworks_map_levels(levels(x), control = "Control"))`.
#' * `_c`: continuous, sequential ramp from yellow (low) through soft-teal to
#'   dark-green (high).
#' * `_b`: binned, the sequential ramp in steps. Set classes with `n.breaks`
#'   or `breaks`.
#' * `_div`: diverging, orange through white to blue, with white at
#'   `midpoint`.
#' * `_o`: ordered categories, evenly spaced along a ramp. `type = "sequential"`
#'   suits one-directional order such as frequency. `type = "diverging"` suits
#'   bipolar order such as disagree-to-agree Likert items. With an odd number
#'   of levels the middle level is white.
#'
#' Ramp scales blend their anchor colours in OKLab. ggplot2's own gradients
#' blend in CIELAB, which turns the blue half of the diverging ramp lavender.
#' Yellow and white are weak as thin lines on off-white, so prefer fills.
#'
#' @param ... Arguments passed to the underlying ggplot2 scale function.
#' @param midpoint Data value shown as the white middle of the diverging ramp.
#' @param type Ramp for ordinal scales: `"sequential"` or `"diverging"`.
#' @return A ggplot2 scale.
#' @name beworks_scales
#' @examples
#' library(ggplot2)
#' g <- expand.grid(x = 1:12, y = 1:8)
#' p <- ggplot(g, aes(x, y, fill = (x - 6.5) * y)) +
#'   geom_tile() +
#'   scale_fill_beworks_div()
NULL

#' @rdname beworks_scales
#' @export
scale_fill_beworks_d <- function(...) {
  ggplot2::discrete_scale("fill", palette = function(n) beworks_palette(n), ...)
}

#' @rdname beworks_scales
#' @export
scale_color_beworks_d <- function(...) {
  ggplot2::discrete_scale("colour", palette = function(n) beworks_palette(n), ...)
}

#' @rdname beworks_scales
#' @export
scale_colour_beworks_d <- scale_color_beworks_d

#' @rdname beworks_scales
#' @export
scale_fill_beworks_c <- function(...) {
  ggplot2::scale_fill_gradientn(colours = .beworks_ramp_oklab("sequential"), ...)
}

#' @rdname beworks_scales
#' @export
scale_color_beworks_c <- function(...) {
  ggplot2::scale_color_gradientn(colours = .beworks_ramp_oklab("sequential"), ...)
}

#' @rdname beworks_scales
#' @export
scale_colour_beworks_c <- scale_color_beworks_c

#' @rdname beworks_scales
#' @export
scale_fill_beworks_div <- function(midpoint = 0, ...) {
  ggplot2::scale_fill_gradientn(
    colours = .beworks_ramp_oklab("diverging"), rescaler = .beworks_mid_rescaler(midpoint), ...
  )
}

#' @rdname beworks_scales
#' @export
scale_color_beworks_div <- function(midpoint = 0, ...) {
  ggplot2::scale_color_gradientn(
    colours = .beworks_ramp_oklab("diverging"), rescaler = .beworks_mid_rescaler(midpoint), ...
  )
}

#' @rdname beworks_scales
#' @export
scale_colour_beworks_div <- scale_color_beworks_div

#' @rdname beworks_scales
#' @export
scale_fill_beworks_b <- function(...) {
  ggplot2::scale_fill_stepsn(colours = .beworks_ramp_oklab("sequential"), ...)
}

#' @rdname beworks_scales
#' @export
scale_color_beworks_b <- function(...) {
  ggplot2::scale_color_stepsn(colours = .beworks_ramp_oklab("sequential"), ...)
}

#' @rdname beworks_scales
#' @export
scale_colour_beworks_b <- scale_color_beworks_b

#' @rdname beworks_scales
#' @export
scale_fill_beworks_o <- function(type = c("sequential", "diverging"), ...) {
  type <- match.arg(type)
  ggplot2::discrete_scale("fill", palette = function(n) .beworks_ramp_n(type, n), ...)
}

#' @rdname beworks_scales
#' @export
scale_color_beworks_o <- function(type = c("sequential", "diverging"), ...) {
  type <- match.arg(type)
  ggplot2::discrete_scale("colour", palette = function(n) .beworks_ramp_n(type, n), ...)
}

#' @rdname beworks_scales
#' @export
scale_colour_beworks_o <- scale_color_beworks_o

#' Bar chart axis with no gap at zero
#'
#' ggplot2 pads both ends of a continuous axis by 5%, which leaves a gap
#' between the base of the bars and the axis line. These scales remove the
#' padding at the low end and keep 5% at the high end. Use
#' `scale_y_beworks_bar()` for vertical bars and `scale_x_beworks_bar()` for
#' horizontal bars, including stacked and filled bars.
#'
#' The theme cannot set this, because axis padding belongs to the scale and
#' ggplot2 has no theme element for it. Add the scale to each bar chart.
#' Bars with negative values end at the axis line too.
#'
#' @param ... Arguments passed to [ggplot2::scale_y_continuous()] or
#'   [ggplot2::scale_x_continuous()], such as `labels` or `breaks`.
#' @param expand Axis padding. The default is no padding at the low end and
#'   5% at the high end.
#' @return A ggplot2 position scale.
#' @export
#' @examples
#' library(ggplot2)
#' d <- data.frame(group = c("A", "B", "C"), mean = c(3.1, 3.8, 4.2))
#' p <- ggplot(d, aes(group, mean)) +
#'   geom_col() +
#'   scale_y_beworks_bar()
scale_y_beworks_bar <- function(..., expand = ggplot2::expansion(mult = c(0, 0.05))) {
  ggplot2::scale_y_continuous(..., expand = expand)
}

#' @rdname scale_y_beworks_bar
#' @export
scale_x_beworks_bar <- function(..., expand = ggplot2::expansion(mult = c(0, 0.05))) {
  ggplot2::scale_x_continuous(..., expand = expand)
}

# n evenly spaced colors along a ramp, ends included. One level gets the middle.
.beworks_ramp_n <- function(kind, n) {
  .beworks_ramp_oklab(kind, at = if (n == 1) 0.5 else seq(0, 1, length.out = n))
}

# Anchor colors for a ramp, as listed in plot-palette.yml.
.beworks_ramp <- function(kind = c("sequential", "diverging")) {
  kind <- match.arg(kind)
  spec <- yaml::read_yaml(file.path(beworks_brand_dir(), "plot-palette.yml"))[[kind]]
  unname(beworks_colors(unlist(spec)))
}

# Ramp colors at positions `at` (0 to 1), blended linearly in OKLab between
# evenly spaced anchors. The default 101 samples are dense enough that
# ggplot2's own blending between neighbouring samples does not matter.
.beworks_ramp_oklab <- function(kind, at = seq(0, 1, length.out = 101)) {
  m <- farver::decode_colour(.beworks_ramp(kind), to = "oklab")
  k <- nrow(m) - 1
  pos <- pmin(pmax(at, 0), 1) * k
  i <- pmin(floor(pos), k - 1)
  f <- pos - i
  farver::encode_colour((1 - f) * m[i + 1, , drop = FALSE] + f * m[i + 2, , drop = FALSE], from = "oklab")
}

# Rescaler that maps `midpoint` to the middle of the ramp, as scale_*_gradient2() does.
.beworks_mid_rescaler <- function(midpoint) {
  function(x, to = c(0, 1), from = range(x, na.rm = TRUE)) {
    scales::rescale_mid(x, to = to, from = from, mid = midpoint)
  }
}
