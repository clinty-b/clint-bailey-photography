$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"

function Get-Lines($name) { Get-Content "$base\photos\${name}_files.txt" }

$landscape = Get-Lines "landscape"
$street    = Get-Lines "street"
$film      = Get-Lines "film"
$portrait  = Get-Lines "portrait"
$sports    = Get-Lines "sports"

function Slice($arr, $start, $end) { $arr[($start-1)..($end-1)] }

# ---------- LANDSCAPE groups (1-indexed ranges into landscape_files.txt) ----------
$landscapeGroups = [ordered]@{
    'Nemacolin & Laurel Highlands, PA' = (Slice $landscape 1 23)
    'El Yunque Rainforest, Puerto Rico' = (Slice $landscape 24 42)
    'Puerto Rico - Coast & Flora' = @(Slice $landscape 43 52) + @(Slice $landscape 169 177) + @($landscape[178])
    'Banff National Park' = (Slice $landscape 53 88)
    'Glacier National Park' = @(Slice $landscape 89 115) + @($landscape[177])
    'Lake Tahoe & Northern California' = (Slice $landscape 116 147)
    'Miami & Coastal Travel' = (Slice $landscape 148 152)
    'The Alps, Switzerland' = (Slice $landscape 153 164)
    'Italy - Countryside' = (Slice $landscape 165 168)
    'Quiet Moments' = (Slice $landscape 180 182)
}

# ---------- STREET & ARCHITECTURE groups ----------
$streetGroups = [ordered]@{
    'Fallingwater' = (Slice $street 1 8)
    'Old San Juan & Puerto Rico' = (Slice $street 9 17)
    'Chicago' = (Slice $street 18 41)
    'Milwaukee Art Museum' = (Slice $street 42 46)
    'String Lights & Markets' = @($street[46], $street[53])
    'Rome & Italy' = (Slice $street 48 53)
    'Bath, England' = (Slice $street 55 57)
}

# ---------- FILM groups ----------
$filmGroups = [ordered]@{
    'Fallingwater & Nemacolin' = @($film[0],$film[1],$film[2],$film[3],$film[14],$film[16],$film[17],$film[23])
    'Beach & Pier at Dusk' = (Slice $film 5 8)
    'Everyday Moments' = @($film[8],$film[9],$film[24],$film[25])
    'Puerto Rico Palms' = (Slice $film 11 12)
    'Lake Tahoe Golf Sunsets' = @($film[12],$film[13],$film[18],$film[19],$film[20],$film[21],$film[22],$film[29])
    'Banff Springs Hotel' = @($film[15])
    'Bath, England' = (Slice $film 27 29)
    'Forest Waterfall' = @($film[30])
}

# ---------- PORTRAIT groups ----------
$portraitGroups = [ordered]@{
    'Military Ceremony' = (Slice $portrait 1 22)
    'Senior Portraits' = (Slice $portrait 23 62)
}

# ---------- SPORTS groups ----------
$sportsGroups = [ordered]@{
    'Basketball' = (Slice $sports 1 47)
    "Men's Soccer" = (Slice $sports 48 83)
    "Women's Soccer" = (Slice $sports 84 102)
}

# Load categories from manifest
$manifest = Import-Csv "$base\photos\manifest.csv"
$catMap = @{}
foreach ($r in $manifest) {
    $catMap[$r.BaseName] = ($r.Categories -split ';')
}

$labels = @{
    'landscape' = 'Landscape'
    'street-architecture' = 'Street & Architecture'
    'film' = 'Film'
    'portrait' = 'Portrait'
    'sports' = 'Sports'
}

$seen = New-Object System.Collections.Generic.HashSet[string]
$finalEntries = New-Object System.Collections.Generic.List[object]

$allBlocks = @(
    @{ Cat='landscape'; Groups=$landscapeGroups },
    @{ Cat='street-architecture'; Groups=$streetGroups },
    @{ Cat='film'; Groups=$filmGroups },
    @{ Cat='portrait'; Groups=$portraitGroups },
    @{ Cat='sports'; Groups=$sportsGroups }
)

foreach ($block in $allBlocks) {
    foreach ($groupName in $block.Groups.Keys) {
        foreach ($fname in $block.Groups[$groupName]) {
            if ([string]::IsNullOrWhiteSpace($fname)) { continue }
            $base_ = [System.IO.Path]::GetFileNameWithoutExtension($fname)
            if ($seen.Contains($base_)) { continue }
            [void]$seen.Add($base_)
            $cats = $catMap[$base_]
            if (-not $cats) { $cats = @($block.Cat) }
            $finalEntries.Add([PSCustomObject]@{
                File = "$base_.jpg"
                Categories = $cats
                Group = $groupName
            })
        }
    }
}

Write-Output "Total entries placed: $($finalEntries.Count)"
Write-Output "Total unique in manifest: $($manifest.Count)"

# Sanity check: anything in manifest not placed?
$missing = $manifest | Where-Object { -not $seen.Contains($_.BaseName) }
if ($missing.Count -gt 0) {
    Write-Output "WARNING: $($missing.Count) photos not placed in any group:"
    $missing | ForEach-Object { Write-Output "  $($_.BaseName) [$($_.Categories)]" }
}

# ---------- Write photos-data.js ----------
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("/**")
$lines.Add(" * Portfolio image data.")
$lines.Add(" * Grouped by setting/subject within each category (not chronological).")
$lines.Add(" * To add a photo: drop the full-size file in images/full/ and a smaller")
$lines.Add(" * copy in images/thumb/ (same filename), then add an entry below.")
$lines.Add(" * categories: array of one or more of landscape, street-architecture, film, portrait, sports")
$lines.Add(" */")
$lines.Add("window.PORTFOLIO_PHOTOS = [")

foreach ($e in $finalEntries) {
    $catsJs = ($e.Categories | ForEach-Object { "'$_'" }) -join ', '
    $labelList = ($e.Categories | ForEach-Object { $labels[$_] }) -join ' / '
    $title = $e.Group
    $alt = "$($e.Group) - $labelList photograph"
    $alt = $alt -replace "'", "\'"
    $titleEsc = $title -replace "'", "\'"
    $lines.Add("  { file: '$($e.File)', categories: [$catsJs], title: '$titleEsc', alt: '$alt' },")
}

$lines.Add("];")
Set-Content -Path "$base\js\photos-data.js" -Value $lines -Encoding UTF8
Write-Output "Wrote $($finalEntries.Count) entries to js/photos-data.js"
