# Instructions for AI agents — Opervia Themes

Read this whole file before changing anything. If an instruction here conflicts with a request, stop and ask.

## 0. Git: the human commits

- **Never run `git commit`, `git push`, `git tag`, `git rebase`, `git reset`, `git merge` or anything that rewrites history, unless the human explicitly asks in that conversation.**
- **Never set or change Git identity** (`user.name`, `user.email`, signing keys) or add `Co-Authored-By` / attribution lines. Commits are made by the human, under the human's own identity.
- `git status`, `git diff` and `git log` are fine.
- At the end of each slice: stop, summarise what changed, and **suggest** a commit message (conventional format). The human reviews, stages and commits.

## 1. What this repository is

Open-source example and starter themes for the **Opervia Theme Kit** (MIT OR Apache-2.0). Each theme shows developers how to build a real, production-quality theme in HTML + Liquid that brand teams can restyle through tokens, variants and fields — without touching markup.

The **format specification** is `spec/theme-format.md` in the Theme Kit repository (https://github.com/opervia-hq/theme-kit; locally, a `../theme-kit` checkout next to this one). It is the only source of truth for what a theme may contain. You may **read** the Theme Kit's `spec/` and run the Theme Kit CLI; never modify anything outside this folder, and never read any other repository.

## 2. Hard rules

1. **Spec first.** Use only keys, tags, filters, field and token types defined in the spec. If you need something the spec lacks, write it in `docs/format-requests.md` and work around it; do not invent syntax.
2. **Generic everything.** No real company, dealer, brokerage, agency, manufacturer logo or trademarked design. Names like "Example Motors", "Sample Realty", `example.com`. Images are your own SVG placeholders or CC0 with the source recorded in `ATTRIBUTION.md`.
3. **Never copy an existing website's markup, CSS or layout**, even with names removed. Design from scratch.
4. **No JavaScript** unless the spec allows it. Themes are server-rendered HTML + CSS.
5. **CSS uses token variables only** for brand-dependent values (`var(--color-primary)`), never hard-coded brand colours or fonts.
6. **Every theme passes** `opervia-theme validate <theme>` with zero problems and renders every layout with its sample data.
7. **One theme slice at a time.** Stop after each slice and suggest a conventional commit message (`feat(automobile):`, `fix(realty):`); the human commits (§0).

## 3. Layout of this repository

```text
themes/
├── <theme>/
│   ├── theme.json
│   ├── layouts/
│   ├── components/<name>/<name>.liquid + <name>.schema.json
│   ├── snippets/
│   ├── assets/theme.css (+ images, fonts)
│   ├── dev/site.json            # a sample brand
│   ├── dev/sites/<brand>.json   # extra sample brands proving variety
│   ├── dev/data.json            # generic sample records
│   └── README.md                # what the theme shows, its tokens, variants and fields
├── tools/                       # shared checks for any theme (see tools/README.md)
│   ├── render-matrix.ps1        # validate + render every layout × brand × data file
│   └── contrast.ps1             # WCAG contrast of every colour pair, per brand
├── docs/format-requests.md
├── ATTRIBUTION.md
└── AGENTS.md
```

## 4. Themes to build, in order

| # | Theme | Purpose | Layouts |
|---|---|---|---|
| 1 | `automobile` | Automotive inventory site | `home`, `listing` (list of vehicles), `vehicle` (record), `about`, `contact` |
| 2 | `realty` | Real-estate listings, proves the format is not automotive-only | `home`, `listing`, `property` (record), `agent`, `contact` |
| 3 | `minimal` | Smallest useful theme; teaching reference, heavily commented | `home`, `page` |

Do not start theme N+1 until theme N meets §6.

## 5. Quality bar for every theme

**Design contract (`theme.json`)**
- 6–10 tokens: at least primary, accent, text, background colours; heading and body fonts (from `options`); radius; spacing density.
- Brand fields: logo (image, required), name, tagline, phone, address.
- Every component has **at least two variants** that look meaningfully different, not just colour swaps.

**Proving variety (the point of the product)**
- Provide **3 sample brands** in `dev/sites/` that use the same theme and look clearly distinct through tokens, variants and fields only. Screenshot-level difference, zero markup changes.

**Components** (automobile example; realty mirrors them)
- `site-header`, `hero`, `search-panel`, `inventory-grid` (places one `vehicle-card` per record), `vehicle-card` (a component with variants, given its record as a data argument), `vehicle-gallery`, `spec-table`, `cta-banner`, `testimonials`, `dealer-info`, `about-story`, `site-footer`.
- Fields have sensible `default`s so a site renders well before a brand team touches it, and `maxLength` where layout breaks on long text.

**Data robustness** (sample data must include these cases)
- Very long names and titles, missing photos, zero or missing price, records with optional fields absent, 0 and 1 and 50 records. Nothing breaks, nothing shows `undefined` or empty brackets.

**Accessibility**
- Semantic landmarks (`header`, `nav`, `main`, `footer`), one `h1` per page, heading order, labelled form fields, visible focus styles, `alt` on every image (from data or the field), colour contrast WCAG AA with every sample brand.

**Performance**
- No JavaScript; CSS under 50 KB per theme; images always have `width`/`height`; first image above the fold not lazy, the rest `loading="lazy"`.

**SEO**
- Record layouts use the record's data in `<title>` and meta description; one canonical; clean, readable URLs in links.

## 6. Definition of done (per theme)

- `opervia-theme validate` exits 0
- Every layout renders with every sample brand via `opervia-theme render` (or `dev`)
- `tools/render-matrix.ps1 <theme>` and `tools/contrast.ps1 <theme>` both pass (exit 0)
- The robustness cases in §5 render cleanly
- Three sample brands are visibly distinct with zero markup changes
- `README.md` documents tokens, variants, fields and layouts
- No real names, logos or copied designs
