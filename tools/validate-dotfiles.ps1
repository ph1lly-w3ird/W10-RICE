#requires -Version 5.1
<#
.SYNOPSIS
  Static validation for the W10-RICE repository.

.DESCRIPTION
  Checks that all Windows 10 registry dotfiles are UTF-16 LE with BOM,
  structurally valid, and contain the expected AccentPalette / Control Panel /
  DWM / Personalize values. Also validates required docs, the stock restore
  file, relative Markdown links, proof captures, and repository hygiene
  (no machine-specific backup .reg files inside dotfiles/).

  This script does NOT apply any registry changes. It is safe to run anywhere.

.EXAMPLE
  pwsh -NoProfile -File ./tools/validate-dotfiles.ps1
#>
[CmdletBinding()]
param(
  [string]$RepositoryRoot
)

if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
  $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
  $RepositoryRoot = Split-Path -Parent $scriptDir
}

$ErrorActionPreference = 'Stop'
$script:Failures = New-Object System.Collections.Generic.List[string]
$script:Checks = 0

function Add-Failure([string]$Message) {
  $script:Failures.Add($Message) | Out-Null
}

function Assert-True([bool]$Condition, [string]$Message) {
  $script:Checks++
  if (-not $Condition) { Add-Failure $Message }
}

function RepoPath([string]$RelativePath) {
  return (Join-Path $RepositoryRoot ($RelativePath -replace '/', '\'))
}

function Assert-Value($Sections, [string]$Section, [string]$Name, [string]$Expected, [string]$Label) {
  $script:Checks++
  if (-not $Sections.ContainsKey($Section)) {
    Add-Failure "$Label`: missing section [$Section]"
    return
  }
  $sec = $Sections[$Section]
  if (-not $sec.ContainsKey($Name)) {
    Add-Failure "$Label`: missing value '$Name' in [$Section]"
    return
  }
  $actual = [string]$sec[$Name]
  if ($actual -cne $Expected) {
    Add-Failure "$Label`: [$Section] $Name expected '$Expected', found '$actual'"
  }
}

function Read-RegSections([string]$Path, [string]$Label) {
  $bytes = [System.IO.File]::ReadAllBytes($Path)
  $script:Checks++
  if ($bytes.Length -lt 2 -or $bytes[0] -ne 0xFF -or $bytes[1] -ne 0xFE) {
    Add-Failure "$Label`: file is not UTF-16 LE with BOM (expected bytes FF FE)"
    return $null
  }
  $text = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::Unicode)
  $lines = $text -split "`r?`n"
  $script:Checks++
  if (($lines | Where-Object { $_.Trim() -ne '' } | Select-Object -First 1).Trim() -ne 'Windows Registry Editor Version 5.00') {
    Add-Failure "$Label`: missing 'Windows Registry Editor Version 5.00' header"
  }

  $sections = @{}
  $current = $null
  $inHex = $false
  $hexName = $null
  $hexSection = $null
  $hexParts = New-Object System.Collections.Generic.List[string]

  for ($i = 1; $i -lt $lines.Count; $i++) {
    $line = $lines[$i].Trim()
    if ($inHex) {
      if ($line -eq '' -or $line.StartsWith(';')) {
        Add-Failure "$Label` line $($i + 1): blank/comment line inside hex continuation"
        continue
      }
      $continues = $line.EndsWith('\')
      $payload = if ($continues) { $line.Substring(0, $line.Length - 1) } else { $line }
      $payload = $payload.TrimEnd(',')
      if ($payload -notmatch '^[0-9a-fA-F]{2}(,[0-9a-fA-F]{2})*$') {
        Add-Failure "$Label` line $($i + 1): invalid hex continuation line '$line'"
      } else {
        foreach ($part in ($payload -split ',')) { $hexParts.Add($part.ToLowerInvariant()) | Out-Null }
      }
      if (-not $continues) {
        if ($null -ne $hexSection -and $null -ne $hexName) {
          $hexSection[$hexName] = ($hexParts -join '')
        }
        $inHex = $false
        $hexName = $null
        $hexSection = $null
        $hexParts = New-Object System.Collections.Generic.List[string]
      }
      continue
    }

    if ($line -eq '' -or $line.StartsWith(';')) { continue }

    if ($line.StartsWith('[')) {
      if ($line -notmatch '^\[[^\]]+\]$') {
        Add-Failure "$Label` line $($i + 1): malformed section header '$line'"
        continue
      }
      $sectionName = $line.Substring(1, $line.Length - 2)
      if (-not $sections.ContainsKey($sectionName)) { $sections[$sectionName] = @{} }
      $current = $sections[$sectionName]
      continue
    }

    if ($null -eq $current) {
      Add-Failure "$Label` line $($i + 1): value outside of a section"
      continue
    }

    $m = [regex]::Match($line, '^"([^"]+)"=(.+)$')
    if (-not $m.Success) {
      Add-Failure "$Label` line $($i + 1): unexpected line '$line'"
      continue
    }
    $name = $m.Groups[1].Value
    $value = $m.Groups[2].Value.Trim()

    if ($value -eq 'hex:\') {
      $inHex = $true
      $hexName = $name
      $hexSection = $current
      $hexParts = New-Object System.Collections.Generic.List[string]
    } elseif ($value -match '^hex:[0-9a-fA-F,]+$') {
      $current[$name] = ($value.Substring(4) -replace ',', '').ToLowerInvariant()
    } elseif ($value -match '^dword:[0-9a-fA-F]{8}$' -or $value -match '^"[^"]*"$' -or $value -eq '-') {
      $current[$name] = $value
    } else {
      Add-Failure "$Label` line $($i + 1): invalid value syntax '$line'"
    }
  }

  if ($inHex) { Add-Failure "$Label`: unterminated hex continuation for '$hexName'" }
  return $sections
}

function SlotHex([int[]]$Rgb) {
  return ('{0:x2}{1:x2}{2:x2}00' -f $Rgb[0], $Rgb[1], $Rgb[2])
}

$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path

# ---------------------------------------------------------------------------
# 1. Required files
# ---------------------------------------------------------------------------
$requiredFiles = @(
  'README.md', 'LICENSE', 'CHANGELOG.md', 'CONTRIBUTING.md', 'SECURITY.md',
  'CODE_OF_CONDUCT.md', '.gitattributes', '.gitignore', '.editorconfig',
  '.github/workflows/validate.yml', '.github/dependabot.yml',
  '.github/pull_request_template.md',
  '.github/ISSUE_TEMPLATE/bug_report.yml',
  '.github/ISSUE_TEMPLATE/feature_request.yml',
  '.github/ISSUE_TEMPLATE/config.yml',
  'dotfiles/README.md',
  'dotfiles/themes/red-amoled.reg',
  'dotfiles/restore/stock-windows10.reg',
  'docs/README.md', 'docs/COLORS.md', 'docs/TECHNICAL-REFERENCE.md',
  'docs/HOW-IT-WAS-MADE.md', 'docs/VERIFICATION.md', 'docs/MIGRATION.md',
  'docs/pt-BR/COMO-FOI-FEITO.md', 'docs/pt-BR/CORES.md',
  'docs/pt-BR/REFERENCIA-TECNICA.md', 'docs/pt-BR/VERIFICACAO.md',
  'docs/pt-BR/MIGRACAO.md',
  'reference/README.md', 'reference/original-preset-red.reg',
  'tools/verify-themes.ps1', 'tools/validate-dotfiles.ps1'
)
foreach ($rel in $requiredFiles) {
  Assert-True (Test-Path -LiteralPath (RepoPath $rel) -PathType Leaf) "Missing required file: $rel"
}

# ---------------------------------------------------------------------------
# 2. Theme dotfiles
# ---------------------------------------------------------------------------
$accentKey = 'HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Accent'
$accentDef = 'HKEY_USERS\.DEFAULT\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Accent'
$colorsKey = 'HKEY_CURRENT_USER\Control Panel\Colors'
$colorsDef = 'HKEY_USERS\.DEFAULT\Control Panel\Colors'
$dwmKey = 'HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\DWM'
$dwmDef = 'HKEY_USERS\.DEFAULT\SOFTWARE\Microsoft\Windows\DWM'
$persKey = 'HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$persDef = 'HKEY_USERS\.DEFAULT\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$winlogon = 'HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
$policy = 'HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\Personalization'

$themes = [ordered]@{
  'dotfiles/themes/red-amoled.reg'                = @{ S0 = @(190, 0, 0);   S2 = @(255, 0, 0);   S3 = @(255, 0, 0);   Hot = '206 0 0';    Hilight = '255 0 0';   Menu = '190 0 0' }
  'dotfiles/themes/colors/roxo.reg'               = @{ S0 = @(125, 63, 184); S2 = @(168, 85, 247); S3 = @(168, 85, 247); Hot = '136 69 200'; Hilight = '168 85 247'; Menu = '125 63 184' }
  'dotfiles/themes/colors/verde.reg'              = @{ S0 = @(0, 171, 88);  S2 = @(0, 230, 118);  S3 = @(0, 230, 118);  Hot = '0 186 95';   Hilight = '0 230 118';  Menu = '0 171 88' }
  'dotfiles/themes/colors/laranja.reg'            = @{ S0 = @(190, 91, 0);  S2 = @(255, 122, 0);  S3 = @(255, 122, 0);  Hot = '206 99 0';   Hilight = '255 122 0';  Menu = '190 91 0' }
  'dotfiles/themes/colors/amarelo.reg'            = @{ S0 = @(190, 159, 7); S2 = @(255, 214, 10); S3 = @(255, 214, 10); Hot = '206 173 8';  Hilight = '255 214 10'; Menu = '190 159 7' }
  'dotfiles/themes/colors/rosa.reg'               = @{ S0 = @(190, 59, 121); S2 = @(255, 79, 163); S3 = @(255, 79, 163); Hot = '206 64 132'; Hilight = '255 79 163'; Menu = '190 59 121' }
  'dotfiles/themes/colors/marrom.reg'             = @{ S0 = @(137, 86, 38); S2 = @(184, 115, 51); S3 = @(184, 115, 51); Hot = '149 93 41';  Hilight = '184 115 51'; Menu = '137 86 38' }
  'dotfiles/themes/colors/ciano.reg'              = @{ S0 = @(0, 171, 190); S2 = @(0, 229, 255);  S3 = @(0, 229, 255);  Hot = '0 185 206';  Hilight = '0 229 255';  Menu = '0 171 190' }
  'dotfiles/themes/colors/monocromatico.reg'      = @{ S0 = @(190, 190, 190); S2 = @(255, 255, 255); S3 = @(255, 255, 255); Hot = '206 206 206'; Hilight = '255 255 255'; Menu = '190 190 190' }
  'dotfiles/themes/colors/holografico-intel.reg'  = @{ S0 = @(0, 137, 190); S2 = @(0, 184, 255);  S3 = @(110, 86, 255); Hot = '0 149 206';  Hilight = '0 184 255';  Menu = '0 137 190' }
}

$zeros32 = '00000000000000000000000000000000'
foreach ($rel in $themes.Keys) {
  $path = RepoPath $rel
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    Add-Failure "Missing theme file: $rel"
    continue
  }
  $sec = Read-RegSections $path $rel
  if ($null -eq $sec) { continue }
  $e = $themes[$rel]
  $expectedHex = (SlotHex $e.S0) + 'ffffff00' + (SlotHex $e.S2) + (SlotHex $e.S3) + $zeros32

  Assert-Value $sec $accentKey 'AccentColorMenu' 'dword:ff000000' $rel
  Assert-Value $sec $accentKey 'StartColorMenu' 'dword:ff000000' $rel
  Assert-Value $sec $accentKey 'AccentPalette' $expectedHex $rel
  Assert-Value $sec $accentDef 'AccentColorMenu' 'dword:ff000000' $rel
  Assert-Value $sec $accentDef 'StartColorMenu' 'dword:ff000000' $rel
  Assert-Value $sec $accentDef 'AccentPalette' $expectedHex $rel

  Assert-Value $sec $colorsKey 'HotTrackingColor' ('"' + $e.Hot + '"') $rel
  Assert-Value $sec $colorsKey 'Hilight' ('"' + $e.Hilight + '"') $rel
  Assert-Value $sec $colorsKey 'MenuHilight' ('"' + $e.Menu + '"') $rel
  Assert-Value $sec $colorsDef 'HotTrackingColor' ('"' + $e.Hot + '"') $rel
  Assert-Value $sec $colorsDef 'Hilight' ('"' + $e.Hilight + '"') $rel
  Assert-Value $sec $colorsDef 'MenuHilight' ('"' + $e.Menu + '"') $rel

  Assert-Value $sec $dwmKey 'AccentColor' 'dword:ff000000' $rel
  Assert-Value $sec $dwmKey 'AccentColorInactive' 'dword:ff000000' $rel
  Assert-Value $sec $dwmKey 'ColorPrevalence' 'dword:00000001' $rel
  Assert-Value $sec $dwmKey 'ColorizationColor' 'dword:c4000000' $rel
  Assert-Value $sec $dwmKey 'ColorizationAfterglow' 'dword:c4000000' $rel
  Assert-Value $sec $dwmDef 'AccentColor' 'dword:ff000000' $rel
  Assert-Value $sec $dwmDef 'AccentColorInactive' 'dword:ff000000' $rel
  Assert-Value $sec $dwmDef 'ColorPrevalence' 'dword:00000001' $rel

  foreach ($pKey in @($persKey, $persDef)) {
    Assert-Value $sec $pKey 'ColorPrevalence' 'dword:00000001' $rel
    Assert-Value $sec $pKey 'AppsUseLightTheme' 'dword:00000000' $rel
    Assert-Value $sec $pKey 'SystemUsesLightTheme' 'dword:00000000' $rel
    Assert-Value $sec $pKey 'EnabledBlurBehind' 'dword:00000000' $rel
    Assert-Value $sec $pKey 'EnableTransparency' 'dword:00000000' $rel
  }

  Assert-Value $sec $winlogon 'Background' '"0 0 0"' $rel
  Assert-Value $sec $policy 'PersonalColors_Background' '"#000000"' $rel
  Assert-Value $sec $policy 'PersonalColors_Accent' '-' $rel
}

# Guard the approved Red Amoled v5 base byte-for-byte.
$redPath = RepoPath 'dotfiles/themes/red-amoled.reg'
if (Test-Path -LiteralPath $redPath -PathType Leaf) {
  $redHash = (Get-FileHash -LiteralPath $redPath -Algorithm SHA256).Hash.ToLowerInvariant()
  Assert-True ($redHash -eq '83f51db8440c982cd4f653d082148ceb9d9dde3ad2d86d9f444a067d47d6b16d') 'Red Amoled v5 base was modified (SHA-256 mismatch): dotfiles/themes/red-amoled.reg'
}

# ---------------------------------------------------------------------------
# 3. Restore file
# ---------------------------------------------------------------------------
$restoreRel = 'dotfiles/restore/stock-windows10.reg'
$restorePath = RepoPath $restoreRel
if (Test-Path -LiteralPath $restorePath -PathType Leaf) {
  $sec = Read-RegSections $restorePath $restoreRel
  if ($null -ne $sec) {
    $stockHex = 'a6d8ff0076b9ed00429ce3000078d700005a9e000042750000264200f7630c00'
    Assert-Value $sec $accentKey 'AccentColorMenu' 'dword:ffd77800' $restoreRel
    Assert-Value $sec $accentKey 'StartColorMenu' 'dword:ff9e5a00' $restoreRel
    Assert-Value $sec $accentKey 'AccentPalette' $stockHex $restoreRel
    Assert-Value $sec $accentDef 'AccentColorMenu' 'dword:ffd77800' $restoreRel
    Assert-Value $sec $accentDef 'StartColorMenu' 'dword:ff9e5a00' $restoreRel
    Assert-Value $sec $accentDef 'AccentPalette' $stockHex $restoreRel

    foreach ($cKey in @($colorsKey, $colorsDef)) {
      Assert-Value $sec $cKey 'HotTrackingColor' '"0 102 204"' $restoreRel
      Assert-Value $sec $cKey 'Hilight' '"0 120 215"' $restoreRel
      Assert-Value $sec $cKey 'MenuHilight' '"0 120 215"' $restoreRel
    }

    Assert-Value $sec $dwmKey 'AccentColor' 'dword:ffd77800' $restoreRel
    Assert-Value $sec $dwmKey 'ColorizationColor' 'dword:c40078d7' $restoreRel
    Assert-Value $sec $dwmKey 'ColorizationAfterglow' 'dword:c40078d7' $restoreRel
    Assert-Value $sec $dwmKey 'EnableWindowColorization' 'dword:00000000' $restoreRel
    Assert-Value $sec $dwmKey 'AccentColorInactive' '-' $restoreRel
    Assert-Value $sec $dwmDef 'AccentColor' 'dword:ffd77800' $restoreRel
    Assert-Value $sec $dwmDef 'EnableWindowColorization' 'dword:00000044' $restoreRel
    Assert-Value $sec $dwmDef 'AccentColorInactive' '-' $restoreRel

    foreach ($pKey in @($persKey, $persDef)) {
      Assert-Value $sec $pKey 'ColorPrevalence' 'dword:00000000' $restoreRel
      Assert-Value $sec $pKey 'AppsUseLightTheme' 'dword:00000001' $restoreRel
      Assert-Value $sec $pKey 'SystemUsesLightTheme' 'dword:00000001' $restoreRel
      Assert-Value $sec $pKey 'EnabledBlurBehind' 'dword:00000000' $restoreRel
      Assert-Value $sec $pKey 'EnableTransparency' 'dword:00000001' $restoreRel
    }

    Assert-Value $sec $policy 'PersonalColors_Background' '-' $restoreRel
    Assert-Value $sec $policy 'PersonalColors_Accent' '-' $restoreRel
  }
}

# ---------------------------------------------------------------------------
# 4. Repository hygiene and expected dotfiles
# ---------------------------------------------------------------------------
Assert-True (-not (Test-Path -LiteralPath (RepoPath 'dotfiles/backups'))) 'dotfiles/backups must not exist in the public repository'
Assert-True (-not (Test-Path -LiteralPath (RepoPath 'docs/verification/full'))) 'docs/verification/full must not exist in the public repository'

$expectedDotRegs = @($themes.Keys) + @($restoreRel) | Sort-Object
$actualDotRegs = @(Get-ChildItem -LiteralPath (RepoPath 'dotfiles') -Recurse -File -Filter *.reg |
  ForEach-Object { $_.FullName.Substring($RepositoryRoot.Length + 1).Replace('\', '/') } | Sort-Object)
Assert-True (($actualDotRegs -join "`n") -eq ($expectedDotRegs -join "`n")) ("Unexpected set of .reg files under dotfiles/. Expected: {0}; found: {1}" -f ($expectedDotRegs -join ', '), ($actualDotRegs -join ', '))

# Proof captures
$proofs = @(
  'docs/verification/red/1a-zoom-taskbar.png',
  'docs/verification/red/2a-zoom-iniciar-hover.png',
  'docs/verification/red/3a-zoom-iniciar-pressionado.png',
  'docs/verification/red/4a-zoom-slider.png'
)
$colorSlugs = @('Amarelo', 'Ciano', 'Holografico-Intel', 'Laranja', 'Marrom', 'Monocromatico', 'Rosa', 'Roxo', 'Verde')
foreach ($slug in $colorSlugs) {
  foreach ($suffix in @('1-taskbar.png', '2-hover.png', '3-press.png', '4-slider.png')) {
    $proofs += "docs/verification/colors/$slug-$suffix"
  }
}
foreach ($rel in $proofs) {
  Assert-True (Test-Path -LiteralPath (RepoPath $rel) -PathType Leaf) "Missing verification capture: $rel"
}

# Reference preset (kept in its original encoding)
$refPath = RepoPath 'reference/original-preset-red.reg'
if (Test-Path -LiteralPath $refPath -PathType Leaf) {
  $refText = [System.IO.File]::ReadAllText($refPath)
  Assert-True ($refText.StartsWith('Windows Registry Editor Version 5.00')) 'reference/original-preset-red.reg: missing Registry Editor header'
}

# ---------------------------------------------------------------------------
# 5. Relative Markdown links
# ---------------------------------------------------------------------------
$markdownFiles = Get-ChildItem -LiteralPath $RepositoryRoot -Recurse -File -Filter *.md |
  Where-Object { $_.FullName -notmatch '\\\.git\\' }
foreach ($md in $markdownFiles) {
  $text = [System.IO.File]::ReadAllText($md.FullName, [System.Text.Encoding]::UTF8)
  # Ignore fenced code blocks (examples may contain brackets).
  $clean = [regex]::Replace($text, '(?ms)^```.*?^```', '')
  $links = New-Object System.Collections.Generic.List[string]
  foreach ($m in [regex]::Matches($clean, '\]\(([^)]+)\)')) {
    $target = ($m.Groups[1].Value.Trim() -split '\s+')[0]
    $links.Add($target) | Out-Null
  }
  foreach ($m in [regex]::Matches($clean, 'src="([^"]+)"')) {
    $links.Add($m.Groups[1].Value) | Out-Null
  }
  foreach ($link in $links) {
    if ($link -match '^(https?:|mailto:|#)') { continue }
    $pathOnly = ($link -split '#')[0]
    if ($pathOnly -eq '') { continue }
    $decoded = [System.Uri]::UnescapeDataString($pathOnly)
    $candidate = Join-Path $md.DirectoryName ($decoded -replace '/', '\')
    $mdRel = $md.FullName.Substring($RepositoryRoot.Length + 1).Replace('\', '/')
    Assert-True (Test-Path -LiteralPath $candidate) "Broken relative link in ${mdRel}: $link"
  }
}

# ---------------------------------------------------------------------------
# Result
# ---------------------------------------------------------------------------
if ($script:Failures.Count -gt 0) {
  Write-Host ("Validation failed: {0} problem(s) found." -f $script:Failures.Count)
  foreach ($f in $script:Failures) { Write-Host ("  - " + $f) }
  exit 1
}

Write-Host ("Validation passed: {0} checks, {1} dotfiles validated, {2} Markdown files checked." -f $script:Checks, ($themes.Count + 1), $markdownFiles.Count)
exit 0
