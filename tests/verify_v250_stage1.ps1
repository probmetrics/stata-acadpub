# Quantitative PDF geometry verification for Stage 1 (AP-20)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression

function Parse-PdfRuns([string]$pdfPath) {
  $bytes = [System.IO.File]::ReadAllBytes($pdfPath)
  $lat = [System.Text.Encoding]::GetEncoding("ISO-8859-1")
  $txt = $lat.GetString($bytes)
  $mbM = [regex]::Match($txt, "/MediaBox\s*\[\s*([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s*\]")
  $mbW = [double]$mbM.Groups[3].Value - [double]$mbM.Groups[1].Value
  $mbH = [double]$mbM.Groups[4].Value - [double]$mbM.Groups[2].Value

  $cids = @()
  if ($txt -match "/Contents\s+(\d+)\s+0\s+R") { $cids += [int]$Matches[1] }
  $sb = New-Object System.Text.StringBuilder
  foreach ($cid in $cids) {
    $m = [regex]::Match($txt, "(?s)\b$cid\s+0\s+obj\s*<<(.*?)>>\s*stream\r?\n")
    if (-not $m.Success) { continue }
    $st = [int]($m.Index + $m.Length)
    $en = [int]$txt.IndexOf("endstream", $st)
    $ln = [int]($en - $st)
    while ($ln -gt 0 -and ($bytes[$st+$ln-1] -eq 10 -or $bytes[$st+$ln-1] -eq 13)) { $ln-- }
    if ($m.Groups[1].Value -match "/FlateDecode") {
      $ms = [System.IO.MemoryStream]::new($bytes, [int]($st + 2), [int]($ln - 2))
      $ds = [System.IO.Compression.DeflateStream]::new($ms, [System.IO.Compression.CompressionMode]::Decompress)
      $sr = [System.IO.StreamReader]::new($ds, $lat)
      [void]$sb.AppendLine($sr.ReadToEnd())
      $sr.Close(); $ds.Close(); $ms.Close()
    } else {
      [void]$sb.AppendLine($lat.GetString($bytes, $st, $ln))
    }
  }

  $stk = New-Object System.Collections.Generic.Stack[double[]]
  $ctm = [double[]]@(1,0,0,1,0,0)
  $tm  = [double[]]@(1,0,0,1,0,0)
  $inBT = $false; $curTf = 0.0
  $runs = New-Object System.Collections.Generic.List[object]
  $vLines = New-Object System.Collections.Generic.List[object]
  $lastM = $null

  foreach ($raw in ($sb.ToString() -split "\r?\n")) {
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
        if ([Math]::Abs($px - $lastM[0]) -lt 0.3 -and [Math]::Abs($py - $lastM[1]) -gt 40) {
          $vLines.Add([PSCustomObject]@{ X=$px; Y1=[Math]::Min($lastM[1],$py); Y2=[Math]::Max($lastM[1],$py); Len=[Math]::Abs($py-$lastM[1]) })
        }
        $lastM = @($px, $py)
      }
      continue
    }
    if ($l -eq "BT") { $inBT = $true; $tm = [double[]]@(1,0,0,1,0,0); continue }
    if ($l -eq "ET") { $inBT = $false; continue }
    if ($l -match "^/F\d+\s+([\d\.]+)\s+Tf$") { $curTf = [double]$Matches[1]; continue }
    if ($inBT -and $l -match "^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+Tm$") {
      $tm = [double[]]@([double]$Matches[1],[double]$Matches[2],[double]$Matches[3],[double]$Matches[4],[double]$Matches[5],[double]$Matches[6]); continue
    }
    if ($inBT -and ($l -match "^<([0-9A-Fa-f]+)>\s+Tj$" -or $l -match "^\((.*)\)\s+Tj$")) {
      $isHex = $l.StartsWith("<"); $rawTok = $Matches[1]
      $dec = ""
      if ($isHex) {
        $chars = New-Object System.Collections.Generic.List[char]
        for ($i = 0; $i + 3 -lt $rawTok.Length; $i += 4) { $chars.Add([char][Convert]::ToInt32($rawTok.Substring($i, 4), 16)) }
        $dec = -join $chars
      } else { $dec = $rawTok -replace "\\([()\\])", '$1' }
      $tx = $tm[4]*$ctm[0] + $tm[5]*$ctm[2] + $ctm[4]
      $ty = $tm[4]*$ctm[1] + $tm[5]*$ctm[3] + $ctm[5]
      $vxx = $tm[0]*$ctm[0] + $tm[1]*$ctm[2]; $vxy = $tm[0]*$ctm[1] + $tm[1]*$ctm[3]
      $vyx = $tm[2]*$ctm[0] + $tm[3]*$ctm[2]; $vyy = $tm[2]*$ctm[1] + $tm[3]*$ctm[3]
      $xScale = [Math]::Sqrt($vxx*$vxx + $vxy*$vxy)
      $effPt = $curTf * [Math]::Sqrt($vyx*$vyx + $vyy*$vyy)
      $wEst = if ($isHex) { ($rawTok.Length / 4.0) * $curTf * 0.98 } else { $dec.Length * $curTf * 0.52 }
      $tm[4] += $wEst * $tm[0]; $tm[5] += $wEst * $tm[1]
      if ($dec.Trim().Length -eq 0) { continue }
      $isRot = ([Math]::Abs($vxy) -gt ($xScale * 0.5))
      $runs.Add([PSCustomObject]@{ Text=$dec.Trim(); TX=[Math]::Round($tx,2); TY=[Math]::Round($ty,2); Pt=[Math]::Round($effPt,2); Rot=$isRot; W=[Math]::Round($wEst*$xScale,2) })
    }
  }

  $leftSpine = ($vLines | Where-Object { $_.X -lt ($mbW * 0.4) } | Sort-Object X | Select-Object -First 1)
  $yTick = ($runs | Where-Object { $_.Text -eq "15,000" } | Select-Object -First 1)
  $yTit  = ($runs | Where-Object { $_.Rot -and $_.TX -lt 40 } | Select-Object -First 1)
  $legY  = ($runs | Where-Object { $_.Text -match "非试点|绿色金融" } | Measure-Object -Property TY -Minimum).Minimum
  $noteY = ($runs | Where-Object { $_.Text -match "数据来源|极端边界" } | Measure-Object -Property TY -Maximum).Maximum
  return [PSCustomObject]@{
    MbW = [Math]::Round($mbW,2); MbH = [Math]::Round($mbH,2);
    SpineX = if ($null -ne $leftSpine) { [Math]::Round($leftSpine.X,2) } else { -1 };
    Tick15X = if ($null -ne $yTick) { $yTick.TX } else { -1 };
    YTitleX = if ($null -ne $yTit) { $yTit.TX } else { -1 };
    YClear  = if ($null -ne $yTick -and $null -ne $yTit) { [Math]::Round($yTick.TX - ($yTit.TX + 0.18*$yTit.Pt), 2) } else { -999 };
    LegNoteGap = if ($null -ne $legY -and $null -ne $noteY) { [Math]::Round(($legY - 1.5) - ($noteY + 5.5), 2) } else { -999 };
    RightClip = ($runs | Where-Object { (-not $_.Rot) -and ($_.TX + $_.W) -gt ($mbW + 0.5) }).Count
  }
}

$base = Parse-PdfRuns "tests/out/v25_stage1/p0_nonote.pdf"
$short = Parse-PdfRuns "tests/out/v25_stage1/p0_shortnote.pdf"
$long  = Parse-PdfRuns "tests/out/v25_stage1/p0_longnote.pdf"
$ext65 = Parse-PdfRuns "tests/out/v25_stage1/p0_extreme65.pdf"

Write-Output "=== AP-20 PDF GEOMETRY VERIFICATION ==="
foreach ($kv in @(@("p0_nonote",$base), @("p0_shortnote",$short), @("p0_longnote",$long), @("p0_extreme65",$ext65))) {
  $n = $kv[0]; $v = $kv[1]
  Write-Output ("  {0,-14} | SpineX={1,6} | YTitleX={2,5} | Tick15X={3,5} | YClear={4,5} pt | LegNoteGap={5,6} pt | RightClip={6}" -f $n, $v.SpineX, $v.YTitleX, $v.Tick15X, $v.YClear, $v.LegNoteGap, $v.RightClip)
}

$fail = 0
function Assert-Check($ok, $msg) {
  if ($ok) { Write-Output "  [PASS] $msg" }
  else     { Write-Output "  [FAIL] $msg"; $script:fail++ }
}

Assert-Check ([Math]::Abs($long.SpineX - $base.SpineX) -lt 2.0) "p0_longnote SpineX shift vs baseline < 2.0 pt (diff=$([Math]::Round([Math]::Abs($long.SpineX - $base.SpineX),2)))"
Assert-Check ($long.YClear -gt 2.0) "p0_longnote positive gap between ytitle and 15,000 ($($long.YClear) pt > 2.0 pt)"
Assert-Check ($long.LegNoteGap -ge 4.0) "p0_longnote legend-to-note vertical gap >= 4.0 pt ($($long.LegNoteGap) pt)"
Assert-Check ([Math]::Abs($short.SpineX - $base.SpineX) -lt 2.0) "p0_shortnote SpineX shift vs baseline < 2.0 pt (diff=$([Math]::Round([Math]::Abs($short.SpineX - $base.SpineX),2)))"
Assert-Check ($short.YClear -gt 2.0) "p0_shortnote positive gap between ytitle and 15,000 ($($short.YClear) pt > 2.0 pt)"
Assert-Check ($ext65.YClear -gt 2.0) "p0_extreme65 positive gap between ytitle and 15,000 ($($ext65.YClear) pt > 2.0 pt)"
Assert-Check ($long.RightClip -eq 0) "p0_longnote zero right-edge clipping ($($long.RightClip))"

if ($fail -gt 0) { exit 1 }
Write-Output "ALL AP-20 PDF GEOMETRY ASSERTIONS PASSED!"
