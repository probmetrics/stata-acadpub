# verify_v250_stage2.ps1 — Exact PDF stream verification for Stage 2 (AP-22..AP-27, AP-32..AP-34)
param(
    [string]$OutDir = "D:\GitHub\stata-acadpub\tests\out\v25_stage2"
)
$ErrorActionPreference = 'Stop'

function Get-PdfStreamAnalysis {
    param([string]$PdfPath)
    $bytes = [System.IO.File]::ReadAllBytes($PdfPath)
    $lat = [System.Text.Encoding]::GetEncoding('ISO-8859-1')
    $txt = $lat.GetString($bytes)

    # Page MediaBox
    $pageW = 0.0; $pageH = 0.0
    if ($txt -match '/MediaBox\s*\[\s*([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s+([\d\.\-]+)\s*\]') {
        $pageW = [double]$Matches[3] - [double]$Matches[1]
        $pageH = [double]$Matches[4] - [double]$Matches[2]
    }

    # Font object map: /F# -> BaseFont (handles nested Type0 dicts and DescendantFonts)
    $fontObjMap = @{}
    foreach ($m in [regex]::Matches($txt, '(?s)\b(\d+)\s+0\s+obj\b(.*?)\bendobj\b')) {
        $oid = [int]$m.Groups[1].Value
        $body = $m.Groups[2].Value
        if ($body -match '/Type\s*/Font\b' -and $body -match '/BaseFont\s*/([^\s/<>\[\]()]+)') {
            $bf = $Matches[1]
            if ($bf -match '^[A-Z]{6}\+(.+)$') { $bf = $Matches[1] }
            $fontObjMap[$oid] = $bf
        }
    }
    $fAlias = @{}
    foreach ($m in [regex]::Matches($txt, '(?s)/Font\s*<<(.*?)>>')) {
        foreach ($fm in [regex]::Matches($m.Groups[1].Value, '/(F\d+)\s+(\d+)\s+0\s+R')) {
            $oid = [int]$fm.Groups[2].Value
            if ($fontObjMap.ContainsKey($oid)) { $fAlias[$fm.Groups[1].Value] = $fontObjMap[$oid] }
        }
    }

    # Decompress content stream
    $cids = @()
    if ($txt -match '/Contents\s+(\d+)\s+0\s+R') { $cids += [int]$Matches[1] }
    elseif ($txt -match '(?s)/Contents\s*\[([^\]]+)\]') {
        foreach ($m in [regex]::Matches($Matches[1], '(\d+)\s+0\s+R')) { $cids += [int]$m.Groups[1].Value }
    }
    $sb = New-Object System.Text.StringBuilder
    foreach ($cid in $cids) {
        $m = [regex]::Match($txt, "(?s)\b$cid\s+0\s+obj\s*<<(.*?)>>\s*stream\r?\n")
        if (-not $m.Success) { continue }
        $dict = $m.Groups[1].Value
        $st = [int]($m.Index + $m.Length)
        $en = [int]$txt.IndexOf('endstream', $st)
        if ($en -lt 0) { continue }
        $ln = [int]($en - $st)
        while ($ln -gt 0 -and ($bytes[$st+$ln-1] -eq 10 -or $bytes[$st+$ln-1] -eq 13)) { $ln-- }
        if ($dict -match '/FlateDecode') {
            $ms = [System.IO.MemoryStream]::new($bytes, [int]($st + 2), [int]($ln - 2))
            $ds = [System.IO.Compression.DeflateStream]::new($ms, [System.IO.Compression.CompressionMode]::Decompress)
            $sr = [System.IO.StreamReader]::new($ds, $lat)
            [void]$sb.AppendLine($sr.ReadToEnd())
            $sr.Close(); $ds.Close(); $ms.Close()
        } else {
            [void]$sb.AppendLine($lat.GetString($bytes, $st, $ln))
        }
    }

    # Parse spans & vertical spine lines
    $stk = New-Object System.Collections.Generic.Stack[double[]]
    $ctm = [double[]]@(1.0,0.0,0.0,1.0,0.0,0.0)
    $tm  = [double[]]@(1.0,0.0,0.0,1.0,0.0,0.0)
    $inBT = $false; $tf = 0.0; $curF = ""
    $spans = @()
    $vlines = @()
    $lastMx = $null; $lastMy = $null

    foreach ($raw in ($sb.ToString() -split '\r?\n')) {
        $l = $raw.Trim(); if ($l.Length -eq 0) { continue }
        if ($l -eq 'q') { $stk.Push([double[]]$ctm.Clone()); continue }
        if ($l -eq 'Q') { if ($stk.Count -gt 0) { $ctm = $stk.Pop() }; continue }
        if ($l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+cm$') {
            $a=[double]$Matches[1]; $b=[double]$Matches[2]; $c=[double]$Matches[3]; $dd=[double]$Matches[4]; $e=[double]$Matches[5]; $f=[double]$Matches[6]
            $ctm = [double[]]@(($a*$ctm[0]+$b*$ctm[2]),($a*$ctm[1]+$b*$ctm[3]),($c*$ctm[0]+$dd*$ctm[2]),($c*$ctm[1]+$dd*$ctm[3]),($e*$ctm[0]+$f*$ctm[2]+$ctm[4]),($e*$ctm[1]+$f*$ctm[3]+$ctm[5]))
            continue
        }
        if ($l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+m$') {
            $mx = [double]$Matches[1]; $my = [double]$Matches[2]
            $lastMx = $mx*$ctm[0] + $my*$ctm[2] + $ctm[4]
            $lastMy = $mx*$ctm[1] + $my*$ctm[3] + $ctm[5]
            continue
        }
        if ($l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+l$' -and $null -ne $lastMx) {
            $lx = [double]$Matches[1]; $ly = [double]$Matches[2]
            $px = $lx*$ctm[0] + $ly*$ctm[2] + $ctm[4]
            $py = $lx*$ctm[1] + $ly*$ctm[3] + $ctm[5]
            if ([Math]::Abs($px - $lastMx) -lt 0.3 -and [Math]::Abs($py - $lastMy) -gt 40.0) {
                $vlines += [PSCustomObject]@{ X = [Math]::Round($px, 2); Len = [Math]::Round([Math]::Abs($py - $lastMy), 2) }
            }
            $lastMx = $px; $lastMy = $py
            continue
        }
        if ($l -eq 'BT') { $inBT = $true; $tm = [double[]]@(1.0,0.0,0.0,1.0,0.0,0.0); continue }
        if ($l -eq 'ET') { $inBT = $false; continue }
        if ($l -match '^/(F\d+)\s+([\d\.]+)\s+Tf$') { $curF = $Matches[1]; $tf = [double]$Matches[2]; continue }
        if ($inBT -and $l -match '^([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+([\d\.\-eE]+)\s+Tm$') {
            $tm = [double[]]@([double]$Matches[1],[double]$Matches[2],[double]$Matches[3],[double]$Matches[4],[double]$Matches[5],[double]$Matches[6])
            continue
        }
        $dec = $null
        if ($inBT -and $l -match '^<([0-9A-Fa-f]+)>\s+Tj$') {
            $hx = $Matches[1]
            $chars = New-Object System.Text.StringBuilder
            for ($i = 0; $i + 3 -lt $hx.Length; $i += 4) {
                [void]$chars.Append([char][Convert]::ToInt32($hx.Substring($i, 4), 16))
            }
            $dec = $chars.ToString()
        } elseif ($inBT -and $l -match '^\((.*)\)\s+Tj$') {
            $dec = $Matches[1] -replace '\\\(', '(' -replace '\\\)', ')' -replace '\\\\', '\'
        }
        if ($null -ne $dec -and $dec.Trim().Length -gt 0 -and $tf -gt 0) {
            $bf = if ($fAlias.ContainsKey($curF)) { $fAlias[$curF] } else { $curF }
            $vx = $tm[0]*$ctm[0] + $tm[1]*$ctm[2]
            $vy = $tm[0]*$ctm[1] + $tm[1]*$ctm[3]
            $vyx = $tm[2]*$ctm[0] + $tm[3]*$ctm[2]
            $vyy = $tm[2]*$ctm[1] + $tm[3]*$ctm[3]
            $pt = $tf * [Math]::Sqrt($vyx*$vyx + $vyy*$vyy)
            $px = $tm[4]*$ctm[0] + $tm[5]*$ctm[2] + $ctm[4]
            $py = $tm[4]*$ctm[1] + $tm[5]*$ctm[3] + $ctm[5]
            $isVert = ([Math]::Abs($vy) -gt [Math]::Abs($vx) * 2.0)
            $nCjk = ([regex]::Matches($dec, '[\u4E00-\u9FFF\u3000-\u303F\uFF00-\uFFEF]')).Count
            $wEst = ($nCjk * 1.0 + ($dec.Length - $nCjk) * 0.50) * $pt
            $spans += [PSCustomObject]@{
                Font = $bf; Pt = [Math]::Round($pt, 3); X = [Math]::Round($px, 2); Y = [Math]::Round($py, 2)
                XEnd = [Math]::Round($px + ($(if ($isVert) { 0.0 } else { $wEst })), 2)
                IsVert = $isVert; Text = $dec; HasCjk = ($nCjk -gt 0)
            }
            if ($isVert) { $tm[5] += ($wEst / [Math]::Max(1e-6, [Math]::Sqrt($ctm[0]*$ctm[0]+$ctm[1]*$ctm[1]))) }
            else { $tm[4] += ($wEst / [Math]::Max(1e-6, [Math]::Sqrt($ctm[0]*$ctm[0]+$ctm[1]*$ctm[1]))) }
        }
    }

    return [PSCustomObject]@{
        PageW = [Math]::Round($pageW, 2); PageH = [Math]::Round($pageH, 2)
        Spans = $spans; VLines = $vlines
    }
}

$nPass = 0; $nFail = 0
function Check-Cond {
    param([bool]$Cond, [string]$Msg)
    if ($Cond) { $script:nPass++; Write-Host "  [PASS] $Msg" -ForegroundColor Green }
    else       { $script:nFail++; Write-Host "  [FAIL] $Msg" -ForegroundColor Red }
}

Write-Host "=== Stage 2 PDF Stream Quantitative Audit ===" -ForegroundColor Cyan

# 1. AP-24: s1b & s5b width bloat & DengXian elimination
foreach ($pair in @(
    @{ Name="s1b"; T="s2_ap24_s1b_titles.pdf"; L="s2_ap24_s1b_labels.pdf" },
    @{ Name="s5b"; T="s2_ap24_s5b_titles.pdf"; L="s2_ap24_s5b_labels.pdf" }
)) {
    $ptPath = Join-Path $OutDir $pair.T
    $plPath = Join-Path $OutDir $pair.L
    if ((Test-Path $ptPath) -and (Test-Path $plPath)) {
        $at = Get-PdfStreamAnalysis $ptPath
        $al = Get-PdfStreamAnalysis $plPath
        $st = ($at.VLines | Sort-Object X | Select-Object -First 1).X
        $sl = ($al.VLines | Sort-Object X | Select-Object -First 1).X
        $dx = [Math]::Round($sl - $st, 2)
        $pct = [Math]::Round(100.0 * $dx / $at.PageW, 2)
        $dengT = @($at.Spans | Where-Object { $_.Font -match 'DengXian' -and $_.HasCjk }).Count
        $dengL = @($al.Spans | Where-Object { $_.Font -match 'DengXian' -and $_.HasCjk }).Count
        Write-Host ("  [MEASURE] AP-24 {0}: SpineX titles={1}pt -> labels={2}pt (shift={3:+0.00;-0.00;0.00}pt / {4:+0.00;-0.00;0.00}% of {5}pt); CJK DengXian spans: {6} -> {7}" -f $pair.Name, $st, $sl, $dx, $pct, $at.PageW, $dengT, $dengL)
        Check-Cond ($dengT -gt 0 -and $dengL -eq 0) "AP-24 $($pair.Name): fontscope(labels) eliminated all CJK DengXian spans ($dengT -> $dengL)"
        Check-Cond ($sl -lt 175.0 -and [Math]::Abs($dx) -lt 2.0) "AP-24/CJK-axis $($pair.Name): dead left whitespace reclaimed (SpineX=${sl}pt < 175pt, titles vs labels shift=${dx}pt)"
    }
}

# 2. AP-25: En-dash U+2013 font inspection in Times New Roman vs Georgia PDFs
foreach ($fn in @("s2_ap25_endash.pdf", "s2_ap25_georgia.pdf")) {
    $fp = Join-Path $OutDir $fn
    if (Test-Path $fp) {
        $an = Get-PdfStreamAnalysis $fp
        $enSpans = @($an.Spans | Where-Object { $_.Text.Contains([char]0x2013) })
        $emSpans = @($an.Spans | Where-Object { $_.Text.Contains([char]0x2014) })
        $enFonts = ($enSpans | Select-Object -ExpandProperty Font -Unique) -join ", "
        $emFonts = ($emSpans | Select-Object -ExpandProperty Font -Unique) -join ", "
        Write-Host ("  [MEASURE] AP-25 {0}: en-dash(U+2013) count={1} fonts=[{2}] | em-dash(U+2014) count={3} fonts=[{4}]" -f $fn, $enSpans.Count, $enFonts, $emSpans.Count, $emFonts)
        if ($fn -eq "s2_ap25_endash.pdf") {
            Check-Cond ($enSpans.Count -ge 4 -and ($enFonts -notmatch 'SimSun')) "AP-25: en-dash (U+2013) is no longer rendered in SimSun (fonts=[$enFonts])"
            Check-Cond ($emSpans.Count -ge 1 -and ($emFonts -match 'SimSun')) "AP-25: Chinese em-dash (U+2014) stays in SimSun (fonts=[$emFonts])"
        } else {
            Check-Cond ($enSpans.Count -ge 3 -and ($enFonts -match 'Georgia')) "AP-25: Georgia control renders en-dash directly in embedded Georgia (fonts=[$enFonts])"
        }
    }
}

# 3. AP-26: Narrow plotregion legend right-edge clipping & CJK axis SpineX check
$nrPath = Join-Path $OutDir "s2_ap26_narrow_leg.pdf"
if (Test-Path $nrPath) {
    $an = Get-PdfStreamAnalysis $nrPath
    $clipped = @($an.Spans | Where-Object { -not $_.IsVert -and $_.XEnd -gt ($an.PageW + 1.0) })
    $nrSpine = ($an.VLines | Sort-Object X | Select-Object -First 1).X
    Write-Host ("  [MEASURE] AP-26 narrow_leg: PageW={0}pt, SpineX={1}pt, MaxXEnd={2}pt, RightClipCount={3}" -f $an.PageW, $nrSpine, (($an.Spans | Measure-Object -Property XEnd -Maximum).Maximum), $clipped.Count)
    Check-Cond ($clipped.Count -eq 0) "AP-26: narrow plotregion 3-item ultra-long legend has ZERO right-edge clipping"
    Check-Cond ($nrSpine -lt 175.0) "AP-26/CJK-axis: narrow_leg dead left whitespace reclaimed (SpineX=${nrSpine}pt < 175pt vs pre-fix 246.8pt)"
}

# 4. AP-34 + AP-20: s2_ap34_longnote.pdf YClear, LegNoteGap, and body min font >= 7.0pt @ 160mm
$lnPath = Join-Path $OutDir "s2_ap34_longnote.pdf"
if (Test-Path $lnPath) {
    $an = Get-PdfStreamAnalysis $lnPath
    $scale = (160.0 / 25.4) / ($an.PageW / 72.0)
    $bodySpans = @($an.Spans | Where-Object { $_.Text.Trim() -ne "2" })
    $minBodyPt = ($bodySpans | Measure-Object -Property Pt -Minimum).Minimum
    $minBodyScaled = [Math]::Round($minBodyPt * $scale, 2)
    $yTitle = $an.Spans | Where-Object { $_.IsVert -and $_.Text -match '生产率' } | Select-Object -First 1
    $tick15k = $an.Spans | Where-Object { -not $_.IsVert -and $_.Text -match '15,000' } | Select-Object -First 1
    $yClear = if ($yTitle -and $tick15k) { [Math]::Round($tick15k.X - $yTitle.X, 2) } else { -99 }
    $legSpan = $an.Spans | Where-Object { -not $_.IsVert -and $_.Text -match '国产样本组' } | Select-Object -First 1
    $noteSpan = $an.Spans | Where-Object { -not $_.IsVert -and $_.Text -match '数据来源' } | Select-Object -First 1
    $legNoteGap = if ($legSpan -and $noteSpan) { [Math]::Round(($legSpan.Y - $noteSpan.Y) - $noteSpan.Pt, 2) } else { -99 }
    Write-Host ("  [MEASURE] AP-34+AP-20 longnote: MinBodyPt={0}pt (@160mm={1}pt), YClear={2}pt, LegNoteGap={3}pt" -f $minBodyPt, $minBodyScaled, $yClear, $legNoteGap)
    Check-Cond ($minBodyScaled -ge 7.0) "AP-34: longnote body min font (note small_body 3.19) >= 7.0pt @ 160mm ($minBodyScaled pt)"
    Check-Cond ($yClear -gt 2.0 -and $legNoteGap -ge 4.0) "AP-20+AP-34: longnote YClear=$yClear pt > 2 and LegNoteGap=$legNoteGap pt >= 4"
}

Write-Host "=== Stage 2 PDF Audit Summary: PASS=$nPass  FAIL=$nFail ===" -ForegroundColor Cyan
if ($nFail -gt 0) { exit 1 }
