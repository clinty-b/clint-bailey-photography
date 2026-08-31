param(
    [string]$ListFile,
    [string]$Prefix
)
$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"
Add-Type -AssemblyName System.Drawing

$names = Get-Content $ListFile
$files = $names | ForEach-Object { Get-Item "$base\images\thumb\$_" -ErrorAction SilentlyContinue } | Where-Object { $_ -ne $null }

$cell = 170
$labelH = 22
$cols = 8
$rows = 6
$perSheet = $cols * $rows
$font = New-Object System.Drawing.Font("Consolas", 9)
$brush = [System.Drawing.Brushes]::White

$sheetIndex = 0
for ($start = 0; $start -lt $files.Count; $start += $perSheet) {
    $sheetIndex++
    $batch = $files[$start..[Math]::Min($start + $perSheet - 1, $files.Count - 1)]
    $sheetW = $cols * $cell
    $sheetH = $rows * ($cell + $labelH)
    $sheet = New-Object System.Drawing.Bitmap $sheetW, $sheetH
    $g = [System.Drawing.Graphics]::FromImage($sheet)
    $g.Clear([System.Drawing.Color]::FromArgb(20,20,20))
    $g.InterpolationMode = 'HighQualityBicubic'

    for ($i = 0; $i -lt $batch.Count; $i++) {
        $col = $i % $cols
        $row = [Math]::Floor($i / $cols)
        $x = $col * $cell
        $y = $row * ($cell + $labelH)

        $img = [System.Drawing.Image]::FromFile($batch[$i].FullName)
        $side = [Math]::Min($img.Width, $img.Height)
        $srcX = [Math]::Floor(($img.Width - $side) / 2)
        $srcY = [Math]::Floor(($img.Height - $side) / 2)
        $srcRect = New-Object System.Drawing.Rectangle $srcX,$srcY,$side,$side
        $g.DrawImage($img, (New-Object System.Drawing.Rectangle $x,$y,$cell,($cell-2)), $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        $img.Dispose()

        $label = [System.IO.Path]::GetFileNameWithoutExtension($batch[$i].Name)
        $g.DrawString($label, $font, $brush, [float]$x, [float]($y + $cell - 2))
    }
    $g.Dispose()
    $sheet.Save("$base\photos\sheets\${Prefix}_$sheetIndex.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $sheet.Dispose()
}
Write-Output "Built $sheetIndex sheets for $Prefix ($($files.Count) images)"
