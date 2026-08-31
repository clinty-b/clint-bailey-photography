$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"

# ---------- LANDSCAPE: grouped by subject type ----------
$landscapeGroups = [ordered]@{
    'Mountains' = @('DSC09071','DSC08890','DSC06424','DSC06411','DSC06408','IMG_1581','DSC01336','DSC01328','DSC01322','DSC01317','DSC01315','DSC01314','IMG_9196','IMG_9188','IMG_9184','IMG_9178','IMG_9176','IMG_9168','IMG_9160','DSC01163','DSC01129','DSC01128','IMG_9088','DSC01105','DSC01070','DSC01067','DSC01040','DSC00940','DSC00906','DSC00770','DSC00760','DSC00722','DSC00657','DSC00543','DSC00530','DSC00500','DSC00494','DSC00479','DSC00476','DSC00429','DSC00131','DSC02569','DSC02563','DSC02549','DSC02539','DSC02505','DSC02449','DSC02441','DSC02321','DSC02309','DSC02247','DSC00532')
    'Lakes' = @('DSC01341','DSC01242','IMG_9360','IMG_9343','IMG_9340','IMG_9338','IMG_9332','IMG_9325','IMG_9316','IMG_9272','IMG_9261','IMG_9236','DSC00422','DSC00377','DSC00374','DSC00362','DSC00305','DSC00301','DSC00294','DSC00255','DSC00249','DSC00247','DSC00245','IMG_8786','IMG_8779','DSC00192')
    'Waterfalls' = @('DSC09060','DSC09057','DSC08967','DSC08965','DSC08958','DSC06380','DSC01278','DSC01267','DSC01247','DSC01240','DSC01228','DSC01216','IMG_9153','DSC01207','DSC01189','IMG_1461','DSC00955','DSC00145','DSC02486','IMG_5788')
    'Golf Courses' = @('IMG_5689','IMG_5680','DSC08885','DSC08884','DSC08879','IMG_4926','DSC06242','DSC06234','IMG_9192','IMG_8832','IMG_8828','IMG_8811','IMG_8805','IMG_8803','IMG_8800','IMG_8793','A92CDB63-4B5F-4BF5-8317-CF978395165D')
    'Rainforest & Jungle' = @('DSC06423','DSC06422-1','DSC06422','DSC06407','DSC06397','DSC06395','DSC06390','DSC06387','DSC06386','DSC06375')
    'Coastal & Ocean' = @('DSC06362','DSC06321','DSC06309','DSC06251','DSC06248','DSC04110','DSC04102','DSC04101','IMG_6843','DSC00642','DSC00641')
    'Flowers & Macro' = @('DSC09067','DSC09056','DSC09051','DSC08938','DSC08931','DSC06254','DSC06254-1','DSC06253-1','DSC06253','DSC01179','DSC00441','DSC00199','DSC04000','IMG_5382','IMG_5383','IMG_5389','DSC00731','DSC00724','DSC00698')
    'Sunset & Dusk' = @('DSC08816','DSC08812-1','IMG_4774','DSC06306','DSC06297','IMG_1602','DSC00458','IMG_8954','IMG_8849','IMG_8846','IMG_8842','IMG_8842-1','IMG_8816','DSC01992','IMG_5769','DSC01782','DSC00559','DSC00545','IMG_4090')
    'Forests & Trees' = @('IMG_8940','DSC00196')
    'Wildlife' = @('DSC01058','DSC02479')
    'Bridges' = @('DSC08901','DSC08891','DSC00081','DSC00088')
    'Night Lights' = @('DSC00193')
}

# ---------- STREET & ARCHITECTURE: grouped by subject type ----------
$streetGroups = [ordered]@{
    'Modern Architecture' = @('DSC09024','DSC09024-1','DSC09011','DSC09006','DSC09003','DSC08993','DSC08989','DSC08981','DSC00063','DSC00024','DSC09994','DSC00004','DSC09974','DSC09964','DSC09945','DSC09943','DSC09926','DSC09866','DSC09836','DSC09829','DSC09817','DSC09599','DSC09597','DSC09589','DSC09399','DSC09359','DSC09325','DSC09296','DSC09288')
    'Colorful Streets' = @('DSC06442','DSC06441','DSC06439','DSC06437','DSC06435','DSC06434','DSC06429','DSC06425','DSC06237')
    'City Landmarks' = @('DSC09922','DSC09885','DSC09623','DSC09618','DSC01771')
    'Street Scenes' = @('DSC09484','DSC09480','DSC01557','DSC01511','DSC01439','IMG_5723')
    'Historic Architecture' = @('DSC01320','DSC01205','IMG_5726','IMG_5724')
    'Night Lights' = @('IMG_6588','IMG_6947')
    'Bridges' = @('DSC00081','DSC00088')
}

# ---------- FILM: grouped by subject type ----------
$filmGroups = [ordered]@{
    'Mountains' = @('DSC09071','DSC08890')
    'Flowers & Macro' = @('DSC09051','DSC00441','DSC00199')
    'Modern Architecture' = @('DSC09024-1')
    'Sunset & Dusk' = @('DSC08816-1','DSC08812')
    'Candid & People' = @('DSC08801','DSC08796','IMG_1960','IMG_1796','DSC02393')
    'Coastal & Ocean' = @('DSC06321','DSC06309')
    'Golf Courses' = @('IMG_9945','IMG_9828','IMG_8836','IMG_8832','IMG_8828','A92CDB63-4B5F-4BF5-8317-CF978395165D')
    'Historic Architecture' = @('IMG_9220','IMG_5726','IMG_5724')
    'Waterfalls' = @('DSC01189','IMG_5788')
    'Forests & Trees' = @('DSC00196')
    'Street Scenes' = @('DSC09480','IMG_5723')
    'Night Lights' = @('IMG_6588','IMG_6947')
}

# ---------- PORTRAIT groups (already type-based, unchanged) ----------
$portrait = Get-Content "$base\photos\portrait_files.txt"
function Slice($arr, $start, $end) { $arr[($start-1)..($end-1)] }
$portraitGroups = [ordered]@{
    'Military Ceremony' = (Slice $portrait 1 22)
    'Senior Portraits' = (Slice $portrait 23 62)
}

# ---------- SPORTS groups (already type-based, unchanged) ----------
$sports = Get-Content "$base\photos\sports_files.txt"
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

$missing = $manifest | Where-Object { -not $seen.Contains($_.BaseName) }
if ($missing.Count -gt 0) {
    Write-Output "WARNING: $($missing.Count) photos not placed in any group:"
    $missing | ForEach-Object { Write-Output "  $($_.BaseName) [$($_.Categories)]" }
}

# ---------- Write photos-data.js ----------
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("/**")
$lines.Add(" * Portfolio image data.")
$lines.Add(" * Grouped by subject/type within each category (no location names).")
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
