# Opervia Themes

Starter and example themes for the [Opervia Theme Kit](../theme-kit/). Each theme lives in its own folder:

```text
themes/<theme>/
├── theme.json
├── layouts/
├── components/
└── assets/
```

| Theme | What it shows |
|---|---|
| [`automobile`](automobile/) | A car dealer's inventory: listing, vehicle pages, about and contact. |
| [`realty`](realty/) | A real-estate agency: properties to buy and rent, agents, contact. Built on format v1 with no format changes. |
| [`minimal`](minimal/) | The smallest useful theme, and the one to read first: a home page and pages from a data list, every file commented. |

Each theme's README documents its tokens, variants, fields, layouts and sample brands.

[`tools/`](tools/) checks any theme: `render-matrix.ps1` renders every layout with every sample brand and data file, and
`contrast.ps1` checks the colour contrast of each brand.

Themes here use generic sample data only. Never copy a real customer's design, content, names or API.

Licensed with the Theme Kit: MIT OR Apache-2.0.
