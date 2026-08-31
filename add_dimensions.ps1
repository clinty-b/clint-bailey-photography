$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"

$dims = @{}
Get-Content "$base\photos\dimensions.txt" | ForEach-Object {
    if ($_ -match '^(.+)=(\d+)x(\d+)$') {
        $dims[$matches[1]] = @{ w = $matches[2]; h = $matches[3] }
    }
}

$lines = Get-Content "$base\js\photos-data.js"
$outLines = New-Object System.Collections.Generic.List[string]
$patched = 0
$missed = 0

foreach ($line in $lines) {
    if ($line -match "file: '([^']+)'") {
        $fname = $matches[1]
        if ($dims.ContainsKey($fname)) {
            $w = $dims[$fname].w
            $h = $dims[$fname].h
            $newLine = $line -replace "(file: '[^']+',)", "`$1 w: $w, h: $h,"
            $outLines.Add($newLine)
            $patched++
        } else {
            $outLines.Add($line)
            $missed++
        }
    } else {
        $outLines.Add($line)
    }
}

Set-Content -Path "$base\js\photos-data.js" -Value $outLines -Encoding UTF8
Write-Output "Patched: $patched, Missed: $missed"
