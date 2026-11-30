# Generic significance-label helpers. No dependency on ggsignif or ggtext.
# (The source versions also build ggsignif layers; those were tied to
# project-specific variable names and are not copied. See DEFERRED.md on
# the dev branch.)

#' Significance labels
#'
#' `p_to_label()` converts p-values to stars or "p = .012" style labels.
#' `signif_caption()` returns a plain-text caption that explains the stars,
#' for use in `labs(caption = ...)`.
#'
#' @param p Numeric vector of p-values.
#' @param style `"stars"` for `***`, `**`, `*`, `+`, `ns`, or `"p"` for
#'   APA-style values.
#' @return A character vector (`p_to_label()`) or a single string
#'   (`signif_caption()`).
#' @export
#' @examples
#' p_to_label(c(0.0004, 0.03, 0.2))
#' p_to_label(c(0.0004, 0.03, 0.2), style = "p")
#' signif_caption()
p_to_label <- function(p, style = c("stars", "p")) {
  style <- match.arg(style)
  if (style == "stars") {
    as.character(cut(
      p,
      breaks = c(-Inf, .001, .01, .05, .10, Inf),
      labels = c("***", "**", "*", "+", "ns")
    ))
  } else {
    ifelse(
      p < .001,
      "p < .001",
      paste0("p = ", sub("^0", "", formatC(p, format = "f", digits = 3)))
    )
  }
}

#' @rdname p_to_label
#' @export
signif_caption <- function() {
  "Significance: + p < .10; * p < .05; ** p < .01; *** p < .001"
}
