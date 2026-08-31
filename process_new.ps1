$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"
Add-Type -AssemblyName System.Drawing

# Load existing hash -> basename map
$existingMap = @{}
Import-Csv "$base\photos\existing_hashes.csv" | ForEach-Object { $existingMap[$_.Hash] = $_.BaseName }

$categories = @('landscape','street-architecture','film','portrait','sports')

# unique new content hash -> record
$newRecords = @{}   # hash -> @{ file=...; categories=[System.Collections.Generic.HashSet[string]]; date=...; srcPath=... }
$reuseRecords = @{} # hash -> @{ basename=...; categories=[...]; date=... }  (matches existing 277 set)

function Get-ExifDate($path) {
    try {
        $img = [System.Drawing.Image]::FromFile($path)
        try {
            foreach ($tagId in @(36867, 306)) { # DateTimeOriginal, DateTime
                if ($img.PropertyIdList -contains $tagId) {
                    $raw = [System.Text.Encoding]::ASCII.GetString($img.GetPropertyItem($tagId).Value).Trim([char]0)
                    $dt = [DateTime]::ParseExact($raw, "yyyy:MM:dd HH:mm:ss", $null)
                    return $dt
                }
            }
        } finally { $img.Dispose() }
    } catch {}
    return (Get-Item $path).LastWriteTime
}

$usedNewNames = New-Object System.Collections.Generic.HashSet[string]

foreach ($cat in $categories) {
    $dir = "$base\photos\raw_categories\$cat"
    $files = Get-ChildItem $dir -File
    foreach ($f in $files) {
        $hash = (Get-FileHash -Path $f.FullName -Algorithm MD5).Hash
        $date = Get-ExifDate $f.FullName

        if ($existingMap.ContainsKey($hash)) {
            $bn = $existingMap[$hash]
            if (-not $reuseRecords.ContainsKey($hash)) {
                $reuseRecords[$hash] = [PSCustomObject]@{ BaseName = $bn; Categories = New-Object System.Collections.Generic.HashSet[string]; Date = $date }
            }
            [void]$reuseRecords[$hash].Categories.Add($cat)
        }
        elseif ($newRecords.ContainsKey($hash)) {
            [void]$newRecords[$hash].Categories.Add($cat)
        }
        else {
            $stem = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
            $candidate = $stem
            $i = 1
            while ($usedNewNames.Contains($candidate) -or $existingMap.Values -contains $candidate) {
                $candidate = "${stem}_$i"
                $i++
            }
            [void]$usedNewNames.Add($candidate)
            $catsSet = New-Object System.Collections.Generic.HashSet[string]
            [void]$catsSet.Add($cat)
            $newRecords[$hash] = [PSCustomObject]@{ BaseName = $candidate; SrcPath = $f.FullName; Categories = $catsSet; Date = $date }
        }
    }
    Write-Output "Processed category $cat ($($files.Count) files)"
}

Write-Output "New unique photos: $($newRecords.Count)"
Write-Output "Reused (already-existing) photos: $($reuseRecords.Count)"

# Save manifest
$manifest = @()
foreach ($r in $newRecords.Values) {
    $manifest += [PSCustomObject]@{
        BaseName = $r.BaseName
        Categories = ($r.Categories -join ';')
        Date = $r.Date.ToString("o")
        IsNew = $true
        SrcPath = $r.SrcPath
    }
}
foreach ($r in $reuseRecords.Values) {
    $manifest += [PSCustomObject]@{
        BaseName = $r.BaseName
        Categories = ($r.Categories -join ';')
        Date = $r.Date.ToString("o")
        IsNew = $false
        SrcPath = ""
    }
}
$manifest | Export-Csv "$base\photos\manifest.csv" -NoTypeInformation
Write-Output "Manifest saved with $($manifest.Count) total entries"
