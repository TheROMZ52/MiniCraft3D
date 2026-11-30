$ErrorActionPreference = "Stop"
$repository = "TheROMZ52/MiniCraft3D"
$targetDirectory = $PSScriptRoot
$textureDirectory = Join-Path $PSScriptRoot "textures"
$assets = @(
    @{ Name = "MiniCraft3D.exe"; Target = (Join-Path $targetDirectory "MiniCraft3D.exe"); MinimumSize = 20000 },
    @{ Name = "glfw3.dll"; Target = (Join-Path $targetDirectory "glfw3.dll"); MinimumSize = 10000 },
    @{ Name = "glew32.dll"; Target = (Join-Path $targetDirectory "glew32.dll"); MinimumSize = 10000 },
    @{ Name = "libstdc++-6.dll"; Target = (Join-Path $targetDirectory "libstdc++-6.dll"); MinimumSize = 10000 },
    @{ Name = "libgcc_s_seh-1.dll"; Target = (Join-Path $targetDirectory "libgcc_s_seh-1.dll"); MinimumSize = 10000 },
    @{ Name = "libwinpthread-1.dll"; Target = (Join-Path $targetDirectory "libwinpthread-1.dll"); MinimumSize = 10000 },
    @{ Name = "atlas.ppm"; Target = (Join-Path $textureDirectory "atlas.ppm"); MinimumSize = 1000 }
)
$staged = @()
$backups = @()

try {
    Write-Host "Checking the latest MiniCraft3D release..."
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repository/releases/latest" -Headers @{ "User-Agent" = "MiniCraft3D-Updater" }
    $releaseAssets = @{}
    foreach ($asset in $release.assets) { $releaseAssets[$asset.name] = $asset }

    foreach ($item in $assets) {
        if (-not $releaseAssets.ContainsKey($item.Name)) {
            throw "The latest release is missing required asset: $($item.Name)"
        }
    }

    New-Item -ItemType Directory -Path $textureDirectory -Force | Out-Null
    Write-Host "Downloading $($release.tag_name)..."

    foreach ($item in $assets) {
        $temp = "$($item.Target).update"
        Invoke-WebRequest -Uri $releaseAssets[$item.Name].browser_download_url -OutFile $temp -Headers @{ "User-Agent" = "MiniCraft3D-Updater" }
        if (-not (Test-Path $temp) -or (Get-Item $temp).Length -lt $item.MinimumSize) {
            throw "Downloaded asset is missing or too small: $($item.Name)"
        }
        $staged += @{ Temp = $temp; Target = $item.Target }
    }

    foreach ($item in $staged) {
        if (Test-Path $item.Target) {
            $backup = "$($item.Target).backup"
            Copy-Item $item.Target $backup -Force
            $backups += @{ Backup = $backup; Target = $item.Target }
        }
    }

    foreach ($item in $staged) {
        Move-Item $item.Temp $item.Target -Force
    }

    Write-Host "Updated to $($release.tag_name)."
    Write-Host "Runtime DLLs were installed beside the executable."
    Write-Host "Your worlds and settings were left untouched."
    Write-Host "Previous files are backed up with the .backup extension."
}
catch {
    foreach ($item in $staged) {
        if (Test-Path $item.Temp) { Remove-Item $item.Temp -Force }
    }
    foreach ($item in $backups) {
        if (Test-Path $item.Backup) { Copy-Item $item.Backup $item.Target -Force }
    }
    Write-Error $_
    exit 1
}
