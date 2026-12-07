<#
.SYNOPSIS
  Checks the WCAG contrast of every text/background colour pair a theme's CSS uses, for every sample brand.

.DESCRIPTION
  Reads <theme>/assets/theme.css and pairs the colours it sets:
  - a rule that sets both `color` and `background`/`background-color` gives that pair;
  - a rule that sets only one of them takes the other from the nearest rule that encloses it: a selector it starts with
    (`.footer` for `.footer a`), or its BEM block (`.card` and `.card--*` for `.card__title`); failing that, from `body`.
  Colours are `var(--color-…)` tokens, hex values, `white`/`black`, and `color-mix(in srgb, …)` of those (with
  `transparent` mixed over the background). Backgrounds that are images or gradients can't be checked and are listed.
  Each brand in <theme>/dev/sites/*.json gives its token values over the defaults in <theme>/theme.json.
  Fails (exit 1) when any pair is under -Minimum (default 4.5:1, WCAG AA for body text).

.EXAMPLE
  ./tools/contrast.ps1 realty
#>
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Theme,
    [double]$Minimum = 4.5
)

$ErrorActionPreference = 'Stop'
$Theme = (Resolve-Path $Theme).Path
$manifest = Get-Content (Join-Path $Theme 'theme.json') -Raw -Encoding utf8 | ConvertFrom-Json
$cssPath = Join-Path (Join-Path $Theme 'assets') 'theme.css'
if (-not (Test-Path $cssPath)) { Write-Output "$cssPath not found"; exit 1 }
$brands = @(Get-ChildItem (Join-Path (Join-Path $Theme 'dev') 'sites') -Filter '*.json' | Sort-Object Name)
if ($brands.Count -eq 0) { Write-Output "No brands in $(Join-Path $Theme 'dev/sites')"; exit 1 }

# --- Colours -----------------------------------------------------------------------------------------------------

function Split-TopLevel([string]$text, [char]$separator) {
    $parts = @(); $depth = 0; $start = 0
    for ($i = 0; $i -lt $text.Length; $i++) {
        $c = $text[$i]
        if ($c -eq '(') { $depth++ } elseif ($c -eq ')') { $depth-- }
        elseif ($c -eq $separator -and $depth -eq 0) { $parts += $text.Substring($start, $i - $start); $start = $i + 1 }
    }
    $parts += $text.Substring($start)
    return , @($parts | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
}

function ConvertFrom-Hex([string]$hex) {
    $h = $hex.TrimStart('#')
    if ($h.Length -in 3, 4) { $h = -join ($h.ToCharArray() | ForEach-Object { "$_$_" }) }
    $alpha = if ($h.Length -eq 8) { [Convert]::ToInt32($h.Substring(6, 2), 16) / 255 } else { 1.0 }
    return @([Convert]::ToInt32($h.Substring(0, 2), 16), [Convert]::ToInt32($h.Substring(2, 2), 16), [Convert]::ToInt32($h.Substring(4, 2), 16), $alpha)
}

# An RGBA colour (0–255, alpha 0–1) for a CSS colour expression, or $null when it isn't a plain colour.
function Resolve-Colour([string]$expr, [hashtable]$tokens) {
    $e = $expr.Trim()
    if ($e -match '^var\(\s*(--[\w-]+)\s*(?:,(.*))?\)$') {
        if ($tokens.ContainsKey($Matches[1])) { return Resolve-Colour $tokens[$Matches[1]] $tokens }
        if ($Matches[2]) { return Resolve-Colour $Matches[2] $tokens }
        return $null
    }
    if ($e -match '^#[0-9A-Fa-f]{3,8}$') { return ConvertFrom-Hex $e }
    switch ($e) { 'white' { return @(255, 255, 255, 1.0) } 'black' { return @(0, 0, 0, 1.0) } 'transparent' { return @(0, 0, 0, 0.0) } }
    if ($e -match '^color-mix\(\s*in\s+srgb\s*,(.*)\)$') {
        $args2 = Split-TopLevel $Matches[1] ','
        if ($args2.Count -ne 2) { return $null }
        $items = foreach ($a in $args2) {
            if ($a -match '^(.*?)\s+([\d.]+)%$') { @{ Colour = Resolve-Colour $Matches[1] $tokens; Pct = [double]$Matches[2] / 100 } }
            else { @{ Colour = Resolve-Colour $a $tokens; Pct = $null } }
        }
        if ($null -eq $items[0].Colour -or $null -eq $items[1].Colour) { return $null }
        $p1 = $items[0].Pct; $p2 = $items[1].Pct
        if ($null -eq $p1 -and $null -eq $p2) { $p1 = 0.5; $p2 = 0.5 } elseif ($null -eq $p1) { $p1 = 1 - $p2 } elseif ($null -eq $p2) { $p2 = 1 - $p1 }
        $sum = $p1 + $p2; $p1 /= $sum; $p2 /= $sum
        $a1 = $items[0].Colour[3] * $p1; $a2 = $items[1].Colour[3] * $p2; $alpha = $a1 + $a2
        if ($alpha -eq 0) { return @(0, 0, 0, 0.0) }
        # Premultiplied mix, as CSS does.
        $rgb = 0..2 | ForEach-Object { ($items[0].Colour[$_] * $a1 + $items[1].Colour[$_] * $a2) / $alpha }
        return @($rgb[0], $rgb[1], $rgb[2], $alpha)
    }
    return $null
}

function Merge-Over($fg, $bg) {
    $a = $fg[3]
    return @((0..2 | ForEach-Object { $fg[$_] * $a + $bg[$_] * (1 - $a) }) + 1.0)
}

function Get-Luminance($rgb) {
    $c = 0..2 | ForEach-Object { $v = $rgb[$_] / 255; if ($v -le 0.03928) { $v / 12.92 } else { [Math]::Pow(($v + 0.055) / 1.055, 2.4) } }
    return 0.2126 * $c[0] + 0.7152 * $c[1] + 0.0722 * $c[2]
}

function Get-Ratio($fg, $bg) {
    $x = Get-Luminance $fg; $y = Get-Luminance $bg
    return ([Math]::Max($x, $y) + 0.05) / ([Math]::Min($x, $y) + 0.05)
}

# --- CSS rules ---------------------------------------------------------------------------------------------------

$css = [regex]::Replace((Get-Content $cssPath -Raw -Encoding utf8), '(?s)/\*.*?\*/', '')
$rules = @()
foreach ($m in [regex]::Matches($css, '([^{}]+)\{([^{}]*)\}')) {
    $selectors = Split-TopLevel ($m.Groups[1].Value -replace '\s+', ' ') ','
    if ($selectors.Count -eq 0 -or $selectors[0].StartsWith('@')) { continue }
    $fg = $null; $bg = $null; $content = $null
    foreach ($decl in ($m.Groups[2].Value -split ';')) {
        if ($decl -notmatch '^\s*([\w-]+)\s*:\s*(.+?)\s*(!important)?\s*$') { continue }
        $prop = $Matches[1].ToLowerInvariant(); $value = $Matches[2]
        if ($prop -eq 'content') { $content = $value }
        elseif ($prop -eq 'color') { $fg = $value }
        elseif ($prop -eq 'background-color') { $bg = $value }
        elseif ($prop -eq 'background') {
            # The shorthand: its colour, or the whole value when it has an image (not checkable).
            $bg = if ($value -match 'url\(|gradient\(') { $value } else { (Split-TopLevel $value ' ' | Where-Object { $_ -match '^(var\(|#|color-mix\(|white$|black$|transparent$)' } | Select-Object -Last 1) }
        }
    }
    # A ::before/::after with empty content is decoration (a bar, a rule): it has no text to read.
    $decoration = $content -match '^(""|''''|none)$'
    if ($fg -or $bg) {
        foreach ($s in $selectors) {
            if ($decoration -and $s -match '::?(before|after)\b') { continue }
            $rules += [pscustomobject]@{ Selector = $s.Trim(); Fg = $fg; Bg = $bg }
        }
    }
}

# Groups of selectors that enclose $selector, nearest first. A group is a list of exact selectors and `.block--*`
# patterns (any single modifier of the block). Descendant prefixes come first (`.a .b` for `.a .b .c`), then BEM:
# a modifier `.x--y` sits on the block `.x`; an element `.x__y` sits inside `.x` or one of its modifiers.
function Get-Enclosing([string]$selector) {
    $compounds = @(($selector -replace '\s*[>+~]\s*', ' ') -split ' ' | Where-Object { $_ })
    $groups = @()
    for ($i = $compounds.Count - 1; $i -ge 1; $i--) { $groups += , @($compounds[0..($i - 1)] -join ' ') }
    # Modifiers the selector names, e.g. `.finder--card` in `.finder--card .finder__form`: only those can apply.
    $pinned = @([regex]::Matches($selector, '\.[a-z0-9]+(?:-[a-z0-9]+)*--[\w-]+') | ForEach-Object { $_.Value })
    foreach ($compound in @($compounds[-1], $compounds[0]) | Select-Object -Unique) {
        foreach ($m in [regex]::Matches($compound, '\.([a-z0-9]+(?:-[a-z0-9]+)*)(__|--)[\w-]+')) {
            $block = '.' + $m.Groups[1].Value
            $modifiers = @($pinned | Where-Object { $_.StartsWith("$block--") })
            $groups += , $(if ($m.Groups[2].Value -eq '--') { @($block) } elseif ($modifiers.Count) { @($block) + $modifiers } else { @($block, "$block--*") })
        }
    }
    return , $groups
}

function Test-InGroup([string]$ruleSelector, [string[]]$group) {
    foreach ($g in $group) {
        if ($g.EndsWith('--*')) { if ($ruleSelector -notmatch '[\s:>+~\[]' -and $ruleSelector -like $g) { return $true } }
        elseif ($ruleSelector -eq $g) { return $true }
    }
    return $false
}

# The values of $property (Fg or Bg) set by the nearest enclosing rules; empty when none does.
# -Outside: only rules on other elements (for `transparent`, which shows what is behind the element, not its block).
function Find-Enclosing([string]$selector, [string]$property, [switch]$Outside) {
    $own = if ($property -eq 'Fg') { 'Bg' } else { 'Fg' }
    foreach ($entry in (Get-Enclosing $selector)) {
        $group = @($entry)
        if ($Outside -and $group.Count -eq 1 -and $selector -match ([regex]::Escape($group[0]) + '--')) { continue }
        $hits = @($rules | Where-Object { $_.$property -and $_.Selector -ne $selector -and (Test-InGroup $_.Selector $group) })
        # A modifier with its own rule for this element (`.hero--overlay .hero__eyebrow`) overrides it there.
        $hits = @($hits | Where-Object { $h = $_.Selector; -not ($rules | Where-Object { $_.Selector -eq "$h $selector" -and $_.$own }) })
        if ($hits.Count -eq 0) { continue }
        $values = @($hits | ForEach-Object { $_.$property })
        # Only some modifiers set it: without them the element takes the page's value, so check that too.
        if ($group | Where-Object { $_.EndsWith('--*') }) {
            if (-not ($hits | Where-Object { $_.Selector -in $group })) { $values += $(if ($property -eq 'Fg') { $script:pageFg } else { $script:pageBg }) }
        }
        return , @($values | Select-Object -Unique)
    }
    return , @()
}

$body = $rules | Where-Object { $_.Selector -in 'body', 'html', ':root' }
$pageFg = ($body | Where-Object Fg | Select-Object -First 1).Fg; if (-not $pageFg) { $pageFg = 'var(--color-text)' }
$pageBg = ($body | Where-Object Bg | Select-Object -First 1).Bg; if (-not $pageBg) { $pageBg = 'var(--color-background)' }

# Every (text, background) expression pair, with the selectors that give it.
$pairs = [ordered]@{}
foreach ($r in $rules) {
    if ($r.Selector -match '::?(placeholder|selection)' -and -not $r.Fg) { continue }
    $fgs = if ($r.Fg) { @($r.Fg) } else { $f = Find-Enclosing $r.Selector 'Fg'; if ($f.Count) { $f } else { @($pageFg) } }
    $bgs = if ($r.Bg) { @($r.Bg) } else { $b = Find-Enclosing $r.Selector 'Bg'; if ($b.Count) { $b } else { @($pageBg) } }
    foreach ($fg in $fgs) { foreach ($bg in $bgs) {
        if ($fg -in 'inherit', 'currentColor', 'currentcolor' -or $bg -eq 'transparent') {
            if ($bg -eq 'transparent') { $b2 = Find-Enclosing $r.Selector 'Bg' -Outside | Where-Object { $_ -ne 'transparent' }; $bg = if ($b2) { @($b2)[0] } else { $pageBg } }
            if ($fg -in 'inherit', 'currentColor', 'currentcolor') { $f2 = Find-Enclosing $r.Selector 'Fg' | Where-Object { $_ -notin 'inherit', 'currentColor', 'currentcolor' }; $fg = if ($f2) { @($f2)[0] } else { $pageFg } }
        }
        $key = "$fg|$bg"
        if (-not $pairs.Contains($key)) { $pairs[$key] = [pscustomobject]@{ Fg = $fg; Bg = $bg; Selectors = [System.Collections.Generic.List[string]]::new() } }
        if (-not $pairs[$key].Selectors.Contains($r.Selector)) { $pairs[$key].Selectors.Add($r.Selector) }
    } }
}

function Format-Expr([string]$e) { return [regex]::Replace($e, 'var\(--([\w-]+)\)', { param($m) $n = $m.Groups[1].Value; if ($n.StartsWith('color-')) { 'color.' + $n.Substring(6) } else { $n } }) }

# --- Per brand ---------------------------------------------------------------------------------------------------

$failed = 0
$themeName = Split-Path $Theme -Leaf
foreach ($brand in $brands) {
    $site = Get-Content $brand.FullName -Raw -Encoding utf8 | ConvertFrom-Json
    $tokens = @{}
    foreach ($p in $manifest.tokens.PSObject.Properties) { if ($p.Value.type -eq 'color') { $tokens['--' + ($p.Name -replace '\.', '-')] = [string]$p.Value.default } }
    if ($site.tokens) { foreach ($p in $site.tokens.PSObject.Properties) { $k = '--' + ($p.Name -replace '\.', '-'); if ($tokens.ContainsKey($k)) { $tokens[$k] = [string]$p.Value } } }
    $page = Resolve-Colour $pageBg $tokens

    $results = @(); $unchecked = @()
    foreach ($pair in $pairs.Values) {
        $bg = Resolve-Colour $pair.Bg $tokens
        $fg = Resolve-Colour $pair.Fg $tokens
        if ($null -eq $bg -or $null -eq $fg) { $unchecked += $pair; continue }
        if ($bg[3] -lt 1) { $bg = Merge-Over $bg $page }
        if ($fg[3] -lt 1) { $fg = Merge-Over $fg $bg }
        $results += [pscustomobject]@{ Ratio = (Get-Ratio $fg $bg); Pair = $pair }
    }
    $lowest = ($results | Measure-Object Ratio -Minimum).Minimum
    $fails = @($results | Where-Object { $_.Ratio -lt $Minimum })
    $failed += $fails.Count
    Write-Output ("{0} / {1}: {2} pairs, lowest {3:N2}{4}" -f $themeName, $brand.BaseName, $results.Count, $lowest, $(if ($fails.Count) { ", $($fails.Count) under $Minimum" } else { '' }))
    # Ties (X on Y and Y on X have the same ratio) are ordered by text colour, so every PowerShell prints the same order.
    foreach ($x in ($results | Sort-Object Ratio, { $_.Pair.Fg }, { $_.Pair.Bg })) {
        $sel = ($x.Pair.Selectors | Select-Object -First 3) -join ', '; if ($x.Pair.Selectors.Count -gt 3) { $sel += ", +$($x.Pair.Selectors.Count - 3)" }
        Write-Output ("  {0} {1,6:N2}  {2} on {3}  ({4})" -f $(if ($x.Ratio -lt $Minimum) { 'FAIL' } else { '    ' }), $x.Ratio, (Format-Expr $x.Pair.Fg), (Format-Expr $x.Pair.Bg), $sel)
    }
    foreach ($u in $unchecked) { Write-Output ("  not checked  {0} on {1}  ({2})" -f (Format-Expr $u.Fg), (Format-Expr $u.Bg), ($u.Selectors -join ', ')) }
}

if ($failed -gt 0) { Write-Output "$failed pair(s) under $Minimum`:1"; exit 1 }
Write-Output "All pairs at least $Minimum`:1"
exit 0
