<#
.SYNOPSIS
  Runs every check on every theme: validate, render-matrix.ps1, contrast.ps1 and package.

.DESCRIPTION
  A theme is any folder at the top of this repository with a theme.json. For each one, in order:
  `opervia-theme validate`, `tools/render-matrix.ps1`, `tools/contrast.ps1` and `opervia-theme package`. Every check
  runs even after one fails, and a summary lists the result of each. Exits 1 when anything failed, otherwise 0.
  CI runs this on every pull request.

  The Theme Kit CLI is found as in render-matrix.ps1: -Cli; $env:OPERVIA_THEME_CLI; `opervia-theme` on the PATH; or
  a Release build in ../theme-kit next to this repository. A path ending in .dll is run with `dotnet`.

.EXAMPLE
  ./tools/check-all.ps1
.EXAMPLE
  ./tools/check-all.ps1 minimal realty -PackageDir ./out/packages
#>
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)][string[]]$Themes,
    [string]$Cli,
    [string]$PackageDir = (Join-Path ([IO.Path]::GetTempPath()) 'opervia-theme-packages')
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot

if (-not $Cli) { $Cli = $env:OPERVIA_THEME_CLI }
if (-not $Cli -and (Get-Command 'opervia-theme' -ErrorAction SilentlyContinue)) { $Cli = 'opervia-theme' }
if (-not $Cli) {
    $built = [IO.Path]::Combine($repo, '..', 'theme-kit', 'src', 'Opervia.ThemeKit.Cli', 'bin', 'Release', 'net10.0', 'Opervia.ThemeKit.Cli.dll')
    if (Test-Path $built) { $Cli = (Resolve-Path $built).Path }
}
if (-not $Cli) { Write-Output 'Theme Kit CLI not found: pass -Cli, set OPERVIA_THEME_CLI, or install opervia-theme.'; exit 2 }

if (-not $Themes) {
    $Themes = @(Get-ChildItem $repo -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'theme.json') } | Sort-Object Name | ForEach-Object Name)
}
if ($Themes.Count -eq 0) { Write-Output 'No themes found.'; exit 1 }
New-Item -ItemType Directory -Force $PackageDir | Out-Null

function Invoke-Check([string]$label, [scriptblock]$command) {
    # Output goes to the host, so the function's only output is the exit code.
    Write-Host ''
    Write-Host "==> $label"
    # The CLI reports on stderr; Windows PowerShell would turn that into an error under 'Stop'.
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = 0
    try { & $command 2>&1 | ForEach-Object { Write-Host "$_" } }
    catch { Write-Host "error: $_"; return 1 }
    return [int]$LASTEXITCODE
}

function Invoke-Cli([string[]]$arguments) {
    if ($Cli.EndsWith('.dll')) { & dotnet $Cli @arguments } else { & $Cli @arguments }
}

$results = [System.Collections.Generic.List[object]]::new()
foreach ($theme in $Themes) {
    $path = Join-Path $repo $theme
    $checks = [ordered]@{
        'validate'      = { Invoke-Cli @('validate', $path) }
        'render-matrix' = { & (Join-Path $PSScriptRoot 'render-matrix.ps1') $path -Cli $Cli }
        'contrast'      = { & (Join-Path $PSScriptRoot 'contrast.ps1') $path }
        'package'       = { Invoke-Cli @('package', $path, '--out', $PackageDir) }
    }
    foreach ($check in $checks.GetEnumerator()) {
        $code = Invoke-Check "$theme`: $($check.Key)" $check.Value
        $results.Add([pscustomobject]@{ Theme = $theme; Check = $check.Key; Result = $(if ($code -eq 0) { 'pass' } else { "FAIL (exit $code)" }) })
    }
}

Write-Output ''
Write-Output '==> Summary'
$results | Format-Table -AutoSize | Out-String -Width 200 | ForEach-Object { $_.TrimEnd() } | Write-Output
$failed = @($results | Where-Object Result -ne 'pass').Count
Write-Output "$failed of $($results.Count) checks failed."
if ($failed -gt 0) { exit 1 }
exit 0
