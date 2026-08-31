$base = "C:\Users\clint\OneDrive\Desktop\Photography Website"
Add-Type -AssemblyName System.Drawing

function Resize-Image {
    param($srcPath, $destPath, $maxDim, $quality)
    $img = [System.Drawing.Image]::FromFile($srcPath)
    try {
        if ($img.PropertyIdList -contains 0x0112) {
            $orientation = $img.GetPropertyItem(0x0112).Value[0]
            switch ($orientation) {
                2 { $img.RotateFlip('RotateNoneFlipX') }
                3 { $img.RotateFlip('Rotate180FlipNone') }
                4 { $img.RotateFlip('Rotate180FlipX') }
                5 { $img.RotateFlip('Rotate90FlipX') }
                6 { $img.RotateFlip('Rotate90FlipNone') }
                7 { $img.RotateFlip('Rotate270FlipX') }
                8 { $img.RotateFlip('Rotate270FlipNone') }
            }
        }
        $w = $img.Width; $h = $img.Height
        $scale = [Math]::Min(1.0, $maxDim / [Math]::Max($w,$h))
        $nw = [int]($w * $scale); $nh = [int]($h * $scale)
        $bmp = New-Object System.Drawing.Bitmap $nw, $nh
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = 'HighQualityBicubic'
        $g.SmoothingMode = 'HighQuality'
        $g.DrawImage($img, 0, 0, $nw, $nh)
        $g.Dispose()
        $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
        $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
        $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, [int64]$quality)
        $bmp.Save($destPath, $codec, $ep)
        $bmp.Dispose()
    } finally {
        $img.Dispose()
    }
}

$rows = Import-Csv "$base\photos\manifest.csv" | Where-Object { $_.IsNew -eq 'True' }
$i = 0
$errors = @()
foreach ($row in $rows) {
    $i++
    $destFull = "$base\images\full\$($row.BaseName).jpg"
    $destThumb = "$base\images\thumb\$($row.BaseName).jpg"
    try {
        Resize-Image -srcPath $row.SrcPath -destPath $destFull -maxDim 2000 -quality 82
        Resize-Image -srcPath $row.SrcPath -destPath $destThumb -maxDim 500 -quality 78
    } catch {
        $errors += "$($row.BaseName): $_"
    }
}
Write-Output "Resized $i new photos. Errors: $($errors.Count)"
$errors | Select-Object -First 10
