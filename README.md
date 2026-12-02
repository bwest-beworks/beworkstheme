# beworkstheme

BEworks brand colours, a ggplot2 theme and scales, a gt table theme, and Quarto styling files.

The ggplot2 parts were reviewed and tested in November 2026. The gt table theme and the Quarto styling are included but have not been reviewed. Treat them as drafts.

## Install

```r
install.packages("pak")
pak::pak("bwest-beworks/beworkstheme")
```

No GitHub token is needed. If the install fails with "HTTP error 401" or "Bad credentials", R is sending an expired or revoked token from the `GITHUB_PAT` variable, usually set in `~/.Renviron`. Run `Sys.unsetenv("GITHUB_PAT")` and install again. To fix it for good, delete or replace that line in `~/.Renviron` (open it with `file.edit("~/.Renviron")`) and restart R.

The package needs R 4.1 and ggplot2 4.0 or later. `pak` installs the R dependencies. Install gt separately if you use the table theme.

### Fonts

Install Barlow, plus Source Serif 4 if you use the Quarto styling. Both are free on Google Fonts. Install them for your whole system, then restart R. Without Barlow, figures use a plain sans font and R prints a message.

Draw figures with a ragg device so Barlow renders:

- RStudio: Tools > Global Options > General > Graphics > Backend: AGG.
- Saving: `ggsave("fig.png", p, device = ragg::agg_png, width = 7, height = 4.5, dpi = 200)`.
- Quarto or R Markdown: set `dev: ragg_png` under `knitr: opts_chunk:`.

The base `pdf()` device cannot use system fonts. Printing a plot there with Barlow installed fails with "invalid font type".

## Use

```r
library(beworkstheme)
library(ggplot2)
beworks_set_theme()   # makes theme_beworks() the default for the session
```

Loading the package does not change your session theme. Call `beworks_set_theme()`, or add `+ theme_beworks()` to individual plots.

| Task | Code |
|---|---|
| Groups in brand colours | Map `fill` or `colour`. No scale call needed. |
| Control condition in grey | `scale_fill_manual(values = beworks_map_levels(levels(d$group), control = "Control"))` |
| Continuous values | Automatic sequential ramp (yellow to dark green) |
| Values around a midpoint | `scale_fill_beworks_div(midpoint = 0)` |
| Binned values | `scale_fill_beworks_b()` |
| Ordered levels | `scale_fill_beworks_o()` |
| Disagree-to-agree Likert | `scale_fill_beworks_o(type = "diverging")` |
| Bars that sit on the axis line | `scale_y_beworks_bar()`, or `scale_x_beworks_bar()` for horizontal bars |
| Long title | `labs(title = beworks_wrap("..."))` |
| Facets with axis lines on every panel | `facet_wrap(~x, axes = "all")` |
| gt table | `gt_theme_beworks(gt::gt(df))` |

Every scale has `fill` and `colour` versions, for example `scale_colour_beworks_div()`. See `?beworks_scales` and `?theme_beworks` for details.

## Limits

- Six group colours. A seventh group stops with an error that lists the fixes.
- Soft teal (third group) and yellow (fifth group) are faint as thin lines on off-white. Use thicker lines, or fills, when a plot has three or more groups.
- On dark boxplot fills, the median line is hard to see. Use `geom_boxplot(median.colour = "white")`.
- The grey control colour is never assigned automatically. Use `beworks_map_levels()`.

## Quarto files

The brand and style files are installed with the package. Copy them into a Quarto project:

```r
file.copy(system.file("brand", "_brand.yml", package = "beworkstheme"), ".")
file.copy(system.file("quarto", "beworks-theme.scss", package = "beworkstheme"), ".")
```

`system.file("quarto", "_quarto-example.yml", package = "beworkstheme")` is a starting `_quarto.yml`.

`system.file("examples", "gallery.qmd", package = "beworkstheme")` shows every feature. To render it, copy the installed package's `examples`, `brand`, and `quarto` folders to one place, keeping them side by side, then run `quarto render gallery.qmd` in `examples`.

## Layout

```
R/                   functions
inst/brand/          _brand.yml (hex values) and plot-palette.yml (colour order and ramps)
inst/quarto/         SCSS theme and example project config
inst/examples/       gallery.qmd, the visual check
```

Hex values live only in `_brand.yml`. To try a palette change without reinstalling, point the package at an edited copy with `options(beworks.brand_dir = "<path to brand folder>")`.

Report problems or requests to Bryan West.

## License

Copyright BEworks. All rights reserved. The repository is public so that BEworks staff can install the package. See `LICENSE`.
