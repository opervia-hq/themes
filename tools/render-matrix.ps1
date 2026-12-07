<#
.SYNOPSIS
  Validates a theme, then renders every layout with every sample brand and every sample data file, and checks each page.

.DESCRIPTION
  - Layouts: <theme>/layouts/*.liquid. A `record` layout (front matter `"mode": "record"`) is rendered once per record
    in its `source` list that has a `key` value: every record when the list has at most -MaxRecords of them, otherwise
    the first, the middle and the last. A data file with no such records skips that layout.
  - Brands: <theme>/dev/sites/*.json. Data: <theme>/dev/data*.json.
  - Each page fails when the render fails, when an `href` or `src` is empty, or when it hasn't exactly one `<h1>`.
  Exits 1 when validation reports an error or any page fails, otherwise 0.

  The Theme Kit CLI is, in order: -Cli; $env:OPERVIA_THEME_CLI; `opervia-theme` on the PATH; or a Release build
  in ../theme-kit next to this repository. A path ending in .dll is run with `dotnet`.

.EXAMPLE
  ./tools/render-matrix.ps1 realty
.EXAMPLE
  ./tools/render-matrix.ps1 automobile -OutDir ./out/automobile
#>
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Theme,
    [string]$Cli,
    [int]$MaxRecords = 20,
    [string]$Url = 'https://www.example.com',
    [string]$OutDir
)

$ErrorActionPreference = 'Stop'
$Theme = (Resolve-Path $Theme).Path
$name = Split-Path $Theme -Leaf

# --- The CLI -----------------------------------------------------------------------------------------------------

if (-not $Cli) { $Cli = $env:OPERVIA_THEME_CLI }
if (-not $Cli -and (Get-Command 'opervia-theme' -ErrorAction SilentlyContinue)) { $Cli = 'opervia-theme' }
if (-not $Cli) {
    $built = [IO.Path]::Combine($PSScriptRoot, '..', '..', 'theme-kit', 'src', 'Opervia.ThemeKit.Cli', 'bin', 'Release', 'net10.0', 'Opervia.ThemeKit.Cli.dll')
    if (Test-Path $built) { $Cli = (Resolve-Path $built).Path }
}
if (-not $Cli) { Write-Output 'Theme Kit CLI not found: pass -Cli, set OPERVIA_THEME_CLI, or install opervia-theme.'; exit 2 }

function Invoke-Cli([string[]]$arguments) {
    # The CLI reports on stderr; Windows PowerShell would turn that into an error under 'Stop'.
    $ErrorActionPreference = 'Continue'
    if ($Cli.EndsWith('.dll')) { $output = & dotnet $Cli @arguments 2>&1 } else { $output = & $Cli @arguments 2>&1 }
    return [pscustomobject]@{ Code = $LASTEXITCODE; Text = ($output | ForEach-Object { "$_" }) -join "`n" }
}

# The CLI writes UTF-8; read it as UTF-8 on Windows PowerShell too.
$previousEncoding = [Console]::OutputEncoding
try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false) } catch { }

try {
    # --- Validate ----------------------------------------------------------------------------------------------------

    $validation = Invoke-Cli @('validate', $Theme)
    Write-Output $validation.Text
    if ($validation.Code -ne 0) { Write-Output "$name`: validation failed"; exit 1 }

    # --- Inputs ------------------------------------------------------------------------------------------------------

    $dev = Join-Path $Theme 'dev'
    $brands = @(Get-ChildItem (Join-Path $dev 'sites') -Filter '*.json' -ErrorAction SilentlyContinue | Sort-Object Name)
    $datas = @(Get-ChildItem $dev -Filter 'data*.json' | Sort-Object Name)
    if ($brands.Count -eq 0 -or $datas.Count -eq 0) { Write-Output "$name`: needs dev/sites/*.json and dev/data*.json"; exit 1 }

    $layouts = foreach ($file in (Get-ChildItem (Join-Path $Theme 'layouts') -Filter '*.liquid' | Sort-Object Name)) {
        $text = Get-Content $file.FullName -Raw -Encoding utf8
        $data = $null
        $front = [regex]::Match($text, '\A---\r?\n(.*?)\r?\n---\r?\n', 'Singleline')
        if ($front.Success) { $data = ($front.Groups[1].Value | ConvertFrom-Json).data }
        [pscustomobject]@{
            Name = $file.BaseName
            Record = ($data -and $data.mode -eq 'record')
            Source = $(if ($data) { $data.source })
            Key = $(if ($data -and $data.key) { $data.key } else { 'slug' })
        }
    }

    if ($OutDir) { New-Item -ItemType Directory -Force $OutDir | Out-Null }

    # --- Render and check --------------------------------------------------------------------------------------------

    $pages = 0; $skipped = 0; $failures = [System.Collections.Generic.List[string]]::new()
    foreach ($brand in $brands) {
        foreach ($dataFile in $datas) {
            $json = Get-Content $dataFile.FullName -Raw -Encoding utf8 | ConvertFrom-Json
            foreach ($layout in $layouts) {
                $keys = @($null)
                if ($layout.Record) {
                    $records = @($json.($layout.Source))
                    $keys = @($records | ForEach-Object { $_.($layout.Key) } | Where-Object { $_ -is [string] -and $_ -ne '' })
                    if ($keys.Count -gt $MaxRecords) { $keys = @($keys[0], $keys[[int][Math]::Floor($keys.Count / 2)], $keys[-1]) }
                    if ($keys.Count -eq 0) { $skipped++; continue }
                }
                foreach ($key in $keys) {
                    $label = "$($brand.BaseName) $($dataFile.Name) $($layout.Name)$(if ($key) { " [$key]" })"
                    $arguments = @('render', $Theme, '--layout', $layout.Name, '--site', $brand.FullName, '--data', $dataFile.FullName, '--url', $Url)
                    if ($key) { $arguments += @('--key', $key) }
                    $result = Invoke-Cli $arguments
                    $pages++
                    if ($result.Code -ne 0) { $failures.Add("$label`: render failed: $(($result.Text -split "`n")[0])"); continue }
                    $html = $result.Text
                    foreach ($m in [regex]::Matches($html, '<[a-z][\w-]*\b[^>]*\s(href|src)\s*=\s*("\s*"|''\s*'')[^>]*>', 'IgnoreCase')) {
                        $failures.Add("$label`: empty $($m.Groups[1].Value): $($m.Value)")
                    }
                    $h1 = [regex]::Matches($html, '<h1[\s>]', 'IgnoreCase').Count
                    if ($h1 -ne 1) { $failures.Add("$label`: $h1 h1 elements") }
                    if ($OutDir) { [IO.File]::WriteAllText((Join-Path $OutDir (($label -replace '[^\w.-]+', '_') + '.html')), $html) }
                }
            }
        }
    }

    foreach ($f in $failures) { Write-Output $f }
    Write-Output ("{0}: {1} pages rendered ({2} brands x {3} data files), {4} record layouts skipped for lack of records, {5} failures" -f $name, $pages, $brands.Count, $datas.Count, $skipped, $failures.Count)
    if ($failures.Count -gt 0) { exit 1 }
    exit 0
}
finally {
    try { [Console]::OutputEncoding = $previousEncoding } catch { }
}
