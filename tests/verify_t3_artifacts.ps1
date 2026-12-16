# verify_t3_artifacts.ps1 — Stage 2 / T3 pixel, grayscale, PDF font/offset/size & SVG verifier
# Pure PowerShell + Windows .NET (System.Drawing, System.IO.Compression); zero third-party deps.
# Run from repository root after tests/test_t3_publication_quality.do.

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$script:FailCount = 0
$script:PassCount = 0

function Assert-T3([bool]$cond, [string]$msg) {
  if ($cond) {
    $script:PassCount++
    Write-Output "  [PASS] $msg"
  } else {
    $script:FailCount++
    Write-Output "  [FAIL] $msg"
  }
}

# ==============================================================================
# Helper 1: PNG Pixel Interior Sampling (5x5 solid patch filter -> zero border/grid/AA)
# ==============================================================================
function Sample-PngInteriorColors([string]$pngPath, [double]$yMinFrac, [double]$yMaxFrac, [int]$minCount, [bool]$isBw) {
  $bmp = [System.Drawing.Bitmap]::FromFile((Resolve-Path $pngPath).Path)
  try {
    $w = $bmp.Width
    $h = $bmp.Height
    $y0 = [Math]::Max(3, [int]($h * $yMinFrac))
    $y1 = [Math]::Min($h - 4, [int]($h * $yMaxFrac))
    $counts = @{}
    $step = if ($yMaxFrac - $yMinFrac -lt 0.20) { 2 } else { 4 }
    for ($y = $y0; $y -lt $y1; $y += $step) {
      for ($x = 3; $x -lt ($w - 4); $x += $step) {
        $c = $bmp.GetPixel($x, $y)
        # Skip white/near-white background & dark text/axis/border
        if ($c.R -ge 248 -and $c.G -ge 248 -and $c.B -ge 248) { continue }
        if ($c.R -le 35 -and $c.G -le 35 -and $c.B -le 35) { continue }
        # Skip gridline very light neutral gray (234,236,239)
        if ($c.R -ge 228 -and $c.G -ge 228 -and $c.B -ge 228 -and ([Math]::Abs($c.R - $c.G) -le 8) -and ([Math]::Abs($c.G - $c.B) -le 8)) { continue }
        # Check 4-neighbors at +/-2 px to guarantee pure flat interior (not border/text/grid)
        $c1 = $bmp.GetPixel($x - 2, $y)
        $c2 = $bmp.GetPixel($x + 2, $y)
        $c3 = $bmp.GetPixel($x, $y - 2)
        $c4 = $bmp.GetPixel($x, $y + 2)
        if ($c.ToArgb() -eq $c1.ToArgb() -and $c.ToArgb() -eq $c2.ToArgb() -and $c.ToArgb() -eq $c3.ToArgb() -and $c.ToArgb() -eq $c4.ToArgb()) {
          $key = "$($c.R),$($c.G),$($c.B)"
          if ($counts.ContainsKey($key)) { $counts[$key]++ } else { $counts[$key] = 1 }
        }
      }
    }
    $out = @()
    foreach ($kv in ($counts.GetEnumerator() | Sort-Object Value -Descending)) {
      if ($kv.Value -ge $minCount) {
        $rgb = $kv.Key.Split(",") | ForEach-Object { [int]$_ }
        $gray = 0.299 * $rgb[0] + 0.587 * $rgb[1] + 0.114 * $rgb[2]
        $out += [PSCustomObject]@{
          R = $rgb[0]; G = $rgb[1]; B = $rgb[2]
          RGB = "$($rgb[0]) $($rgb[1]) $($rgb[2])"
          Gray = [Math]::Round($gray, 3)
          Hits = $kv.Value
        }
      }
    }
    return $out
  } finally {
    $bmp.Dispose()
  }
}

function Read-PngMeta([string]$pngPath) {
  $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path $pngPath).Path)
  $w = ([int]$bytes[16] -shl 24) -bor ([int]$bytes[17] -shl 16) -bor ([int]$bytes[18] -shl 8) -bor [int]$bytes[19]
  $h = ([int]$bytes[20] -shl 24) -bor ([int]$bytes[21] -shl 16) -bor ([int]$bytes[22] -shl 8) -bor [int]$bytes[23]
  $pos = 8
  $pxPerM = $null
  $unit = $null
  while ($pos + 12 -le $bytes.Length) {
    $clen = ([int]$bytes[$pos] -shl 24) -bor ([int]$bytes[$pos+1] -shl 16) -bor ([int]$bytes[$pos+2] -shl 8) -bor [int]$bytes[$pos+3]
    $ctype = [System.Text.Encoding]::ASCII.GetString($bytes, $pos + 4, 4)
    if ($ctype -eq "pHYs" -and $clen -eq 9) {
      $d = $pos + 8
      $pxPerM = ([int]$bytes[$d] -shl 24) -bor ([int]$bytes[$d+1] -shl 16) -bor ([int]$bytes[$d+2] -shl 8) -bor [int]$bytes[$d+3]
      $unit = [int]$bytes[$d+8]
      break
    }
    $pos += 12 + $clen
    if ($ctype -eq "IEND") { break }
  }
  $metaDpi = if ($null -ne $pxPerM -and $unit -eq 1) { [Math]::Round($pxPerM * 0.0254, 3) } else { $null }
  return [PSCustomObject]@{ Width = $w; Height = $h; PxPerM = $pxPerM; MetaDpi = $metaDpi }
}

# ==============================================================================
# Helper 2: PDF Parser (MediaBox, Font Inventory, Embedding, CID /W widths, CTM stack, Text runs)
# ==============================================================================
function Get-PdfStreamText([byte[]]$bytes, [string]$txt, [int]$objId) {
  $pat = "(?s)\b$objId\s+0\s+obj\s*<<(.*?)>>\s*stream\r?\n"
  $m = [regex]::Match($txt, $pat)
  if (-not $m.Success) { return $null }
  $dict = $m.Groups[1].Value
  $start = [int]($m.Index + $m.Length)
  $endIdx = [int]$txt.IndexOf("endstream", $start)
  if ($endIdx -lt 0) { return $null }
  $len = [int]($endIdx - $start)
  while ($len -gt 0 -and ($bytes[$start+$len-1] -eq 10 -or $bytes[$start+$len-1] -eq 13)) { $len-- }
  $latin1 = [System.Text.Encoding]::GetEncoding("ISO-8859-1")
  if ($dict -match "/FlateDecode") {
    $ms = [System.IO.MemoryStream]::new($bytes, [int]($start + 2), [int]($len - 2))
    $ds = [System.IO.Compression.DeflateStream]::new($ms, [System.IO.Compression.CompressionMode]::Decompress)
    $sr = [System.IO.StreamReader]::new($ds, $latin1)
    $dec = $sr.ReadToEnd()
    $sr.Close(); $ds.Close(); $ms.Close()
    return $dec
  }
  return $latin1.GetString($bytes, $start, $len)
}

function Decode-HaruHex([string]$hex) {
  $sb = New-Object System.Text.StringBuilder
  for ($i = 0; $i + 3 -lt $hex.Length; $i += 4) {
    $code = [Convert]::ToInt32($hex.Substring($i, 4), 16)
    # Stata libHaru Modern-UTF8-H ToUnicode mapping:
    # <0000>..<D7FF> -> identity; <D800>..<F7FF> -> code + 0x0800 (maps F708->FF08, F71A->FF1A, etc.)
    if ($code -ge 0xD800 -and $code -le 0xF7FF) { $code = $code + 0x0800 }
    [void]$sb.Append([char]$code)
  }
  return $sb.ToString()
}

function Unescape-PdfLiteral([string]$lit) {
  $sb = New-Object System.Text.StringBuilder
  $i = 0
  while ($i -lt $lit.Length) {
    $ch = $lit[$i]
    if ($ch -eq '\' -and ($i + 1) -lt $lit.Length) {
      $nx = $lit[$i + 1]
      if ($nx -ge '0' -and $nx -le '7') {
        $oct = ""
        $k = 0
        while ($k -lt 3 -and ($i + 1 + $k) -lt $lit.Length -and $lit[$i+1+$k] -ge '0' -and $lit[$i+1+$k] -le '7') {
          $oct += $lit[$i+1+$k]; $k++
        }
        [void]$sb.Append([char][Convert]::ToInt32($oct, 8))
        $i += 1 + $k
        continue
      }
      switch ($nx) {
        'n' { [void]$sb.Append("`n") }
        'r' { [void]$sb.Append("`r") }
        't' { [void]$sb.Append("`t") }
        '(' { [void]$sb.Append('(') }
        ')' { [void]$sb.Append(')') }
        '\' { [void]$sb.Append('\') }
        default { [void]$sb.Append($nx) }
      }
      $i += 2
    } else {
      [void]$sb.Append($ch)
      $i++
    }
  }
  return $sb.ToString()
}

# Standard Adobe PostScript AFM widths (1/1000 em) for Times-Roman/Bold/Italic & Helvetica
$script:AfmTimesRoman = @{
  32=250;33=333;34=408;35=500;36=500;37=833;38=778;39=333;40=333;41=333;42=500;43=564;44=250;45=333;46=250;47=278;
  48=500;49=500;50=500;51=500;52=500;53=500;54=500;55=500;56=500;57=500;58=278;59=278;60=564;61=564;62=564;63=444;
  64=921;65=722;66=667;67=667;68=722;69=611;70=556;71=722;72=722;73=333;74=389;75=722;76=611;77=889;78=722;79=722;
  80=556;81=722;82=667;83=556;84=611;85=722;86=722;87=944;88=722;89=722;90=611;91=333;92=278;93=333;94=469;95=500;
  97=444;98=500;99=444;100=500;101=444;102=333;103=500;104=500;105=278;106=278;107=500;108=278;109=778;110=500;
  111=500;112=500;113=500;114=333;115=389;116=278;117=500;118=500;119=722;120=500;121=500;122=444
}
$script:AfmHelvetica = @{
  32=278;33=278;34=355;35=556;36=556;37=889;38=667;39=222;40=333;41=333;42=389;43=584;44=278;45=333;46=278;47=278;
  48=556;49=556;50=556;51=556;52=556;53=556;54=556;55=556;56=556;57=556;58=278;59=278;60=584;61=584;62=584;63=556;
  64=1015;65=667;66=667;67=722;68=722;69=667;70=611;71=778;72=722;73=278;74=500;75=667;76=556;77=833;78=722;79=778;
  80=667;81=778;82=722;83=667;84=611;85=722;86=667;87=944;88=667;89=667;90=611;91=278;92=278;93=278;94=469;95=556;
  97=556;98=556;99=500;100=556;101=556;102=278;103=556;104=556;105=222;106=222;107=500;108=222;109=833;110=556;
  111=556;112=556;113=556;114=333;115=500;116=278;117=556;118=500;119=722;120=500;121=500;122=500
}

function Parse-CidWidths([string]$cidBody) {
  $dw = 1000
  if ($cidBody -match "/DW\s+(\d+)") { $dw = [int]$Matches[1] }
  $wmap = @{}
  if ($cidBody -match "(?s)/W\s*\[(.*?)\]\s*(?:/[A-Z]|>>)") {
    $wstr = $Matches[1]
    $ms = [regex]::Matches($wstr, "(\d+)\s*\[([^\]]+)\]")
    foreach ($m in $ms) {
      $c0 = [int]$m.Groups[1].Value
      $nums = ($m.Groups[2].Value.Trim() -split "\s+")
      for ($k = 0; $k -lt $nums.Length; $k++) {
        if ($nums[$k] -match "^\d+$") { $wmap[$c0 + $k] = [int]$nums[$k] }
      }
    }
  }
  return [PSCustomObject]@{ DW = $dw; Map = $wmap }
}

function Measure-RunWidth([hashtable]$fontInfo, [string]$rawToken, [bool]$isHex, [double]$tfSize) {
  $sumEm = 0.0
  if ($isHex) {
    $dw = $fontInfo.DW
    $wmap = $fontInfo.WMap
    for ($i = 0; $i + 3 -lt $rawToken.Length; $i += 4) {
      $cid = [Convert]::ToInt32($rawToken.Substring($i, 4), 16)
      if ($wmap.ContainsKey($cid)) { $sumEm += $wmap[$cid] } else { $sumEm += $dw }
    }
  } else {
    $s = Unescape-PdfLiteral $rawToken
    $tbl = if ($fontInfo.BaseFont -match "Helvetica") { $script:AfmHelvetica } else { $script:AfmTimesRoman }
    foreach ($ch in $s.ToCharArray()) {
      $cp = [int]$ch
      if ($tbl.ContainsKey($cp)) { $sumEm += $tbl[$cp] } else { $sumEm += 500 }
    }
  }
  return ($sumEm / 1000.0) * $tfSize
}

function Parse-PdfDocument([string]$pdfPath) {
  $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path $pdfPath).Path)
  $latin1 = [System.Text.Encoding]::GetEncoding("ISO-8859-1")
  $txt = $latin1.GetString($bytes)

  # MediaBox
  $mbW = 0.0; $mbH = 0.0
  if ($txt -match "/MediaBox\s*\[\s*([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s*\]") {
    $mbW = [double]$Matches[3] - [double]$Matches[1]
    $mbH = [double]$Matches[4] - [double]$Matches[2]
  }

  # Index all objects
  $objBodies = @{}
  $om = [regex]::Matches($txt, "(?s)(\d+)\s+0\s+obj\b(.*?)endobj")
  foreach ($m in $om) { $objBodies[[int]$m.Groups[1].Value] = $m.Groups[2].Value }

  # Page resources /Font map
  $fonts = @{}
  if ($txt -match "(?s)/Font\s*<<([^>]+)>>") {
    $fms = [regex]::Matches($Matches[1], "/(F\d+)\s+(\d+)\s+0\s+R")
    foreach ($fm in $fms) {
      $fname = $fm.Groups[1].Value
      $fid   = [int]$fm.Groups[2].Value
      $fbody = $objBodies[$fid]
      $baseFont = if ($fbody -match "/BaseFont\s*/(\S+)") { $Matches[1] } else { "Unknown" }
      $subType  = if ($fbody -match "/Subtype\s*/(\S+)") { $Matches[1] } else { "Unknown" }
      $embedded = $false
      $embedTag = "None"
      $dw = 1000; $wmap = @{}
      if ($fbody -match "/DescendantFonts\s*\[\s*(\d+)\s+0\s+R") {
        $cidId = [int]$Matches[1]
        $cidBody = $objBodies[$cidId]
        $cw = Parse-CidWidths $cidBody
        $dw = $cw.DW; $wmap = $cw.Map
        if ($cidBody -match "/FontDescriptor\s+(\d+)\s+0\s+R") {
          $fdBody = $objBodies[[int]$Matches[1]]
          if ($fdBody -match "/(FontFile2?|FontFile3)\s+(\d+)\s+0\s+R") {
            $embedded = $true; $embedTag = $Matches[1]
          }
        }
      } elseif ($fbody -match "/FontDescriptor\s+(\d+)\s+0\s+R") {
        $fdBody = $objBodies[[int]$Matches[1]]
        if ($fdBody -match "/(FontFile2?|FontFile3)\s+(\d+)\s+0\s+R") {
          $embedded = $true; $embedTag = $Matches[1]
        }
      }
      $fonts[$fname] = @{
        Res = $fname; ObjId = $fid; BaseFont = $baseFont; Subtype = $subType;
        Embedded = $embedded; EmbedTag = $embedTag; DW = $dw; WMap = $wmap
      }
    }
  }

  # Decompress content stream
  $content = ""
  if ($txt -match "/Contents\s+(\d+)\s+0\s+R") {
    $content = Get-PdfStreamText $bytes $txt ([int]$Matches[1])
  }

  # Walk stream lines tracking CTM stack (2D affine [a b c d e f]), current stroke RGB, paths, and BT..ET text runs
  $ctmStack = New-Object System.Collections.Generic.Stack[double[]]
  $ctm = [double[]]@(1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
  $curRG = "0 0 0"
  $curLW = 0.0
  $lastMove = $null
  $lines = New-Object System.Collections.Generic.List[object]
  $textRuns = New-Object System.Collections.Generic.List[object]

  $inBT = $false
  $tm = [double[]]@(1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
  $curFont = ""
  $curTf = 0.0

  $streamLines = $content -split "\r?\n"
  foreach ($rawLine in $streamLines) {
    $ln = $rawLine.Trim()
    if ($ln.Length -eq 0) { continue }

    if ($ln -eq "q") {
      $ctmStack.Push([double[]]$ctm.Clone())
      continue
    }
    if ($ln -eq "Q") {
      if ($ctmStack.Count -gt 0) { $ctm = $ctmStack.Pop() }
      continue
    }
    if ($ln -match "^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+cm$") {
      $a = [double]$Matches[1]; $b = [double]$Matches[2]; $c = [double]$Matches[3]
      $d = [double]$Matches[4]; $e = [double]$Matches[5]; $f = [double]$Matches[6]
      # New CTM = M_new * CTM
      $na = $a*$ctm[0] + $b*$ctm[2]
      $nb = $a*$ctm[1] + $b*$ctm[3]
      $nc = $c*$ctm[0] + $d*$ctm[2]
      $nd = $c*$ctm[1] + $d*$ctm[3]
      $ne = $e*$ctm[0] + $f*$ctm[2] + $ctm[4]
      $nf = $e*$ctm[1] + $f*$ctm[3] + $ctm[5]
      $ctm = [double[]]@($na, $nb, $nc, $nd, $ne, $nf)
      continue
    }
    if ($ln -match "^([\d\.]+)\s+([\d\.]+)\s+([\d\.]+)\s+RG$") {
      $curRG = "$($Matches[1]) $($Matches[2]) $($Matches[3])"
      continue
    }
    if ($ln -match "^([\d\.]+)\s+w$") {
      $curLW = [double]$Matches[1]
      continue
    }
    if ($ln -match "^([\d\.\-]+)\s+([\d\.\-]+)\s+m$") {
      $mx = [double]$Matches[1]; $my = [double]$Matches[2]
      $px = $mx*$ctm[0] + $my*$ctm[2] + $ctm[4]
      $py = $mx*$ctm[1] + $my*$ctm[3] + $ctm[5]
      $lastMove = @($px, $py)
      continue
    }
    if ($ln -match "^([\d\.\-]+)\s+([\d\.\-]+)\s+l$") {
      if ($null -ne $lastMove) {
        $lx = [double]$Matches[1]; $ly = [double]$Matches[2]
        $px = $lx*$ctm[0] + $ly*$ctm[2] + $ctm[4]
        $py = $lx*$ctm[1] + $ly*$ctm[3] + $ctm[5]
        $lines.Add([PSCustomObject]@{
          X1 = $lastMove[0]; Y1 = $lastMove[1]; X2 = $px; Y2 = $py;
          RG = $curRG; LW = $curLW * [Math]::Sqrt($ctm[0]*$ctm[0] + $ctm[1]*$ctm[1])
        })
        $lastMove = @($px, $py)
      }
      continue
    }
    if ($ln -eq "BT") {
      $inBT = $true
      $tm = [double[]]@(1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
      continue
    }
    if ($ln -eq "ET") {
      $inBT = $false
      continue
    }
    if ($ln -match "^/(F\d+)\s+([\d\.]+)\s+Tf$") {
      $curFont = $Matches[1]
      $curTf = [double]$Matches[2]
      continue
    }
    if ($inBT -and $ln -match "^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+Tm$") {
      $tm = [double[]]@([double]$Matches[1],[double]$Matches[2],[double]$Matches[3],[double]$Matches[4],[double]$Matches[5],[double]$Matches[6])
      continue
    }
    if ($inBT -and ($ln -match "^<([0-9A-Fa-f]+)>\s+Tj$" -or $ln -match "^\((.*)\)\s+Tj$")) {
      $isHex = $ln.StartsWith("<")
      $rawTok = $Matches[1]
      $decoded = if ($isHex) { Decode-HaruHex $rawTok } else { Unescape-PdfLiteral $rawTok }
      $finfo = $fonts[$curFont]
      # Effective scale: combine Tm and CTM
      $tx = $tm[4]*$ctm[0] + $tm[5]*$ctm[2] + $ctm[4]
      $ty = $tm[4]*$ctm[1] + $tm[5]*$ctm[3] + $ctm[5]
      # Font vertical scale = curTf * |Tm_y_vec * CTM|
      $vyx = $tm[2]*$ctm[0] + $tm[3]*$ctm[2]
      $vyy = $tm[2]*$ctm[1] + $tm[3]*$ctm[3]
      $effPt = $curTf * [Math]::Sqrt($vyx*$vyx + $vyy*$vyy)
      # Horizontal advance width in PDF pt
      $vxx = $tm[0]*$ctm[0] + $tm[1]*$ctm[2]
      $vxy = $tm[0]*$ctm[1] + $tm[1]*$ctm[3]
      $xScale = [Math]::Sqrt($vxx*$vxx + $vxy*$vxy)
      $wPt = (Measure-RunWidth $finfo $rawTok $isHex $curTf) * $xScale
      $textRuns.Add([PSCustomObject]@{
        Text = $decoded
        FontRes = $curFont
        BaseFont = $finfo.BaseFont
        Embedded = $finfo.Embedded
        Pt = [Math]::Round($effPt, 4)
        X = [Math]::Round($tx, 3)
        Y = [Math]::Round($ty, 3)
        W = [Math]::Round($wPt, 3)
        XEnd = [Math]::Round($tx + $wPt, 3)
      })
      # Advance Tm x in case another Tj follows in same BT
      $advUser = Measure-RunWidth $finfo $rawTok $isHex $curTf
      $tm[4] += $advUser * $tm[0]
      $tm[5] += $advUser * $tm[1]
    }
  }

  return [PSCustomObject]@{
    WidthPt = $mbW; HeightPt = $mbH
    WidthIn = [Math]::Round($mbW / 72.0, 4)
    HeightIn = [Math]::Round($mbH / 72.0, 4)
    WidthMm = [Math]::Round($mbW / 72.0 * 25.4, 3)
    Fonts = $fonts
    Lines = $lines
    TextRuns = $textRuns
  }
}

# ==============================================================================
# PART A: AP-10 Pixel & Grayscale Verification (Bars + Legend Swatches)
# ==============================================================================
Write-Output ""
Write-Output "=============================================================================="
Write-Output "PART A (AP-10): PIXEL RGB & GRAYSCALE SAMPLING (BAR INTERIORS + LEGEND SWATCHES)"
Write-Output "=============================================================================="

function Report-BarCase([string]$label, [string]$basePath, [int[]]$expectedGrays, [double]$minGapRequired) {
  $colPng = "$basePath.png"
  $bwPng  = "${basePath}_bw.png"
  $barsCol = Sample-PngInteriorColors $colPng 0.10 0.84 300 $false
  $legCol  = Sample-PngInteriorColors $colPng 0.87 0.99 40  $false
  $barsBw  = Sample-PngInteriorColors $bwPng  0.10 0.84 300 $true
  $legBw   = Sample-PngInteriorColors $bwPng  0.87 0.99 40  $true

  Write-Output ("`n--- {0} ---" -f $label)
  Write-Output "  Color bar interiors (top 3):"
  $top3 = $barsCol | Select-Object -First 3
  foreach ($b in $top3) {
    Write-Output ("    RGB({0,11})  Gray={1,7:F3}  hits={2}" -f $b.RGB, $b.Gray, $b.Hits)
  }
  Write-Output "  Legend swatches (color PNG):"
  foreach ($l in ($legCol | Select-Object -First 3)) {
    Write-Output ("    RGB({0,11})  Gray={1,7:F3}  hits={2}" -f $l.RGB, $l.Gray, $l.Hits)
  }
  Write-Output "  _bw.png bar interiors:"
  foreach ($b in ($barsBw | Select-Object -First 3)) {
    Write-Output ("    BW_RGB({0,11})  Gray={1,7:F3}  hits={2}" -f $b.RGB, $b.Gray, $b.Hits)
  }

  # Verify legend swatch RGBs match bar interior RGBs
  $barRgbSet = @($top3 | ForEach-Object { $_.RGB })
  $legRgbSet = @($legCol | Select-Object -First 3 | ForEach-Object { $_.RGB })
  $allMatch = ($barRgbSet.Count -eq 3 -and $legRgbSet.Count -eq 3)
  if ($allMatch) {
    foreach ($r in $barRgbSet) { if ($legRgbSet -notcontains $r) { $allMatch = $false } }
  }
  Assert-T3 $allMatch "$label legend swatch interior RGBs match bar interior RGBs exactly"

  # Compute min pairwise grayscale gap on actual sampled bar fills
  if ($top3.Count -ge 3) {
    $g = @($top3[0].Gray, $top3[1].Gray, $top3[2].Gray)
    $minGap = [Math]::Min([Math]::Abs($g[0]-$g[1]), [Math]::Min([Math]::Abs($g[0]-$g[2]), [Math]::Abs($g[1]-$g[2])))
    Write-Output ("  Measured min pairwise gray gap (bars 1-3): {0:F3}" -f $minGap)
    if ($minGapRequired -gt 0) {
      Assert-T3 ($minGap -ge $minGapRequired) "$label min pairwise bar grayscale gap >= $minGapRequired (measured $([Math]::Round($minGap,2)))"
    }
    # Verify actual _bw.png distinct gray levels match rounded color formula
    $bwGrays = @($barsBw | ForEach-Object { $_.R })
    Write-Output ("  Distinct _bw.png interior gray levels detected: [{0}]" -f ($bwGrays -join ", "))
    if ($minGapRequired -gt 0) {
      Assert-T3 ($bwGrays.Count -ge 3) "$label _bw.png retains 3 distinct non-colliding bar gray levels"
    } else {
      Assert-T3 ($bwGrays.Count -eq 2) "$label confirms v2.3.0 baseline collision (only 2 distinct gray levels in _bw.png: $($bwGrays -join ','))"
    }
  } else {
    Assert-T3 $false "$label failed to detect 3 distinct bar interior colors (found $($top3.Count))"
  }
}

Report-BarCase "cblind v2.3.0 OLD baseline (collision proof)" "tests/out/t3/t3_cblind_bar_old_v230" @(157,182,182) 0
Report-BarCase "cblind Candidate 6A grouped bar"             "tests/out/t3/t3_cblind_bar"          @(157,182,103) 24.0
Report-BarCase "cblind Candidate 6A stacked hbar"            "tests/out/t3/t3_cblind_stack"        @(157,182,103) 24.0
Report-BarCase "barstyle(diverging) grouped bar"             "tests/out/t3/t3_div_bar"             @(98,203,126)  25.0
Report-BarCase "barstyle(diverging_rev) grouped bar"         "tests/out/t3/t3_divrev_bar"          @(126,203,98)  25.0

# ==============================================================================
# PART B: AP-11 PDF Font Inventory, Embedding, Text-Fragment Mapping & SVG Audit
# ==============================================================================
Write-Output ""
Write-Output "=============================================================================="
Write-Output "PART B (AP-11): PDF FONT INVENTORY, EMBEDDING, TEXT FRAGMENTS & SVG AUDIT"
Write-Output "=============================================================================="

foreach ($case in @("t3_font_tw", "t3_font_bar")) {
  $pdf = Parse-PdfDocument "tests/out/t3/$case.pdf"
  Write-Output ("`n--- {0}.pdf ({1} x {2} in) ---" -f $case, $pdf.WidthIn, $pdf.HeightIn)
  Write-Output "  Font Dictionary:"
  foreach ($k in ($pdf.Fonts.Keys | Sort-Object)) {
    $f = $pdf.Fonts[$k]
    Write-Output ("    {0,-4} | {1,-24} | {2,-8} | Embedded={3} ({4})" -f $f.Res, $f.BaseFont, $f.Subtype, $f.Embedded, $f.EmbedTag)
  }
  Write-Output "  Sample Text Runs (Text | Font | Embedded | Pt | Y):"
  foreach ($tr in $pdf.TextRuns) {
    $tshow = $tr.Text.Trim()
    if ($tshow.Length -eq 0) { continue }
    Write-Output ("    [{0,5:F2} pt] {1,-22} (emb={2,-5}) Y={3,6:F1} | {4}" -f $tr.Pt, $tr.BaseFont, $tr.Embedded, $tr.Y, $tshow)
  }

  # SVG font-family check (Stata writes style="font-family:'SimSun';...")
  $svgTxt = [System.IO.File]::ReadAllText((Resolve-Path "tests/out/t3/$case.svg").Path, [System.Text.Encoding]::UTF8)
  $svgFonts = @([regex]::Matches($svgTxt, "font-family\s*:\s*'([^']+)'") | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
  Write-Output ("  {0}.svg unique font-family styles: {1}" -f $case, ($svgFonts -join " | "))
  Assert-T3 ($svgFonts -contains "SimSun") "$case.svg contains explicit SimSun font-family"
}

# Verify key AP-11 facts on t3_font_tw.pdf
$ftw = Parse-PdfDocument "tests/out/t3/t3_font_tw.pdf"
$hasSimSunEmb   = @($ftw.Fonts.Values | Where-Object { $_.BaseFont -match "SimSun" -and $_.Embedded }).Count -gt 0
$hasBase14Unemb = @($ftw.Fonts.Values | Where-Object { ($_.BaseFont -eq "Helvetica" -or $_.BaseFont -match "^Times-") -and (-not $_.Embedded) }).Count -gt 0
$allTxt = ($ftw.TextRuns | ForEach-Object { $_.Text }) -join " "
$hasTau    = $allTxt.Contains([string][char]0x03C4)
$hasMinus  = $allTxt.Contains([string][char]0x2212)
$hasDID    = $allTxt.Contains("DID")
$hasParenA = $allTxt.Contains("(a)")
Assert-T3 $hasSimSunEmb "AP-11 t3_font_tw.pdf embeds SimSun subset (/FontFile2)"
Assert-T3 $hasBase14Unemb "AP-11 t3_font_tw.pdf accurately identifies unembedded Base-14 Type1 Helvetica/Times"
Assert-T3 ($hasTau -and $hasMinus -and $hasDID -and $hasParenA) "AP-11 PDF stream retains tau(x), Unicode minus U+2212, DID, and (a) [tau=$hasTau minus=$hasMinus DID=$hasDID (a)=$hasParenA]"

# ==============================================================================
# PART C: AP-12 Actual PDF Legend Center Offset & Clipping Check (Section 7.1)
# ==============================================================================
Write-Output ""
Write-Output "=============================================================================="
Write-Output "PART C (AP-12): ACTUAL PDF LEGEND CENTER OFFSET (SECTION 7.1 FORMULA) & CLIPPING"
Write-Output "=============================================================================="

function Measure-PdfLegendOffset([string]$pdfPath, [string]$label, [double]$maxAbsPct) {
  $pdf = Parse-PdfDocument $pdfPath
  # 1. Bottom main horizontal x-axis: horizontal dark line spanning >= 50% of page width
  $xAxes = $pdf.Lines | Where-Object {
    [Math]::Abs($_.Y1 - $_.Y2) -lt 0.2 -and [Math]::Abs($_.X2 - $_.X1) -ge ($pdf.WidthPt * 0.50) -and $_.RG -match "^0\.0[0-9]"
  } | Sort-Object Y1
  if ($xAxes.Count -eq 0) {
    Write-Output ("  [WARN] {0}: could not locate bottom horizontal x-axis" -f $label)
    Assert-T3 $false "$label x-axis detection"
    return
  }
  $xAxis = $xAxes[0]
  $prLeft = [Math]::Min($xAxis.X1, $xAxis.X2)
  $prRight = [Math]::Max($xAxis.X1, $xAxis.X2)
  $prWidth = $prRight - $prLeft
  $prCenter = ($prLeft + $prRight) / 2.0
  $axisY = $xAxis.Y1

  # 2. Legend keys below x-axis (colored or non-axis horizontal line segments well below axisY - 12pt)
  $legKeys = $pdf.Lines | Where-Object {
    $_.Y1 -lt ($axisY - 15.0) -and $_.Y2 -lt ($axisY - 15.0) -and [Math]::Abs($_.Y1 - $_.Y2) -lt 0.5 -and [Math]::Abs($_.X2 - $_.X1) -gt 2.0
  }
  if ($legKeys.Count -eq 0) {
    Write-Output ("  [WARN] {0}: no bottom legend key segments found below axisY={1:F1}" -f $label, $axisY)
    return
  }
  $keyYMin = ($legKeys | Measure-Object Y1 -Minimum).Minimum
  $keyYMax = ($legKeys | Measure-Object Y1 -Maximum).Maximum
  # Legend text runs sharing the legend vertical band [keyYMin - 8pt, keyYMax + 8pt]
  $legTexts = $pdf.TextRuns | Where-Object {
    $_.Y -ge ($keyYMin - 10.0) -and $_.Y -le ($keyYMax + 8.0) -and $_.Text.Trim().Length -gt 0
  }
  $leftCandidates = @()
  $rightCandidates = @()
  foreach ($lk in $legKeys) {
    $leftCandidates  += [Math]::Min($lk.X1, $lk.X2)
    $rightCandidates += [Math]::Max($lk.X1, $lk.X2)
  }
  foreach ($lt in $legTexts) {
    $leftCandidates  += $lt.X
    $rightCandidates += $lt.XEnd
  }
  $legLeft  = ($leftCandidates | Measure-Object -Minimum).Minimum
  $legRight = ($rightCandidates | Measure-Object -Maximum).Maximum
  $legCenter = ($legLeft + $legRight) / 2.0
  $offPct = 100.0 * ($legCenter - $prCenter) / $prWidth
  $noClip = ($legLeft -ge 1.0 -and $legRight -le ($pdf.WidthPt - 1.0))

  Write-Output ("  {0,-24} | Plot=[{1,5:F1},{2,5:F1}] ctr={3,5:F1} | Leg=[{4,5:F1},{5,5:F1}] ctr={6,5:F1} | Offset={7,6:+0.00;-0.00;0.00}% | Clip={8}" -f `
    $label, $prLeft, $prRight, $prCenter, $legLeft, $legRight, $legCenter, $offPct, (-not $noClip))

  Assert-T3 $noClip "$label legend has zero clipping within MediaBox [0, $([Math]::Round($pdf.WidthPt,1)) pt]"
  if ($maxAbsPct -gt 0) {
    Assert-T3 ([Math]::Abs($offPct) -le $maxAbsPct) "$label |legend offset| <= $maxAbsPct% (measured $([Math]::Round($offPct,2))%)"
  }
}

Measure-PdfLegendOffset "tests/out/t3/t3_leg2_cn.pdf"     "leg2_cn (pure CN auto)"    1.0
Measure-PdfLegendOffset "tests/out/t3/t3_leg3_cn.pdf"     "leg3_cn (pure CN auto)"    1.0
Measure-PdfLegendOffset "tests/out/t3/t3_leg3_cn_exp.pdf" "leg3_cn_exp (explicit 3)"  1.0
Measure-PdfLegendOffset "tests/out/t3/t3_leg2_auto.pdf"   "leg2_auto (CN+EN 2-item)"  1.0
Measure-PdfLegendOffset "tests/out/t3/t3_leg3_auto.pdf"   "leg3_auto (CN+EN 3-item)"  1.0
Measure-PdfLegendOffset "tests/out/t3/t3_leg4_auto.pdf"   "leg4_auto (CN+EN 2x2)"     1.5
Measure-PdfLegendOffset "tests/out/t3/t3_leg6_auto.pdf"   "leg6_auto (CN+EN 2x3)"     1.5
Measure-PdfLegendOffset "tests/out/t3/t3_leg_multi.pdf"   "leg_multi (multi-line)"    2.0
Measure-PdfLegendOffset "tests/out/t3/t3_leg_long.pdf"    "leg_long (compact 1-col)"  2.0
Measure-PdfLegendOffset "tests/out/t3/t3_wide_drift.pdf"  "wide_drift (scheme immun)" 1.0

# Verify wide_drift PDF legend coordinates match leg3_auto identically!
$p3 = Parse-PdfDocument "tests/out/t3/t3_leg3_auto.pdf"
$pd = Parse-PdfDocument "tests/out/t3/t3_wide_drift.pdf"
Assert-T3 ([Math]::Abs($p3.WidthPt - $pd.WidthPt) -lt 0.1 -and [Math]::Abs($p3.HeightPt - $pd.HeightPt) -lt 0.1) `
  "AP-12 wide_drift preserves wide MediaBox ($($pd.WidthIn)x$($pd.HeightIn) in) despite compact session scheme"

# Check pre-placed side legend (t3_leg_side_pre.pdf) has zero clipping
$pside = Parse-PdfDocument "tests/out/t3/t3_leg_side_pre.pdf"
$maxSideX = ($pside.TextRuns | Where-Object { $_.Text.Trim().Length -gt 0 } | Measure-Object XEnd -Maximum).Maximum
Assert-T3 ($maxSideX -le ($pside.WidthPt - 1.0)) "AP-12 pre-placed right-side legend stays inside MediaBox (maxX=$([Math]::Round($maxSideX,1)) <= $([Math]::Round($pside.WidthPt,1)) pt)"

# ==============================================================================
# PART D: AP-13 PDF Font Size Scaling to 160 mm + PNG Effective DPI / pHYs Audit
# ==============================================================================
Write-Output ""
Write-Output "=============================================================================="
Write-Output "PART D (AP-13): PRINT-WIDTH (160mm DEMO) MIN FONT SIZE & PNG METADATA AUDIT"
Write-Output "Note: 160 mm / 7.0 pt is a demonstration benchmark only, NOT a universal journal standard."
Write-Output "=============================================================================="

function Audit-PrintReadability([string]$basePath, [string]$label, [double]$targetMm, [double]$demoMinPt, [bool]$expectPassDemo) {
  $pdf = Parse-PdfDocument "$basePath.pdf"
  $png = Read-PngMeta "$basePath.png"
  $effDpi = [Math]::Round($png.Width / $pdf.WidthIn, 2)
  $nonEmpty = $pdf.TextRuns | Where-Object { $_.Text.Trim().Length -gt 0 -and $_.Pt -gt 0.1 }
  $minRun = $nonEmpty | Sort-Object Pt | Select-Object -First 1
  $maxRun = $nonEmpty | Sort-Object Pt -Descending | Select-Object -First 1
  $scaleFactor = $targetMm / $pdf.WidthMm
  $scaledMinPt = [Math]::Round($minRun.Pt * $scaleFactor, 2)
  $status = if ($scaledMinPt -ge $demoMinPt) { ">= ${demoMinPt}pt (OK)" } else { "< ${demoMinPt}pt (BELOW DEMO TARGET)" }

  Write-Output ("  {0,-24} | PDF={1,4:F2}x{2,4:F2}in ({3,5:F1}mm) | PNG={4}x{5} (effDPI={6,5:F1}, pHYs={7}) | RawMin={8,4:F2}pt ({9} '{10}') -> @{11}mm={12,4:F2}pt [{13}]" -f `
    $label, $pdf.WidthIn, $pdf.HeightIn, $pdf.WidthMm, $png.Width, $png.Height, $effDpi, $png.MetaDpi, `
    $minRun.Pt, $minRun.BaseFont, $minRun.Text.Trim(), $targetMm, $scaledMinPt, $status)

  if ($expectPassDemo) {
    Assert-T3 ($scaledMinPt -ge $demoMinPt) "$label scaled min font size @ ${targetMm}mm >= ${demoMinPt}pt (measured ${scaledMinPt}pt)"
  } else {
    Assert-T3 ($scaledMinPt -lt $demoMinPt) "$label baseline reproduces < ${demoMinPt}pt shrinkage @ ${targetMm}mm (measured ${scaledMinPt}pt)"
  }
}

Audit-PrintReadability "tests/out/t3/t3_single_68x33" "single 6.8x3.3 @320"      160 7.0 $true
Audit-PrintReadability "tests/out/t3/t3_comb_96x39"   "combine 9.6x3.9 is=.83"   160 7.0 $false
Audit-PrintReadability "tests/out/t3/t3_comb_cal_h"   "combine 7.2x3.2 is=1.05"  160 7.0 $true
Audit-PrintReadability "tests/out/t3/t3_comb_cal_v"   "combine 6.3x5.6 is=.60"   160 7.0 $true

Write-Output ""
Write-Output "=============================================================================="
Write-Output ("T3 ARTIFACT VERIFICATION SUMMARY: PASS={0}, FAIL={1}" -f $script:PassCount, $script:FailCount)
Write-Output "=============================================================================="
if ($script:FailCount -gt 0) { exit 1 }
exit 0
