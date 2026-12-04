Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

$specs = @(
  @{ Source = 'assets\casa-jardin.png'; Destination = 'assets\casa-jardin-unificada.png'; X = 0; Y = 50; Width = 1011; Height = 569 },
  @{ Source = 'assets\parcela-lago.png'; Destination = 'assets\parcela-lago-unificada.png'; X = 50; Y = 0; Width = 1820; Height = 1024 },
  @{ Source = 'assets\casa-horizonte.png'; Destination = 'assets\casa-horizonte-unificada.png'; X = 0; Y = 0; Width = 800; Height = 450 }
)

foreach ($spec in $specs) {
  $sourcePath = (Resolve-Path $spec.Source).Path
  $source = [System.Drawing.Bitmap]::FromFile($sourcePath)
  $preview = [System.Drawing.Bitmap]::new(320, 180, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $graphics = [System.Drawing.Graphics]::FromImage($preview)
  $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

  $color = [System.Drawing.Imaging.ColorMatrix]::new()
  $color.Matrix00 = 1.06
  $color.Matrix11 = 1.03
  $color.Matrix22 = 0.94
  $color.Matrix40 = 0.012
  $color.Matrix41 = 0.006
  $color.Matrix42 = -0.004
  $attributes = [System.Drawing.Imaging.ImageAttributes]::new()
  $attributes.SetColorMatrix($color)
  $destinationRect = [System.Drawing.Rectangle]::new(0, 0, 320, 180)
  $sourceRect = [System.Drawing.Rectangle]::new($spec.X, $spec.Y, $spec.Width, $spec.Height)
  $graphics.DrawImage($source, $destinationRect, [single]$spec.X, [single]$spec.Y, [single]$spec.Width, [single]$spec.Height, [System.Drawing.GraphicsUnit]::Pixel, $attributes)

  $final = [System.Drawing.Bitmap]::new(1280, 720, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $finalGraphics = [System.Drawing.Graphics]::FromImage($final)
  $finalGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
  $finalGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
  $finalGraphics.DrawImage($preview, [System.Drawing.Rectangle]::new(0, 0, 1280, 720))
  $final.Save((Join-Path (Get-Location) $spec.Destination), [System.Drawing.Imaging.ImageFormat]::Png)

  $finalGraphics.Dispose()
  $final.Dispose()
  $graphics.Dispose()
  $preview.Dispose()
  $attributes.Dispose()
  $source.Dispose()
}
