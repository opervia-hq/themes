# Theme tools

Checks that work on any theme in this repository. Each takes the theme folder as its argument and finds the sample
brands in `<theme>/dev/sites/*.json` and the sample data in `<theme>/dev/data*.json`. Each exits `0` when everything
passes and `1` when something fails, so they can gate a merge. CI runs `check-all.ps1` on every pull request.

| Script | Checks |
|---|---|
| `render-matrix.ps1` | Validates the theme, then renders every layout × brand × data file. A failed render, an empty `href` or `src`, or a page without exactly one `<h1>` is a failure. |
| `contrast.ps1` | The WCAG contrast of every text/background colour pair the theme's CSS uses, for every brand. Under 4.5:1 is a failure. |
| `check-all.ps1` | Every theme (or the ones named): `opervia-theme validate`, `render-matrix.ps1`, `contrast.ps1` and `opervia-theme package`, then a summary. |

## Requirements

- PowerShell: Windows PowerShell 5.1 (built into Windows) or PowerShell 7 (`pwsh`, on Windows, Linux and macOS).
- For `render-matrix.ps1` and `check-all.ps1`, the Theme Kit CLI, installed from NuGet with the
  [.NET 10 SDK](https://dotnet.microsoft.com/download):

  ```text
  dotnet tool install --global Opervia.ThemeKit.Cli
  ```

  The scripts use the first of these that exists:
  1. `-Cli <path or command>`;
  2. the `OPERVIA_THEME_CLI` environment variable;
  3. `opervia-theme` on the `PATH`, which is where `dotnet tool install --global` puts it.

  A path ending in `.dll` is run with `dotnet`.

## Windows (PowerShell)

```powershell
cd C:\path\to\themes
.\tools\render-matrix.ps1 realty
.\tools\contrast.ps1 realty
.\tools\check-all.ps1
```

If scripts are blocked, allow them for this session only:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

## Linux and macOS

Install PowerShell 7 ([instructions](https://learn.microsoft.com/powershell/scripting/install/installing-powershell)) and the .NET 10 SDK, then:

```sh
cd /path/to/themes
pwsh ./tools/render-matrix.ps1 realty
pwsh ./tools/contrast.ps1 realty
pwsh ./tools/check-all.ps1
```

## check-all.ps1

```text
check-all.ps1 [<theme> ...] [-Cli <path>] [-PackageDir <folder>]
```

- Without theme names, every folder at the top of the repository that has a `theme.json`.
- Every check runs even after one fails; the summary lists each theme and check as `pass` or `FAIL`.
- Packages are written to `-PackageDir` (default: a folder in the system's temporary directory).

## render-matrix.ps1

```text
render-matrix.ps1 <theme> [-Cli <path>] [-MaxRecords 20] [-Url https://www.example.com] [-OutDir <folder>]
```

- Layouts come from `<theme>/layouts/`. A `record` layout is rendered once per record in its data `source` that has a
  `key` value: every record when there are at most `-MaxRecords` (default 20), otherwise the first, the middle and the
  last. A data file with no such records skips that layout; the summary counts the skips.
- `-Url` is passed as the site URL, so canonical links render.
- `-OutDir` keeps every rendered page as an `.html` file.

Each failure is one line, followed by a summary:

```text
example-estates data-edge.json contact: empty href: <a href="">
realty: 162 pages rendered (3 brands x 5 data files), 6 record layouts skipped for lack of records, 1 failures
```

## contrast.ps1

```text
contrast.ps1 <theme> [-Minimum 4.5]
```

The pairs come from `<theme>/assets/theme.css`:

- A rule that sets both `color` and `background` (or `background-color`) gives that pair.
- A rule that sets only one takes the other from the nearest rule that encloses it: a selector it starts with
  (`.footer` for `.footer a`), or its BEM block (`.card`, or `.card--*` for `.card__title`). Failing that, it uses
  `body`.
- A modifier named in the selector (`.finder--card .finder__form`) limits the block to that modifier. A modifier with
  its own rule for the element (`.hero--overlay .hero__eyebrow`) doesn't count for the element's general rule.
- `background: transparent` shows the enclosing element's background.
- A `::before` or `::after` with empty `content` is decoration and isn't checked.

Colours can be `var(--color-…)` tokens, hex values, `white` and `black`, and `color-mix(in srgb, …)` of those. A colour
mixed with `transparent` is laid over the background. A background that is an image or a gradient can't be checked; it
is listed as "not checked". Each brand's token values replace the defaults from `theme.json`.

For each brand, the output lists every pair, lowest first, with the selectors that use it:

```text
realty / sample-city-rentals: 7 pairs, lowest 5.98
         5.98  color.background on color.primary  (.skip, .btn--solid, .tag--sale, +4)
```

The pairs are a model of the CSS, not of the rendered page. Check unusual cases in the browser: text over images, or
colours set by a parent the selectors don't show.
