# ggplot theme work: handoff, 2026-11-27

## Scope

- ggplot2 elements only. gt, Quarto SCSS, `_brand.yml` typography, and Shiny were not touched.
- No R package yet. Packaging is the end goal. This round tested whether the theme generalizes beyond the experiment plots it was built for.
- Method: stress test the current code, pick between rendered options, stage each change in a scratchpad copy, test, show the diff, then apply. One decision per round.

## Decisions

| Area | Decision | Reason |
|---|---|---|
| Control colour | `control-grey` is reserved. Default scales never use it. Assign with `beworks_map_levels(levels, control = "Control")`. | Grey in slot 1 made every first group look like a control, including plots with no control. |
| Qualitative order | blue, orange, dark-green, blue-grey, yellow, soft-teal | Strongest contrast on off-white first. Worst contrast through slot 4 is 2.25. Grey and soft-teal merge under simulated deuteranopia (ΔE 1), so they now meet only at 7 levels. dark-green added from the brand palette. |
| `beworks_map_levels()` | No silent recycling. Errors past 6 non-control levels. Control level must exist in `levels`. | Recycling gave two groups the same colour with no warning. A typo in `control` used to add a phantom level. |
| Titles | Title and subtitle centred across the whole plot width. Caption right. Title 1.35 × base, subtitle 1.05 ×. | The old centred title at 5/3 × base clipped at about 50 characters. The subtitle sat left under a centred title. |
| Title spacing | Title margin 12pt below. Subtitle pulled up with a −7pt top margin, 8pt below. | Gives space under the title with no subtitle, and keeps title and subtitle together when there is one. |
| Wrapping | `beworks_wrap(x, width = 60)` | ggplot2 does not wrap. About 70 title characters fit at 7 inches. |
| Facet strips | No box. Bold label at body size. 14pt panel spacing. `strip.placement = "outside"`. | The `theme_classic` strip was a white box with a black border. Switched strips crowded the data. |
| Geom defaults | `element_geom(ink = dark-grey, paper = off-white, accent = blue, fill = blue)` | Unmapped bars and histograms were ggplot grey, points black. Blue matches palette slot 1. |
| Sequential ramp | yellow > soft-teal > dark-green | The old off-white > dark-green ramp went grey, and its low end vanished into the off-white page (ΔE 0). |
| Diverging ramp | orange > white > blue | An off-white midpoint vanished into the page. White shows on off-white (ΔE 9). |
| Ramp blending | OKLab, via `.beworks_ramp_oklab()` | ggplot2 blends in CIELAB, which turned the blue half lavender and muddied yellow-to-teal. |
| New scales | `_div` colour, `_b` binned, `_o` ordinal with `type = "diverging"` for bipolar Likert | Gaps found in the stress test. The sequential ordinal reads wrong on disagree-to-agree scales. |
| Default palettes | `theme_beworks()` sets `palette.*.discrete` and `palette.*.continuous` | Brand colours with no `scale_*` call. Past 6 discrete levels it stops with instructions, because a silent fallback would ship off-brand plots under `warning: false`. |
| Text colour | Stays pure black | Dark-grey text with black titles was considered and rejected. |

## Function inventory (R/theme-ggplot.R and R/brand.R)

- Theme: `theme_beworks()`, `beworks_set_theme()`, `beworks_wrap()`
- Colours: `beworks_colors()`, `beworks_palette()`, `beworks_control_color()`, `beworks_map_levels()`
- Scales, each in `fill` and `color`/`colour`: `_d`, `_c`, `_b`, `_o`, `_div`
- Internal: `.beworks_plot_spec()`, `.beworks_ramp()`, `.beworks_ramp_oklab()`, `.beworks_ramp_n()`, `.beworks_mid_rescaler()`, `.beworks_default_discrete()`
- Colour roles and ramp stops live in `brand/plot-palette.yml`. Hex values stay in `_brand.yml`.

## Known limits

- Requires ggplot2 4.0 or later for geom defaults and default palettes. Older ggplot2 gets neither and falls back to ggplot defaults. Tested on 4.0.3 only.
- 6 qualitative colours. A 7th discrete level errors under the default palette and in `beworks_map_levels()`.
- Yellow and soft-teal are weak as thin lines on off-white (contrast 1.20 and 1.57). README says to keep line charts to 4 groups.
- Ordered factors are not covered by the default palette. Use `scale_*_beworks_o()`.
- Boxplot medians are hard to see on dark fills. The theme cannot set outline colour per fill. Use `geom_boxplot(median.colour = "white")`.
- After `beworks_set_theme()`, default palettes persist even if a plot adds another complete theme such as `+ theme_gray()`. ggplot2 fills unset elements from the session theme.
- The subtitle's negative top margin works in ggplot2 4.0.3 but is not a documented guarantee. Fallback: title margin 10pt, subtitle 8pt below, no negative margin.
- Facets: inner panels lack axis lines unless the plot uses `facet_wrap(~x, axes = "all")`. The theme cannot set this.
- The sequential ramp shows a slightly brighter band at the soft-teal stop.
- White legend keys, such as "Neutral" in the diverging Likert chart, are faint on off-white (ΔE 9) and invisible on a white page. Checked on 2026-11-27 and left as is. A theme-wide `legend.key` border boxed in point and line keys. For a plot on a white page, add `guide = guide_legend(override.aes = list(colour = "#918E8C", linewidth = 0.3))` to the scale call.

## Open items

1. Local git repo initialized 2026-11-27, no remote. `examples/gallery.html` is ignored. Render it from `gallery.qmd`.
2. `DEFERRED.md` predates this work. It still lists emmeans and ggsignif builders, logo, fonts, print formats, and dark variant. Nothing in it was addressed today.
3. Untested: Linux and Windows font rendering, slides (revealjs), PDF, and the dark-green slide background against the dark-green palette slot.
4. Not started: gt table review, Quarto SCSS review, Shiny theming, packaging.

## Verification

`examples/gallery.qmd` renders every decision above: palette, control bars, default palette and the 7-level error, a wrapped title, unmapped geoms, a filled boxplot, facets, sequential, binned, and diverging scales, and both ordinal types. Re-render it after any change:

```bash
cd "Meta-projects/beworks-theme/examples" && quarto render gallery.qmd
```

## Backups

Each round backed up the files it replaced to the session scratchpad (`backup-2026-11-27*`, 12 folders). That location is temporary and may already be gone. Treat this note and the current files as the record.
