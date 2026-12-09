# Opervia Themes

Example themes for the [Opervia Theme Kit](https://github.com/opervia-hq/theme-kit). Each one is a complete theme
in HTML and Liquid, built to be read, run and copied. Each comes with three sample brands that look clearly different
using the same templates: only token values, variants and field values change. Every theme validates with no problems,
renders every page with every sample brand and data file, and passes WCAG AA colour contrast. CI checks all of this on
every change.

## The themes

| Theme | What it shows | Layouts |
|---|---|---|
| [`minimal`](minimal/) | The smallest useful theme, and the one to read first. Pages from one data list, with every template and the stylesheet commented. | `home`, `page` |
| [`automobile`](automobile/) | A dealer's vehicle inventory: search panel, inventory grid, vehicle pages with a gallery and specifications. | `home`, `listing`, `vehicle`, `about`, `contact` |
| [`realty`](realty/) | An agency that sells and lets homes: properties for sale and to rent, agents, enquiry and contact forms. It proves the format isn't automotive-only. | `home`, `listing`, `property`, `agent`, `contact` |

Each theme's README documents its tokens, brand fields, components with their variants and fields, data schemas,
sample brands and known limits.

## Sample brands

The home page of every sample brand, rendered by `opervia-theme dev` from the theme's `dev/data.json`. Within a theme,
the markup is identical.

### minimal

| `example-notes` | `sample-studio` | `placeholder-bakery` |
|---|---|---|
| ![minimal theme, example-notes brand](docs/screenshots/minimal-example-notes.png) | ![minimal theme, sample-studio brand](docs/screenshots/minimal-sample-studio.png) | ![minimal theme, placeholder-bakery brand](docs/screenshots/minimal-placeholder-bakery.png) |

### automobile

| `example-motors` | `harbor-ev` | `summit-trucks` |
|---|---|---|
| ![automobile theme, Example Motors brand](docs/screenshots/automobile-example-motors.png) | ![automobile theme, Harbor Electric brand](docs/screenshots/automobile-harbor-ev.png) | ![automobile theme, Summit Trucks & Auto brand](docs/screenshots/automobile-summit-trucks.png) |

### realty

| `example-estates` | `example-family-homes` | `sample-city-rentals` |
|---|---|---|
| ![realty theme, Example Estates brand](docs/screenshots/realty-example-estates.png) | ![realty theme, Example Family Homes brand](docs/screenshots/realty-example-family-homes.png) | ![realty theme, Sample City Rentals brand](docs/screenshots/realty-sample-city-rentals.png) |

## Preview a theme

You need the [.NET 10 SDK](https://dotnet.microsoft.com/download) and the Theme Kit CLI:

```text
dotnet tool install --global Opervia.ThemeKit.Cli
git clone https://github.com/opervia-hq/themes.git
cd themes
```

Then serve a theme with one of its brands and its sample data, and open <http://localhost:5555/>:

```text
opervia-theme dev automobile --site automobile/dev/sites/harbor-ev.json --data automobile/dev/data.json
opervia-theme dev realty --site realty/dev/sites/sample-city-rentals.json --data realty/dev/data.json
opervia-theme dev minimal --site minimal/dev/sites/placeholder-bakery.json --data minimal/dev/data.json
```

`dev` re-reads the theme on every request, so an edit shows when you refresh. Other pages:

| Theme | Try |
|---|---|
| `automobile` | `/listing`, `/vehicle/2024-example-trailblazer-xl`, `/about`, `/contact` |
| `realty` | `/listing`, `/property/14-maple-avenue`, `/agent/alex-sample`, `/contact` |
| `minimal` | `/page/about` |

Each theme's `dev/` folder also has edge-case data: no records, one, fifty, and `data-edge.json` with very long text,
missing fields and hostile values. Swap it in with `--data` to see how the theme copes.

To start your own theme from one of these, copy its folder, rename it in `theme.json`, and run
`opervia-theme validate <folder>`. Or start from scratch with `opervia-theme init`.

## Shared tools

[`tools/`](tools/) holds the checks every theme must pass. They are PowerShell scripts that run on Windows PowerShell
5.1, or on PowerShell 7 on Windows, Linux and macOS. Each exits `0` on success and `1` on failure.

| Script | Checks |
|---|---|
| `render-matrix.ps1 <theme>` | Validates the theme, then renders every layout with every sample brand and data file. It fails on a failed render, an empty `href` or `src`, or a page without exactly one `<h1>`. |
| `contrast.ps1 <theme>` | Computes the WCAG contrast of every text and background colour pair in the theme's CSS, for every brand. Anything under 4.5:1 fails. |
| `check-all.ps1 [<theme> ...]` | Runs `validate`, `render-matrix.ps1`, `contrast.ps1` and `package` on every theme, then prints a summary. This is what CI runs. |

```text
pwsh ./tools/check-all.ps1
pwsh ./tools/render-matrix.ps1 realty -OutDir ./out/realty
```

They use `opervia-theme` from your `PATH`, or the CLI named by `-Cli` or `OPERVIA_THEME_CLI`. See
[tools/README.md](tools/README.md).

## Contributing

New themes, fixes and improvements are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). Something a theme needs that
the format can't express goes in [docs/format-requests.md](docs/format-requests.md), or as a format request in the
Theme Kit repository.

## Licence

Dual-licensed under either of [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE), at your option. Fonts are under the
SIL Open Font License; see [ATTRIBUTION.md](ATTRIBUTION.md). All images are original placeholders made for these themes.
