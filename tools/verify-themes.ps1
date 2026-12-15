<#
.SYNOPSIS
  Harness de teste ao vivo para as variacoes de cor do W10-RICE.

.DESCRIPTION
  Para cada slug informado:
    1. Extrai apenas as secoes HKEY_CURRENT_USER do .reg da variacao.
    2. Importa esse .reg temporario e reinicia o Explorer.
    3. Captura a tela em idle, hover, pressionado e flyout de volume.
    4. Le os pixels e compara com os valores esperados do tema.
    5. Salva as capturas em docs\verification\colors\<Slug>-*.png.

  Feito para tela 1920x1080. As coordenadas sao fixas.
  ATENCAO: aplica os temas de verdade (HKCU) e reinicia o Explorer.
  Ao final, reaplique o tema desejado (por exemplo, red-amoled.reg).

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\verify-themes.ps1 Roxo Verde
#>
param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Slugs)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class TV {
  [DllImport("shcore.dll")] public static extern int SetProcessDpiAwareness(int v);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int X, int Y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[void][TV]::SetProcessDpiAwareness(2)

$repo = Split-Path -Parent $PSScriptRoot
$src  = Join-Path $repo "dotfiles\themes\colors"
$out  = Join-Path $repo "docs\verification\colors"
New-Item -ItemType Directory -Force -Path $out | Out-Null

$meta = @{
  'Roxo'              = @{ Nome='Roxo';              Hover=@(168,85,247);  Press=@(168,85,247) }
  'Verde'             = @{ Nome='Verde';             Hover=@(0,230,118);   Press=@(0,230,118) }
  'Laranja'           = @{ Nome='Laranja';           Hover=@(255,122,0);   Press=@(255,122,0) }
  'Amarelo'           = @{ Nome='Amarelo';           Hover=@(255,214,10);  Press=@(255,214,10) }
  'Rosa'              = @{ Nome='Rosa';              Hover=@(255,79,163);  Press=@(255,79,163) }
  'Marrom'            = @{ Nome='Marrom';            Hover=@(184,115,51);  Press=@(184,115,51) }
  'Ciano'             = @{ Nome='Ciano';             Hover=@(0,229,255);   Press=@(0,229,255) }
  'Monocromatico'     = @{ Nome='Monocromatico';     Hover=@(255,255,255); Press=@(255,255,255) }
  'Holografico-Intel' = @{ Nome='Holografico-Intel'; Hover=@(0,184,255);   Press=@(110,86,255) }
}

function Capture {
  $bmp = New-Object System.Drawing.Bitmap 1920,1080
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen(0,0,0,0,$bmp.Size)
  $g.Dispose()
  return $bmp
}

function SaveCrop($bmp, $path, $x, $y, $w, $h, $scale) {
  $outBmp = New-Object System.Drawing.Bitmap ($w*$scale), ($h*$scale)
  $g = [System.Drawing.Graphics]::FromImage($outBmp)
  $g.InterpolationMode = 'NearestNeighbor'
  $g.PixelOffsetMode = 'Half'
  $g.DrawImage($bmp, (New-Object System.Drawing.Rectangle 0,0,($w*$scale),($h*$scale)), (New-Object System.Drawing.Rectangle $x,$y,$w,$h), [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose()
  $outBmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $outBmp.Dispose()
}

function BrightestIn($bmp, $x0, $x1, $y0, $y1) {
  $best = $null; $bv = -1
  for ($y=$y0; $y -le $y1; $y++) {
    for ($x=$x0; $x -le $x1; $x++) {
      $c = $bmp.GetPixel($x,$y)
      $v = [Math]::Max($c.R, [Math]::Max($c.G, $c.B))
      if ($v -gt $bv) { $bv = $v; $best = $c }
    }
  }
  return $best
}

function Csv($c) { return ("{0},{1},{2}" -f $c.R, $c.G, $c.B) }

function ApplyVariant($slug) {
  $file = Join-Path $src ($slug.ToLower() + ".reg")
  $text = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::Unicode)
  $lines = $text -split "`r?`n"
  $keep = New-Object System.Collections.Generic.List[string]
  $keep.Add('Windows Registry Editor Version 5.00')
  $keep.Add('')
  $active = $false
  foreach ($ln in $lines) {
    if ($ln -match '^\[') {
      $active = $ln.StartsWith('[HKEY_CURRENT_USER')
    }
    if ($active) { $keep.Add($ln) }
  }
  $tmp = Join-Path $env:TEMP ("variant-" + $slug + ".reg")
  [System.IO.File]::WriteAllText($tmp, ($keep -join "`r`n"), [System.Text.Encoding]::Unicode)
  & reg import $tmp | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "reg import falhou para $slug" }
}

foreach ($slug in $Slugs) {
  if (-not $meta.ContainsKey($slug)) { throw "slug desconhecido: $slug" }
  $m = $meta[$slug]

  ApplyVariant $slug
  Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
  Start-Sleep -Milliseconds 6500
  [void][TV]::SetCursorPos(700,400)
  Start-Sleep -Milliseconds 900

  # 1) IDLE
  $b = Capture
  $task = $b.GetPixel(1200,1060)
  $ind = BrightestIn $b 58 140 1074 1079
  SaveCrop $b (Join-Path $out ("$slug-1-taskbar.png")) 0 1030 480 50 3
  $b.Dispose()

  # 2) HOVER
  [void][TV]::SetCursorPos(12,1066); Start-Sleep -Milliseconds 150
  [void][TV]::SetCursorPos(22,1066); Start-Sleep -Milliseconds 1000
  $b = Capture
  $hover = BrightestIn $b 14 31 1050 1066
  $hoverTile = $b.GetPixel(7,1046)
  SaveCrop $b (Join-Path $out ("$slug-2-hover.png")) 0 1035 60 45 12
  $b.Dispose()

  # 3) PRESS
  [TV]::mouse_event(0x0002,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 500
  $b = Capture
  $press = BrightestIn $b 14 31 1050 1066
  $pressTile = $b.GetPixel(7,1046)
  SaveCrop $b (Join-Path $out ("$slug-3-press.png")) 0 1035 60 45 12
  $b.Dispose()
  [void][TV]::SetCursorPos(700,600); Start-Sleep -Milliseconds 120
  [TV]::mouse_event(0x0004,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 700
  [TV]::keybd_event(0x1B,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 400

  # 4) FLYOUT (icone de volume na bandeja)
  [void][TV]::SetCursorPos(1741,1061); Start-Sleep -Milliseconds 300
  [TV]::mouse_event(0x0002,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 40
  [TV]::mouse_event(0x0004,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 1100
  $b = Capture
  $fill = $b.GetPixel(1650,1007)
  $fbg  = $b.GetPixel(1750,975)
  # localizar o polegar (thumb): coluna com mais pixels na cor esperada de "press"
  $expP = $m.Press
  $bestCol = -1; $bestCount = 0
  for ($x=1540; $x -le 1870; $x++) {
    $cnt = 0
    for ($y=996; $y -le 1024; $y++) {
      $c = $b.GetPixel($x,$y)
      if ($c.R -eq $expP[0] -and $c.G -eq $expP[1] -and $c.B -eq $expP[2]) { $cnt++ }
    }
    if ($cnt -gt $bestCount) { $bestCount = $cnt; $bestCol = $x }
  }
  if ($bestCol -ge 0) { $thumb = $b.GetPixel($bestCol,1012) } else { $thumb = $b.GetPixel(0,0) }
  SaveCrop $b (Join-Path $out ("$slug-4-slider.png")) 1500 950 380 100 4
  $b.Dispose()
  [TV]::keybd_event(0x1B,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 300
  [void][TV]::SetCursorPos(700,300); Start-Sleep -Milliseconds 200

  $expH = ($m.Hover -join ',')
  $expP2 = ($m.Press -join ',')
  $okInd   = (($ind.R -eq 255) -and ($ind.G -eq 255) -and ($ind.B -eq 255))
  $okTask  = (($task.R -eq 0) -and ($task.G -eq 0) -and ($task.B -eq 0))
  $okHover = ((Csv $hover) -eq $expH)
  $okPress = ((Csv $press) -eq $expP2)
  $okFill  = ((Csv $fill) -eq $expH)
  $okThumb = ((Csv $thumb) -eq $expP2)
  $okBg    = (($fbg.R -eq 0) -and ($fbg.G -eq 0) -and ($fbg.B -eq 0))
  $okTiles = (($hoverTile.R -eq 25) -and ($hoverTile.G -eq 25) -and ($hoverTile.B -eq 25) -and ($pressTile.R -eq 13) -and ($pressTile.G -eq 13) -and ($pressTile.B -eq 13))
  $allOk = $okInd -and $okTask -and $okHover -and $okPress -and $okFill -and $okThumb -and $okBg -and $okTiles
  "{0,-17} taskbar={1} indic={2} hover={3} press={4} fill={5} thumb={6} bg={7} tiles=({8}/{9}) => {10}" -f `
    $slug, (Csv $task), (Csv $ind), (Csv $hover), (Csv $press), (Csv $fill), (Csv $thumb), (Csv $fbg), (Csv $hoverTile), (Csv $pressTile), $(if($allOk){'OK'}else{'FALHOU'})
}
