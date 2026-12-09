# Contributing

Fixes, improvements and new themes are welcome. For a new theme, or a large change to one, open an issue first so we
can agree on what it should show.

## The rules every theme follows

1. **The format specification is the only source of truth.** Use only the keys, tags, filters, field types and token
   types in the [Theme Kit specification](https://github.com/opervia-hq/theme-kit/blob/main/spec/theme-format.md).
   If a theme needs something the format can't express, work around it and write it down in
   [docs/format-requests.md](docs/format-requests.md). Don't invent syntax.
2. **Generic everything.** Use no real company, dealer, agency, manufacturer, logo or trademarked design. Use names
   like "Example Motors" and "Sample Realty", and `example.com`.
3. **Design from scratch.** Never copy an existing website's markup, CSS or layout, even with the names removed.
4. **No JavaScript.** Themes are server-rendered HTML and CSS.
5. **Brand values come from tokens.** CSS uses token variables (`var(--color-primary)`) for anything a brand would
   change, and never hard-codes brand colours or fonts.
6. **Images are your own** SVG placeholders, or CC0. Fonts must be under an open licence. Record every third-party
   file, with its source and licence, in [ATTRIBUTION.md](ATTRIBUTION.md).

## The quality bar

- **Design contract:**
  - 6 to 10 tokens: primary, accent, text and background colours, heading and body fonts, a radius and a density;
  - brand fields for logo, name, tagline, phone and address;
  - at least two meaningfully different variants per component.
- **Variety:** three sample brands in `dev/sites/` that look clearly different through tokens, variants and fields
  only, with no markup changes.
- **Robust data:** sample data with very long text, missing photos and prices, absent optional fields, and 0, 1 and
  50 records (`dev/data*.json`). Nothing breaks, and nothing shows empty brackets or "undefined".
- **Data schemas:** a `data/<list>.schema.json` for every list a layout reads, declaring every field the templates
  read.
- **Accessibility:**
  - landmarks (`header`, `nav`, `main`, `footer`), one `<h1>` per page and a sensible heading order;
  - labelled form fields, visible focus styles, and `alt` on every image;
  - WCAG AA contrast for every brand.
- **Performance:** no JavaScript, CSS under 50 KB, `width` and `height` on every image, and `loading="lazy"` on every
  image except the first one above the fold.
- **SEO:** record pages use the record in `<title>` and the meta description, with one canonical link and readable URLs.

## Before you open a pull request

With the [Theme Kit CLI](https://github.com/opervia-hq/theme-kit#install) installed and PowerShell 7 (or Windows
PowerShell 5.1):

```text
pwsh ./tools/check-all.ps1
```

This must print `0 of N checks failed`. It validates every theme with no problems, renders every layout with every
brand and data file, checks contrast, and packages each theme. CI runs the same script on every pull request.

Also:

- Update the theme's `README.md`: its tokens, brand fields, components with their variants and fields, layouts, data
  schemas and sample brands.
- If a brand's look changed, update its screenshot in `docs/screenshots/`. Take it at 1280 × 1400 from
  `opervia-theme dev <theme> --site <theme>/dev/sites/<brand>.json --data <theme>/dev/data.json`.

## Branches, commits and pull requests

- Branch from `main` as `feature/<short-name>`, or `bugfix/<short-name>` for fixes.
- Write commit messages and pull request titles as [Conventional Commits](https://www.conventionalcommits.org),
  scoped to the theme where there is one: `feat(realty): add a map variant to the contact page`,
  `fix(automobile): keep long model names on two lines`.
- Keep one change per pull request. Pull requests are squash-merged.

## Licence

The themes are dual-licensed under either of [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE). Unless you state
otherwise, any contribution you submit for inclusion is dual-licensed as above, without additional terms or conditions.

If you work with an AI coding agent, point it at [AGENTS.md](AGENTS.md), which holds these rules in more detail.
