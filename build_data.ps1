$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"

$labels = @{
    'landscape' = 'Landscape'
    'street-architecture' = 'Street & Architecture'
    'film' = 'Film'
    'portrait' = 'Portrait'
    'sports' = 'Sports'
}

$rows = Import-Csv "$base\photos\manifest.csv"
$rows = $rows | ForEach-Object {
    $_ | Add-Member -NotePropertyName ParsedDate -NotePropertyValue ([DateTime]$_.Date) -PassThru
}
$rows = $rows | Sort-Object ParsedDate -Descending

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("/**")
$lines.Add(" * Portfolio image data.")
$lines.Add(" * Generated from photos/manifest.csv -- sorted newest to oldest by EXIF capture date.")
$lines.Add(" * To add a photo: drop the full-size file in images/full/ and a smaller")
$lines.Add(" * copy in images/thumb/ (same filename), then add an entry below.")
$lines.Add(" * categories: array of one or more of landscape, street-architecture, film, portrait, sports")
$lines.Add(" */")
$lines.Add("window.PORTFOLIO_PHOTOS = [")

foreach ($r in $rows) {
    $cats = $r.Categories -split ';'
    $catsJs = ($cats | ForEach-Object { "'$_'" }) -join ', '
    $labelList = ($cats | ForEach-Object { $labels[$_] }) -join ' / '
    $monthYear = $r.ParsedDate.ToString("MMMM yyyy")
    $title = $monthYear
    $alt = "$labelList photograph, $monthYear"
    $alt = $alt -replace "'", ""
    $file = "$($r.BaseName).jpg"
    $lines.Add("  { file: '$file', categories: [$catsJs], title: '$title', alt: '$alt' },")
}

$lines.Add("];")

Set-Content -Path "$base\js\photos-data.js" -Value $lines -Encoding UTF8
Write-Output "Wrote $($rows.Count) entries to js/photos-data.js"
