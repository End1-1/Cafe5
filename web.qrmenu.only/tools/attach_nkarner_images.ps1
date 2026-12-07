# Match Nkarner images to Elite dishes, convert to JPEG, publish to c_qrmenu.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$imgDir = 'C:\Development\projects\cafe5\web.qrmenu.only\source\raw images\Nkarner 1080x1920px'
$mediaDir = 'C:\Development\projects\cafe5\web.qrmenu.only\site\media\qrmenu'
$mysql = 'C:\Program Files\MariaDB 10.11\bin\mysql.exe'
$dbArgs = @('--protocol=tcp','-h','127.0.0.1','-P','3306','-uroot','-proot5','picassodev','-N','-e')

New-Item -ItemType Directory -Force -Path $mediaDir | Out-Null

function Normalize([string]$s) {
    if (-not $s) { return '' }
    $s = $s.ToLowerInvariant()
    $s = $s -replace '[_\-]+', ' '
    $s = $s -replace '[/\\|(),.:*]+', ' '
    $s = $s -replace '\s+', ' '
    return $s.Trim()
}

function Convert-ToJpeg([string]$src, [string]$dst, [int]$maxW = 1080, [int]$quality = 85) {
    $img = [System.Drawing.Image]::FromFile($src)
    try {
        $w = $img.Width; $h = $img.Height
        if ($w -gt $maxW) {
            $nw = $maxW
            $nh = [int]([math]::Round($h * ($maxW / [double]$w)))
            $bmp = New-Object System.Drawing.Bitmap $nw, $nh
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.DrawImage($img, 0, 0, $nw, $nh)
            $g.Dispose()
            $img.Dispose()
            $img = $bmp
            $w = $nw; $h = $nh
        }
        $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
        $enc = [System.Drawing.Imaging.Encoder]::Quality
        $eps = New-Object System.Drawing.Imaging.EncoderParameters 1
        $eps.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter $enc, $quality
        $img.Save($dst, $codec, $eps)
        return @{ W = $w; H = $h }
    } finally {
        if ($img) { $img.Dispose() }
    }
}

function Convert-Thumb([string]$srcJpg, [string]$dst, [int]$tw = 240) {
    $img = [System.Drawing.Image]::FromFile($srcJpg)
    try {
        $nh = [math]::Max(1, [int]([math]::Round($img.Height * ($tw / [double]$img.Width))))
        $bmp = New-Object System.Drawing.Bitmap $tw, $nh
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($img, 0, 0, $tw, $nh)
        $g.Dispose()
        $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
        $enc = [System.Drawing.Imaging.Encoder]::Quality
        $eps = New-Object System.Drawing.Imaging.EncoderParameters 1
        $eps.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter $enc, ([long]80)
        $bmp.Save($dst, $codec, $eps)
        $bmp.Dispose()
    } finally {
        $img.Dispose()
    }
}

# Manual aliases: normalized image basename -> preferred dish name fragment / exact id
$manual = @{
    'ballantines վիսկի' = 'ԲԱԼԱՆԹԱՅՆՍ ՎԻՍԿԻ'
    'chivas վիսկի' = 'ՇԻՎԱԶ 12 ՎԻՍԿԻ'
    'jack daniels վիսկի խնձորի համով' = 'ՋԵԿ ԴԵՆԻԵԼՍ ԽՆՁՈՐ'
    'jack daniels վիսկի մեղրի համով' = 'ՋԵԿ ԴԵՆԻԵԼՍ ՀՈՆԵՅ'
    'jack daniels վիսկի' = 'ՋԵԿ ԴԵՆԻԵԼՍ  /50Գ./'
    'jagermeister' = 'ՋԱԳԵՐՄԵՅՍՏԵՐ'
    'moet & chandon փրփրուն գինի' = 'ՇԱՄՊԱՅՆ ՄԱՅՈՏ'
    'բակարդի' = 'ԲԱԿԱՐԴԻ'
    'բամբլ նարնջի' = 'ՆԱՐՆՋԻ ԲԱՄԲԼ'
    'բնական հյութ խնձոր' = 'ԽՆՁՈՐԻ ՖՐԵՇ'
    'բնական հյութ մուլտի' = ''  # ambiguous
    'բնական հյութ նարինջ' = 'ՆԱՐՆՋԻ ՖՐԵՇ'
    'բուրգեր' = 'ԲՈՒՐԳԵՐ ՏԱՎԱՐԻ'
    'գարեջուր կոռոնա' = 'CORONA EXTRA   0.33Լ ԱՊԱԿԵ'
    'գարեջուր հեյնիկեն' = 'ՀԵՆԻԿԵՆ'
    'գարեջուր պաուլաներ' = 'PAULANER WEISSBIER 0.33Լ ԱՊԱԿԵ'
    'գլյասե' = 'ԳԼԱՍԵ'
    'գյուղական կարտոֆիլ' = 'ԳՅՈՒՂԱԿԱՆ ԿԱՐՏՈՖԻԼ'
    'էլիտ բոքս քլաբ սենդվիչ ֆրի 2 սոոուս' = 'ԲՈՔՍ ԷԼԻՏ  /ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. 2 ՍՈՈՒՍ'
    'էսկիմո' = ''  # ask
    'էսպրեսսո' = 'ԷՍՊՐԵՍՍՈ  ՍՈՒՐՃ'
    'ընկույզի մուրաբա' = 'ԸՆԿՈՒՅԶԻ ՄՈՒՐԱԲԱ'
    'թեյ անչան' = 'ԱՆՉԱՆ ԹԵՅ'
    'թեյ դեղձի' = 'ԴԵՂՁԻ ԹԵՅ'
    'թռչնի կաթ' = ''  # ask
    'լիմոնադ գրաֆինով' = ''  # ask: which lemonade in carafe?
    'լիմոնադ հատապտղային' = 'ԼԻՄՈՆԱԴ ՀԱՏԱՊՏՂԱՅԻՆ'
    'լիմոնադ մառակույա' = 'ԼԻՄՈՆԱԴ ՄԱՌԱԿՈՒՅԱ'
    'լիմոնադ ցիտրուսային' = 'ԼԻՄՈՆԱԴ ՑԻՏՐՈՒՍԱՅԻՆ'
    'խրճիթ' = ''  # ask
    'ծխեցված պանիր' = 'ԱՊԽՏԱԾ ՊԱՆԻՐ'
    'կապուչինո' = 'ԿԱՊՈՒՉԻՆՈ'
    'կեռասի մուրաբա' = 'ԿԵՌԱՍԻ ՄՈՒՐԱԲԱ'
    'կոնյակ ararat' = 'ԱՐԱՐԱՏ  5*'
    'կոնյակ hennessy' = 'ՀԵՆՆԵՍԻ ԿՈՆՅԱԿ'
    'կոնյակ ծիրանի համով ararat' = 'ԱՐԱՐԱՏ ԿՈՆՅԱԿ ԾԻՐԱՆԻ'
    'կոնյակ սուրի համով ararat' = 'ԱՐԱՐԱՏ ԿՈՆՅԱԿ ՍՈՒՐՃԻ'
    'հոթ դոգ մեքսիկական' = 'ՄԵՔՍԻԿԱԿԱՆ ՀՈԹ ԴՈԳ'
    'հոթ դոգ պանիր եգիպտացորեն' = 'ՀՈԹ ԴՈԳ ՊԱՆՐԱՅԻՆ ՍՈՈՒՍՈՎ'
    'հոթ դոգ' = 'ՀՈԹ ԴՈԳ    S'
    'հոնի մուրաբա' = 'ՀՈՆԻ ՄՈՒՐԱԲԱ'
    'ղարս խոզի մսով' = 'ՂԱՐՍԻ ՇԱՈՒՐՄԱ ԽՈԶԻ'
    'ղարս հավի' = 'ՂԱՐՍԻ ՇԱՈՒՐՄԱ ՀԱՎՈՎ'
    'մեղրային' = ''  # ask
    'միլքշեյք ելակով' = 'ՄԻԼՔ ՇԵՅՔ  ԲԱՆԱՆ ԵԼԱԿ'
    'միլքշեյք շոկոլադ' = 'ՄԻԼՔ ՇԵՅՔ ՇՈԿՈԼԱԴԵ'
    'միկադո' = ''  # ask
    'մոխիտո ալկոհոլ' = 'ՄՈԽԻՏՈ ՈԳԵԼԻՑ'
    'մոխիտո' = 'ՄՈԽԻՏՈ ՈՉ ՈԳԵԼԻՑ'
    'մորու մուրաբա' = 'ՄՈՐՈՒ ՄՈՒՐԱԲԱ'
    'մրգային պաղպաղակ' = 'ՊԱՂՊԱՂԱԿ ՄՐԳԵՐՈՎ'
    'նագեթս 8հատ' = 'ՆԱԳԵԹՍ  / 8ՀԱՏ/'
    'շաուրմա խոզի մսով' = 'ՇԱՈՒՐՄԱ ԽՈԶԻ ՄՍՈՎ'
    'շաուրմա հավի մսով' = 'ՇԱՈՒՐՄԱ ՀԱՎԻ ՄՍՈՎ'
    'շոկոլադե պաղպաղակ' = ''  # ask: which ice cream SKU?
    'չիպս' = 'ՉԻՊՍ 0.5 ԲԱԺԻՆ'
    'պիստակ' = 'ՊԻՍՏԱԿ  /1ԲԱԺԻՆ/'
    'ջեռկի' = 'ՋԵՐԿԻ'
    'րաֆֆաելո' = 'ՌԱՖԱԵԼՈ  /1 ՀԱՏ/'
    'սալիկ ալպեն գոլդ' = 'ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/'
    'սև թեյ' = 'ՍԵՎ ԹԵՅ'
    'սնիկերս' = ''  # ask
    'վանիլային պաղպաղակ' = ''  # ask: which ice cream SKU?
    'փարիզյան' = 'ՓԱՐԻԶՅԱՆ ՍՈՒՐՃ'
    'քլաբ սենդվիչ' = 'ՔԼԱԲ ՍԵՆԴՎԻՉ'
    'օրեո' = ''  # ask
    'ֆրի' = 'ՖՐԻ ԹԱՐՄ ԿԱՐՏՈՖԻԼԻՑ'
}

# Load dishes
$dishRows = & $mysql @dbArgs @"
SELECT g.f_id, g.f_name, g.f_group, mm.f_price,
       CASE WHEN q.f_id IS NULL THEN 0 ELSE q.f_id END AS qr_id
FROM c_menu mm
JOIN c_goods g ON g.f_id=mm.f_dish
LEFT JOIN c_qrmenu q ON q.f_dish=g.f_id
WHERE mm.f_menu=7 AND mm.f_state=1
"@
$dishes = @()
foreach ($line in ($dishRows -split "`n")) {
    $line = $line.Trim()
    if (-not $line) { continue }
    $p = $line -split "`t"
    if ($p.Count -lt 5) { continue }
    $dishes += [pscustomobject]@{
        Id = [int]$p[0]
        Name = $p[1]
        Group = [int]$p[2]
        Price = [double]$p[3]
        QrId = [int]$p[4]
        Norm = Normalize $p[1]
    }
}

function Find-Dish([string]$hint) {
    if (-not $hint) { return $null }
    $n = Normalize $hint
    # exact / contains preferred
    $hit = $dishes | Where-Object { $_.Norm -eq $n } | Select-Object -First 1
    if ($hit) { return $hit }
    $hit = $dishes | Where-Object { $_.Norm -like "*$n*" -or $n -like "*$($_.Norm)*" } | Select-Object -First 1
    if ($hit) { return $hit }
    # token overlap
    $tokens = $n -split ' ' | Where-Object { $_.Length -ge 3 }
    $best = $null; $bestScore = 0
    foreach ($d in $dishes) {
        $score = 0
        foreach ($t in $tokens) {
            if ($d.Norm -like "*$t*") { $score++ }
        }
        if ($score -gt $bestScore -and $score -ge 2) {
            $bestScore = $score
            $best = $d
        }
    }
    return $best
}

$matched = @()
$ask = @()
$usedDish = @{}

$files = Get-ChildItem $imgDir -File | Where-Object { $_.Extension -match '\.(png|jpg|jpeg|webp)$' }
foreach ($f in $files) {
    $base = $f.BaseName
    $key = Normalize ($base -replace '_+$','')
    # special normalize for cheese hotdog filename
    if ($key -match 'պանիր.?եգիպտ') { $key = 'հոթ դոգ պանիր եգիպտացորեն' }

    $hint = $null
    if ($manual.ContainsKey($key)) {
        $hint = $manual[$key]
    } else {
        # try without trailing junk
        foreach ($k in $manual.Keys) {
            if ($key -like "$k*" -or $k -like "$key*") { $hint = $manual[$k]; break }
        }
    }

    if ($hint -eq '') {
        $ask += [pscustomobject]@{ File = $f.Name; Reason = 'ambiguous / unknown mapping' }
        continue
    }

    $dish = if ($hint) { Find-Dish $hint } else { Find-Dish $base }
    if (-not $dish) {
        $ask += [pscustomobject]@{ File = $f.Name; Reason = "no dish for hint='$hint'" }
        continue
    }
    if ($usedDish.ContainsKey($dish.Id)) {
        $ask += [pscustomobject]@{ File = $f.Name; Reason = "dish already used by $($usedDish[$dish.Id]) -> $($dish.Name)" }
        continue
    }

    $matched += [pscustomobject]@{ File = $f; Dish = $dish; Key = $key }
    $usedDish[$dish.Id] = $f.Name
}

Write-Host "MATCHED: $($matched.Count)  ASK: $($ask.Count)"

foreach ($m in $matched) {
    $dish = $m.Dish
    $qrId = $dish.QrId
    if ($qrId -le 0) {
        $ins = @"
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, $($dish.Id), $($dish.Group), $($dish.Price), 0, 'grid', 1);
SELECT LAST_INSERT_ID();
"@
        $qrId = [int]((& $mysql @dbArgs $ins).Trim())
        Write-Host "Published dish $($dish.Id) $($dish.Name) -> qrmenu $qrId"
    }

    $jpg = "q$qrId.jpg"
    $thumb = "q${qrId}_t.jpg"
    $jpgPath = Join-Path $mediaDir $jpg
    $thumbPath = Join-Path $mediaDir $thumb
    $size = Convert-ToJpeg $m.File.FullName $jpgPath
    Convert-Thumb $jpgPath $thumbPath

    $sql = @"
UPDATE c_qrmenu SET
  f_image_jpeg='$jpg',
  f_image_webp=NULL,
  f_image_avif=NULL,
  f_thumb_jpeg='$thumb',
  f_thumb_webp=NULL,
  f_image_w=$($size.W),
  f_image_h=$($size.H)
WHERE f_id=$qrId;
"@
    & $mysql @dbArgs $sql | Out-Null
    Write-Host "OK $($m.File.Name) -> $($dish.Name) (q=$qrId)"
}

Write-Host ""
Write-Host "==== NEED YOUR HELP (unmatched / ambiguous) ===="
$ask | Format-Table -AutoSize | Out-String | Write-Host

Write-Host "==== MATCHED SUMMARY ===="
$matched | ForEach-Object { "{0}  =>  {1}" -f $_.File.Name, $_.Dish.Name }
