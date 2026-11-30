# Deferred

## emmeans and contrast table builders

Source: `format_gt_emmeans()` and `generate_freq_table_gt()` from an earlier project.

Not copied. They hard-code project-specific variable names and column assumptions from that project's emmeans output (`term`, `null.value`, `p.value` vs `adj.p.value`).

Generalizing needs:
- Caller-supplied grouping columns instead of the fixed names.
- Label mapping passed as an argument (`cols_label` list).
- Auto-detect `p.value` or `adj.p.value`, and a configurable alpha.
- Keep: APA p-value formatting via `rstatix::p_format()`, italic statistic headers, "95% CI" spanner, bold significant rows with footnote.
- Dependencies to decide on: rstatix, a decimal-alignment approach (`gt::cols_align_decimal()`).

## ggsignif bracket builders

Source: `make_signif_onefactor()` and relatives from the same project. Tied to that project's emmeans objects and variable names. Only `p_to_label()` and a plain caption were copied (`R/helpers-signif.R`). ggsignif and ggtext are not installed in the default library, so the markdown caption was dropped.

## Other gaps

- Logo not bundled (original is a remote URL; download needs approval).
- Font files not bundled.
- No print formats (pdf/typst/docx/pptx).
- No dark variant.
- `plot-palette.yml` is read by custom code. Quarto's brand.yml does not know about it.
