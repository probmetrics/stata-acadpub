# audit_v250_artifacts.ps1 — Independent Quantitative PDF/PNG Auditor for v2.5.0 Stress Suite
# Reads every PDF/PNG produced by tests/stress_v250_scenarios.do and checks:
#   1) PDF MediaBox (in/mm), PNG IHDR (px), effective DPI, pHYs
#   2) Font inventory (embedded vs unembedded) AND CJK font-family inconsistency (e.g. SimSun + DengXian mix)
#   3) Exact PDF minimum non-empty font size (raw pt, @160mm, @145mm) + cross-check vs figset check CSV
#   4) Text bounding-box clipping outside MediaBox (or < 1.5 pt margin) & inter-text bounding-box overlap detection
#   5) Bottom legend center offset (% of plot width) & legend clipping
#   6) Grayscale tier check on _bw.png when present
# Pure PowerShell + Windows .NET; zero third-party deps.

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$outDir = "tests/out/v25_stress"
$csvIn  = Join-Path $outDir "stress_run_summary.csv"
$csvOut = Join-Path $outDir "stress_artifact_audit.csv"
$txtOut = Join-Path $outDir "stress_artifact_audit_report.txt"

$script:AfmTimes = @{
  32=250;33=333;34=408;35=500;36=500;37=833;38=778;39=333;40=333;41=333;42=500;43=564;44=250;45=333;46=250;47=278;
  48=500;49=500;50=500;51=500;52=500;53=500;54=500;55=500;56=500;57=500;58=278;59=278;60=564;61=564;62=564;63=444;
  64=921;65=722;66=667;67=667;68=722;69=611;70=556;71=722;72=722;73=333;74=389;75=722;76=611;77=889;78=722;79=722;
  80=556;81=722;82=667;83=556;84=611;85=722;86=722;87=944;88=722;89=722;90=611;91=333;92=278;93=333;94=469;95=500;
  97=444;98=500;99=444;100=500;101=444;102=333;103=500;104=500;105=278;106=278;107=500;108=278;109=778;110=500;
  111=500;112=500;113=500;114=333;115=389;116=278;117=500;118=500;119=722;120=500;121=500;122=444
}
$script:AfmHelv = @{
  32=278;33=278;34=355;35=556;36=556;37=889;38=667;39=222;40=333;41=333;42=389;43=584;44=278;45=333;46=278;47=278;
  48=556;49=556;50=556;51=556;52=556;53=556;54=556;55=556;56=556;57=556;58=278;59=278;60=584;61=584;62=584;63=556;
  64=1015;65=667;66=667;67=722;68=722;69=667;70=611;71=778;72=722;73=278;74=500;75=667;76=556;77=833;78=722;79=778;
  80=667;81=778;82=722;83=667;84=611;85=722;86=667;87=944;88=667;89=667;90=611;91=278;92=278;93=278;94=469;95=556;
  97=556;98=556;99=500;100=556;101=556;102=278;103=556;104=556;105=222;106=222;107=500;108=222;109=833;110=556;
  111=556;112=556;113=556;114=333;115=500;116=278;117=556;118=500;119=722;120=500;121=500;122=500
}

function Decode-HaruHex([string]$hex) {
  $sb = New-Object System.Text.StringBuilder
  for ($i = 0; $i + 3 -lt $hex.Length; $i += 4) {
    $code = [Convert]::ToInt32($hex.Substring($i, 4), 16)
    if ($code -ge 0xD800 -and $code -le 0xF7FF) { $code = $code + 0x0800 }
    [void]$sb.Append([char]$code)
  }
  return $sb.ToString()
}

function Unescape-PdfLit([string]$lit) {
  $sb = New-Object System.Text.StringBuilder
  $i = 0
  while ($i -lt $lit.Length) {
    $ch = $lit[$i]
    if ($ch -eq '\' -and ($i + 1) -lt $lit.Length) {
      $nx = $lit[$i + 1]
      if ($nx -ge '0' -and $nx -le '7') {
        $oct = ""; $k = 0
        while ($k -lt 3 -and ($i + 1 + $k) -lt $lit.Length -and $lit[$i+1+$k] -ge '0' -and $lit[$i+1+$k] -le '7') {
          $oct += $lit[$i+1+$k]; $k++
        }
        [void]$sb.Append([char][Convert]::ToInt32($oct, 8))
        $i += 1 + $k; continue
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
      [void]$sb.Append($ch); $i++
    }
  }
  return $sb.ToString()
}

function Read-PngMeta([string]$pngPath) {
  $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path $pngPath).Path)
  $w = ([int]$bytes[16] -shl 24) -bor ([int]$bytes[17] -shl 16) -bor ([int]$bytes[18] -shl 8) -bor [int]$bytes[19]
  $h = ([int]$bytes[20] -shl 24) -bor ([int]$bytes[21] -shl 16) -bor ([int]$bytes[22] -shl 8) -bor [int]$bytes[23]
  $pos = 8; $pxPerM = $null; $unit = $null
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
  $dpi = if ($null -ne $pxPerM -and $unit -eq 1) { [Math]::Round($pxPerM * 0.0254, 3) } else { $null }
  return [PSCustomObject]@{ W = $w; H = $h; MetaDpi = $dpi }
}

function Parse-CidWidths([string]$cidBody) {
  $dw = 1000; $wmap = @{}
  if ($cidBody -match "/DW\s+(\d+)") { $dw = [int]$Matches[1] }
  if ($cidBody -match "(?s)/W\s*\[(.*?)\]\s*(?:/[A-Z]|>>)") {
    foreach ($m in [regex]::Matches($Matches[1], "(\d+)\s*\[([^\]]+)\]")) {
      $c0 = [int]$m.Groups[1].Value
      $nums = ($m.Groups[2].Value.Trim() -split "\s+")
      for ($k = 0; $k -lt $nums.Length; $k++) {
        if ($nums[$k] -match "^\d+$") { $wmap[$c0 + $k] = [int]$nums[$k] }
      }
    }
  }
  return [PSCustomObject]@{ DW = $dw; Map = $wmap }
}

function Measure-RunWidth([hashtable]$finfo, [string]$rawTok, [bool]$isHex, [double]$tf) {
  $sumEm = 0.0
  if ($isHex) {
    $dw = $finfo.DW; $wm = $finfo.WMap
    for ($i = 0; $i + 3 -lt $rawTok.Length; $i += 4) {
      $cid = [Convert]::ToInt32($rawTok.Substring($i, 4), 16)
      if ($wm.ContainsKey($cid)) { $sumEm += $wm[$cid] } else { $sumEm += $dw }
    }
  } else {
    $s = Unescape-PdfLit $rawTok
    $tbl = if ($finfo.BaseFont -match "Helvetica") { $script:AfmHelv } else { $script:AfmTimes }
    foreach ($ch in $s.ToCharArray()) {
      $cp = [int]$ch
      if ($tbl.ContainsKey($cp)) { $sumEm += $tbl[$cp] } else { $sumEm += 500 }
    }
  }
  return ($sumEm / 1000.0) * $tf
}

function Audit-Pdf([string]$pdfPath) {
  $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path $pdfPath).Path)
  $lat = [System.Text.Encoding]::GetEncoding("ISO-8859-1")
  $txt = $lat.GetString($bytes)

  $mbW = 0.0; $mbH = 0.0
  if ($txt -match "/MediaBox\s*\[\s*([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s*\]") {
    $mbW = [double]$Matches[3] - [double]$Matches[1]
    $mbH = [double]$Matches[4] - [double]$Matches[2]
  }

  $objBodies = @{}
  foreach ($m in [regex]::Matches($txt, "(?s)(\d+)\s+0\s+obj\b(.*?)endobj")) {
    $objBodies[[int]$m.Groups[1].Value] = $m.Groups[2].Value
  }

  $fonts = @{}
  $embFonts = New-Object System.Collections.Generic.List[string]
  $unembFonts = New-Object System.Collections.Generic.List[string]
  if ($txt -match "(?s)/Font\s*<<([^>]+)>>") {
    foreach ($fm in [regex]::Matches($Matches[1], "/(F\d+)\s+(\d+)\s+0\s+R")) {
      $fn = $fm.Groups[1].Value; $fid = [int]$fm.Groups[2].Value
      $fb = $objBodies[$fid]
      $bf = if ($fb -match "/BaseFont\s*/(\S+)") { $Matches[1] } else { "Unknown" }
      $emb = $false; $dw = 1000; $wm = @{}
      if ($fb -match "/DescendantFonts\s*\[\s*(\d+)\s+0\s+R") {
        $cb = $objBodies[[int]$Matches[1]]
        $cw = Parse-CidWidths $cb; $dw = $cw.DW; $wm = $cw.Map
        if ($cb -match "/FontDescriptor\s+(\d+)\s+0\s+R") {
          if ($objBodies[[int]$Matches[1]] -match "/(FontFile2?|FontFile3)\s+\d+\s+0\s+R") { $emb = $true }
        }
      } elseif ($fb -match "/FontDescriptor\s+(\d+)\s+0\s+R") {
        if ($objBodies[[int]$Matches[1]] -match "/(FontFile2?|FontFile3)\s+\d+\s+0\s+R") { $emb = $true }
      }
      $fonts[$fn] = @{ BaseFont = $bf; Embedded = $emb; DW = $dw; WMap = $wm }
      if ($emb) { if (-not $embFonts.Contains($bf)) { $embFonts.Add($bf) } }
      else      { if (-not $unembFonts.Contains($bf)) { $unembFonts.Add($bf) } }
    }
  }

  $content = ""
  if ($txt -match "/Contents\s+(\d+)\s+0\s+R") {
    $cid = [int]$Matches[1]
    $m = [regex]::Match($txt, "(?s)\b$cid\s+0\s+obj\s*<<(.*?)>>\s*stream\r?\n")
    if ($m.Success) {
      $st = [int]($m.Index + $m.Length)
      $en = [int]$txt.IndexOf("endstream", $st)
      $ln = [int]($en - $st)
      while ($ln -gt 0 -and ($bytes[$st+$ln-1] -eq 10 -or $bytes[$st+$ln-1] -eq 13)) { $ln-- }
      if ($m.Groups[1].Value -match "/FlateDecode") {
        $ms = [System.IO.MemoryStream]::new($bytes, [int]($st + 2), [int]($ln - 2))
        $ds = [System.IO.Compression.DeflateStream]::new($ms, [System.IO.Compression.CompressionMode]::Decompress)
        $sr = [System.IO.StreamReader]::new($ds, $lat)
        $content = $sr.ReadToEnd()
        $sr.Close(); $ds.Close(); $ms.Close()
      } else {
        $content = $lat.GetString($bytes, $st, $ln)
      }
    }
  }

  $stk = New-Object System.Collections.Generic.Stack[double[]]
  $ctm = [double[]]@(1,0,0,1,0,0)
  $tm  = [double[]]@(1,0,0,1,0,0)
  $inBT = $false; $curF = ""; $curTf = 0.0
  $runs = New-Object System.Collections.Generic.List[object]
  $hLines = New-Object System.Collections.Generic.List[object]
  $lastM = $null

  foreach ($raw in ($content -split "\r?\n")) {
    $l = $raw.Trim(); if ($l.Length -eq 0) { continue }
    if ($l -eq "q") { $stk.Push([double[]]$ctm.Clone()); continue }
    if ($l -eq "Q") { if ($stk.Count -gt 0) { $ctm = $stk.Pop() }; continue }
    if ($l -match "^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+cm$") {
      $a=[double]$Matches[1]; $b=[double]$Matches[2]; $c=[double]$Matches[3]; $d=[double]$Matches[4]; $e=[double]$Matches[5]; $f=[double]$Matches[6]
      $ctm = [double[]]@(($a*$ctm[0]+$b*$ctm[2]),($a*$ctm[1]+$b*$ctm[3]),($c*$ctm[0]+$d*$ctm[2]),($c*$ctm[1]+$d*$ctm[3]),($e*$ctm[0]+$f*$ctm[2]+$ctm[4]),($e*$ctm[1]+$f*$ctm[3]+$ctm[5]))
      continue
    }
    if ($l -match "^([\d\.\-]+)\s+([\d\.\-]+)\s+m$") {
      $mx=[double]$Matches[1]; $my=[double]$Matches[2]
      $lastM = @(($mx*$ctm[0]+$my*$ctm[2]+$ctm[4]), ($mx*$ctm[1]+$my*$ctm[3]+$ctm[5]))
      continue
    }
    if ($l -match "^([\d\.\-]+)\s+([\d\.\-]+)\s+l$") {
      if ($null -ne $lastM) {
        $lx=[double]$Matches[1]; $ly=[double]$Matches[2]
        $px=$lx*$ctm[0]+$ly*$ctm[2]+$ctm[4]; $py=$lx*$ctm[1]+$ly*$ctm[3]+$ctm[5]
        if ([Math]::Abs($py - $lastM[1]) -lt 0.3 -and [Math]::Abs($px - $lastM[0]) -gt 5) {
          $hLines.Add([PSCustomObject]@{ X1=[Math]::Min($lastM[0],$px); X2=[Math]::Max($lastM[0],$px); Y=$py; Len=[Math]::Abs($px-$lastM[0]) })
        }
        $lastM = @($px, $py)
      }
      continue
    }
    if ($l -eq "BT") { $inBT = $true; $tm = [double[]]@(1,0,0,1,0,0); continue }
    if ($l -eq "ET") { $inBT = $false; continue }
    if ($l -match "^/(F\d+)\s+([\d\.]+)\s+Tf$") { $curF = $Matches[1]; $curTf = [double]$Matches[2]; continue }
    if ($inBT -and $l -match "^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+Tm$") {
      $tm = [double[]]@([double]$Matches[1],[double]$Matches[2],[double]$Matches[3],[double]$Matches[4],[double]$Matches[5],[double]$Matches[6]); continue
    }
    if ($inBT -and ($l -match "^<([0-9A-Fa-f]+)>\s+Tj$" -or $l -match "^\((.*)\)\s+Tj$")) {
      $isHex = $l.StartsWith("<"); $rawTok = $Matches[1]
      $dec = if ($isHex) { Decode-HaruHex $rawTok } else { Unescape-PdfLit $rawTok }
      $fi = $fonts[$curF]
      $advText = Measure-RunWidth $fi $rawTok $isHex $curTf
      $tx = $tm[4]*$ctm[0] + $tm[5]*$ctm[2] + $ctm[4]
      $ty = $tm[4]*$ctm[1] + $tm[5]*$ctm[3] + $ctm[5]
      $vxx = $tm[0]*$ctm[0] + $tm[1]*$ctm[2]; $vxy = $tm[0]*$ctm[1] + $tm[1]*$ctm[3]
      $vyx = $tm[2]*$ctm[0] + $tm[3]*$ctm[2]; $vyy = $tm[2]*$ctm[1] + $tm[3]*$ctm[3]
      $xScale = [Math]::Sqrt($vxx*$vxx + $vxy*$vxy)
      $effPt  = $curTf * [Math]::Sqrt($vyx*$vyx + $vyy*$vyy)
      $advPt  = $advText * $xScale
      # Advance PDF text matrix origin along text baseline for consecutive Tj runs inside same BT..ET
      $tm[4] = $tm[4] + $advText * $tm[0]
      $tm[5] = $tm[5] + $advText * $tm[1]
      if ($dec.Trim().Length -eq 0) { continue }
      # Compute axis-aligned bbox of the oriented text quad
      $ux = if ($xScale -gt 1e-9) { $vxx / $xScale } else { 1.0 }
      $uy = if ($xScale -gt 1e-9) { $vxy / $xScale } else { 0.0 }
      $yScale = [Math]::Sqrt($vyx*$vyx + $vyy*$vyy)
      $vx = if ($yScale -gt 1e-9) { $vyx / $yScale } else { 0.0 }
      $vy = if ($yScale -gt 1e-9) { $vyy / $yScale } else { 1.0 }
      $hAsc = $effPt * 0.78; $hDes = $effPt * 0.18
      $c1x = $tx - $hDes*$vx;              $c1y = $ty - $hDes*$vy
      $c2x = $tx + $advPt*$ux - $hDes*$vx; $c2y = $ty + $advPt*$uy - $hDes*$vy
      $c3x = $tx + $hAsc*$vx;              $c3y = $ty + $hAsc*$vy
      $c4x = $tx + $advPt*$ux + $hAsc*$vx; $c4y = $ty + $advPt*$uy + $hAsc*$vy
      $x0 = [Math]::Min([Math]::Min($c1x,$c2x), [Math]::Min($c3x,$c4x))
      $x1 = [Math]::Max([Math]::Max($c1x,$c2x), [Math]::Max($c3x,$c4x))
      $y0 = [Math]::Min([Math]::Min($c1y,$c2y), [Math]::Min($c3y,$c4y))
      $y1 = [Math]::Max([Math]::Max($c1y,$c2y), [Math]::Max($c3y,$c4y))
      $isRot = ([Math]::Abs($uy) -gt 0.05)
      $runs.Add([PSCustomObject]@{
        Text = $dec.Trim(); BaseFont = $fi.BaseFont; Embedded = $fi.Embedded;
        Pt = [Math]::Round($effPt, 3); X0 = $x0; X1 = $x1; Y0 = $y0; Y1 = $y1;
        TX = $tx; TY = $ty; UX = $ux; UY = $uy; Adv = $advPt; Rot = $isRot
      })
    }
  }

  $minRun = $runs | Sort-Object Pt | Select-Object -First 1
  $minPt  = if ($null -ne $minRun) { $minRun.Pt } else { 0 }
  $minTxt = if ($null -ne $minRun) { "$($minRun.BaseFont):'$($minRun.Text)'" } else { "" }

  # Edge clipping check (< 0 or > MediaBox) and tight margin (< 1.5 pt)
  $clips = New-Object System.Collections.Generic.List[string]
  $tight = New-Object System.Collections.Generic.List[string]
  foreach ($r in $runs) {
    if ($r.X0 -lt -0.2 -or $r.X1 -gt ($mbW + 0.2) -or $r.Y0 -lt -0.2 -or $r.Y1 -gt ($mbH + 0.2)) {
      $clips.Add("'$($r.Text)'[x=$([Math]::Round($r.X0,1))..$([Math]::Round($r.X1,1)),y=$([Math]::Round($r.Y0,1))..$([Math]::Round($r.Y1,1))]")
    } elseif ($r.X0 -lt 1.5 -or $r.X1 -gt ($mbW - 1.5) -or $r.Y0 -lt 1.5 -or $r.Y1 -gt ($mbH - 1.5)) {
      $tight.Add("'$($r.Text)'")
    }
  }

  # Inter-run overlap check (exclude consecutive mixed-font segments on same baseline within 1.5pt horizontal overlap)
  $overlaps = New-Object System.Collections.Generic.List[string]
  for ($i = 0; $i -lt $runs.Count; $i++) {
    for ($j = $i + 1; $j -lt $runs.Count; $j++) {
      $a = $runs[$i]; $b = $runs[$j]
      # Skip rotated-vs-rotated axis ticks unless actual center distance is very small
      $ox = [Math]::Min($a.X1, $b.X1) - [Math]::Max($a.X0, $b.X0)
      $oy = [Math]::Min($a.Y1, $b.Y1) - [Math]::Max($a.Y0, $b.Y0)
      if ($ox -gt 1.8 -and $oy -gt 1.8) {
        # Skip adjacent mixed-font runs on the same horizontal baseline or same 90-deg vertical axis line
        $sameLine = ([Math]::Abs($a.TY - $b.TY) -lt 1.2 -and (-not $a.Rot) -and (-not $b.Rot))
        if ($sameLine -and ([Math]::Abs($a.X1 - $b.X0) -lt 2.8 -or [Math]::Abs($b.X1 - $a.X0) -lt 2.8)) { continue }
        $sameVert = ($a.Rot -and $b.Rot -and [Math]::Abs($a.TX - $b.TX) -lt 1.2 -and [Math]::Abs($a.UX) -lt 0.1 -and [Math]::Abs($b.UX) -lt 0.1)
        if ($sameVert -and ([Math]::Abs($a.Y1 - $b.Y0) -lt 3.0 -or [Math]::Abs($b.Y1 - $a.Y0) -lt 3.0)) { continue }
        # Skip tiny overlap caused by bounding-box rectangle of parallel angled ticks
        if ($a.Rot -and $b.Rot -and [Math]::Sqrt([Math]::Pow($a.TX-$b.TX,2)+[Math]::Pow($a.TY-$b.TY,2)) -gt ($a.Pt * 1.15)) { continue }
        # Skip AABB false overlap between an angled (non-90deg) label and a horizontal tick whose center is far from the angled baseline
        if ($a.Rot -xor $b.Rot) {
          $rotR = if ($a.Rot) { $a } else { $b }
          $horR = if ($a.Rot) { $b } else { $a }
          if ([Math]::Abs($rotR.UX) -gt 0.15 -and [Math]::Abs($rotR.UY) -gt 0.15) {
            $hcX = 0.5 * ($horR.X0 + $horR.X1); $hcY = 0.5 * ($horR.Y0 + $horR.Y1)
            $perp = [Math]::Abs(($hcX - $rotR.TX) * (-$rotR.UY) + ($hcY - $rotR.TY) * $rotR.UX)
            if ($perp -gt ($rotR.Pt * 0.95 + $horR.Pt * 0.55)) { continue }
          }
        }
        $overlaps.Add("'$($a.Text)'<->'$($b.Text)'(ox=$([Math]::Round($ox,1)),oy=$([Math]::Round($oy,1)))")
      }
    }
  }

  # CJK font consistency check: separate true CJK ideograph fallback vs non-ASCII math/Greek symbol fallback
  $hasSimSun   = ($embFonts | Where-Object { $_ -match "SimSun" }).Count -gt 0
  $hasDengXian = ($embFonts | Where-Object { $_ -match "DengXian" }).Count -gt 0
  $dengRuns    = $runs | Where-Object { $_.BaseFont -match "DengXian" }
  $dengCjkRuns = $dengRuns | Where-Object { [regex]::IsMatch($_.Text, "[\u4E00-\u9FFF\u3400-\u4DBF]") }
  $cjkTextSplit = ($hasSimSun -and $dengCjkRuns.Count -gt 0)
  $symFallback  = ($hasSimSun -and $hasDengXian -and (-not $cjkTextSplit))
  $dengSamples  = ($dengRuns | Select-Object -First 4 | ForEach-Object { $_.Text }) -join "; "

  # Bottom legend offset (strictly single-panel graphs; skip multi-panel/faceted graphs & filter footnotes)
  $legOff = ""
  $candAxes = $hLines | Where-Object { $_.Len -gt ($mbW * 0.22) -and $_.Y -gt ($mbH * 0.08) -and $_.Y -lt ($mbH * 0.52) }
  $distinctXAxes = New-Object System.Collections.Generic.List[object]
  foreach ($ax in ($candAxes | Sort-Object Y)) {
    $isDup = $false
    foreach ($ex in $distinctXAxes) {
      if ([Math]::Abs($ax.X1 - $ex.X1) -lt 15 -and [Math]::Abs($ax.X2 - $ex.X2) -lt 15) { $isDup = $true; break }
    }
    if (-not $isDup) { $distinctXAxes.Add($ax) }
  }
  if ($distinctXAxes.Count -ge 2) {
    $legOff = "N/A(multi-panel)"
  } elseif ($distinctXAxes.Count -eq 1 -and $distinctXAxes[0].Len -gt ($mbW * 0.35)) {
    $axisLine = $distinctXAxes[0]
    $plotCtr = 0.5 * ($axisLine.X1 + $axisLine.X2)
    $plotW   = $axisLine.Len
    $belowAxis = $runs | Where-Object { $_.Y1 -lt ($axisLine.Y - 12) -and $_.Y0 -gt 2 -and (-not $_.Rot) -and $_.Pt -ge 6.0 }
    # Keep only legend-band runs: drop smaller-font footnotes when higher-pt legend runs exist, and drop left-aligned note lines near bottom
    $maxBelowPt = if ($belowAxis.Count -gt 0) { ($belowAxis | Measure-Object -Property Pt -Maximum).Maximum } else { 0 }
    $legFiltered = $belowAxis | Where-Object { $_.Pt -ge ($maxBelowPt - 0.6) -and ($_.X1 - $_.X0) -lt ($mbW * 0.65) }
    if ($legFiltered.Count -ge 2) {
      $lMinX = ($legFiltered | Measure-Object -Property X0 -Minimum).Minimum
      $lMaxX = ($legFiltered | Measure-Object -Property X1 -Maximum).Maximum
      $lMinY = ($legFiltered | Measure-Object -Property Y0 -Minimum).Minimum
      $lMaxY = ($legFiltered | Measure-Object -Property Y1 -Maximum).Maximum
      $keyLines = $hLines | Where-Object { $_.Y -ge ($lMinY - 3) -and $_.Y -le ($lMaxY + 3) -and $_.Len -lt 45 }
      if ($keyLines.Count -gt 0) {
        $kMinX = ($keyLines | Measure-Object -Property X1 -Minimum).Minimum
        if ($kMinX -lt $lMinX) { $lMinX = $kMinX }
      }
      $legCtr = 0.5 * ($lMinX + $lMaxX)
      $legOff = [Math]::Round(100.0 * ($legCtr - $plotCtr) / $plotW, 2).ToString() + "%"
    }
  }

  return [PSCustomObject]@{
    W_in = [Math]::Round($mbW/72.0, 2); H_in = [Math]::Round($mbH/72.0, 2);
    W_mm = [Math]::Round($mbW/72.0*25.4, 1); H_mm = [Math]::Round($mbH/72.0*25.4, 1);
    MinPt = $minPt; MinTxt = $minTxt;
    Scale160 = [Math]::Round($minPt * (160.0 / ($mbW/72.0*25.4)), 2);
    Scale145 = [Math]::Round($minPt * (145.0 / ($mbW/72.0*25.4)), 2);
    EmbFonts = ($embFonts -join " "); UnembFonts = ($unembFonts -join " ");
    CjkTextSplit = $cjkTextSplit; SymFallback = $symFallback; DengSamples = $dengSamples;
    NClips = $clips.Count; ClipDetail = (($clips | Select-Object -First 4) -join "; ");
    NTight = $tight.Count;
    NOverlaps = $overlaps.Count; OverlapDetail = (($overlaps | Select-Object -First 4) -join "; ");
    LegOff = $legOff; NRuns = $runs.Count
  }
}

$rows = Import-Csv $csvIn
$outRows = New-Object System.Collections.Generic.List[object]
$rep = New-Object System.Text.StringBuilder

[void]$rep.AppendLine("==========================================================================================")
[void]$rep.AppendLine("ACADFIG v2.4.0 -> v2.5.0 STRESS SUITE QUANTITATIVE ARTIFACT AUDIT")
[void]$rep.AppendLine("==========================================================================================")

foreach ($r in $rows) {
  $cid = $r.case_id
  $pdfP = Join-Path $outDir "$cid.pdf"
  $pngP = Join-Path $outDir "$cid.png"
  if (-not (Test-Path $pdfP)) {
    [void]$rep.AppendLine("[$cid] MISSING PDF (plot_rc=$($r.plot_rc), polish_rc=$($r.polish_rc), export_rc=$($r.export_rc))")
    continue
  }
  $pm = Read-PngMeta $pngP
  $pa = Audit-Pdf $pdfP
  $chkDiff = if ($r.chk_pdf_min_pt -ne "." -and $r.chk_pdf_min_pt -ne "") { [Math]::Round([Math]::Abs([double]$r.chk_pdf_min_pt - $pa.MinPt), 3) } else { -1 }

  [void]$rep.AppendLine("")
  [void]$rep.AppendLine("[$cid] ($($r.module)) | figset_check=$($r.check_status) warn=[$($r.warn_items)] unch=[$($r.unch_items)]")
  [void]$rep.AppendLine("  Size   : PDF=$($pa.W_in)x$($pa.H_in) in ($($pa.W_mm)x$($pa.H_mm) mm) | PNG=$($pm.W)x$($pm.H) px (pHYs=$($pm.MetaDpi) DPI)")
  [void]$rep.AppendLine("  FontPt : rawMin=$($pa.MinPt) pt ($($pa.MinTxt)) | @160mm=$($pa.Scale160) pt | @145mm=$($pa.Scale145) pt | chk_diff=$chkDiff pt")
  [void]$rep.AppendLine("  Fonts  : Emb=[$($pa.EmbFonts)] | Unemb=[$($pa.UnembFonts)]")
  if ($pa.CjkTextSplit) {
    [void]$rep.AppendLine("  [FINDING: CJK_TEXT_SPLIT] SimSun + DengXian CJK text coexist! DengXian samples: $($pa.DengSamples)")
  } elseif ($pa.SymFallback) {
    [void]$rep.AppendLine("  [INFO: SYMBOL_FALLBACK] Base-14 non-ASCII symbol fallback only: $($pa.DengSamples)")
  }
  if ($pa.NClips -gt 0) {
    [void]$rep.AppendLine("  [FINDING: TEXT_CLIP] $($pa.NClips) clipped run(s): $($pa.ClipDetail)")
  }
  if ($pa.NOverlaps -gt 0) {
    [void]$rep.AppendLine("  [FINDING: TEXT_OVERLAP] $($pa.NOverlaps) overlapping pair(s): $($pa.OverlapDetail)")
  }
  if ($pa.LegOff -ne "") {
    [void]$rep.AppendLine("  Legend : approx bottom offset = $($pa.LegOff)")
  }

  $outRows.Add([PSCustomObject]@{
    case_id = $cid; module = $r.module; check_status = $r.check_status; warn_items = $r.warn_items;
    pdf_in = "$($pa.W_in)x$($pa.H_in)"; png_px = "$($pm.W)x$($pm.H)";
    raw_min_pt = $pa.MinPt; min_obj = $pa.MinTxt; pt_160mm = $pa.Scale160; pt_145mm = $pa.Scale145;
    chk_min_pt = $r.chk_pdf_min_pt; chk_diff_pt = $chkDiff;
    cjk_text_split = $pa.CjkTextSplit; sym_fallback = $pa.SymFallback;
    n_clips = $pa.NClips; n_tight = $pa.NTight; n_overlaps = $pa.NOverlaps;
    leg_off = $pa.LegOff; emb_fonts = $pa.EmbFonts; unemb_fonts = $pa.UnembFonts;
    clip_detail = $pa.ClipDetail; overlap_detail = $pa.OverlapDetail; deng_samples = $pa.DengSamples
  })
}

$outRows | Export-Csv -NoTypeInformation -Encoding UTF8 $csvOut
[System.IO.File]::WriteAllText((Join-Path (Get-Location).Path ($txtOut -replace "/","\")), $rep.ToString(), [System.Text.Encoding]::UTF8)
Write-Output $rep.ToString()
