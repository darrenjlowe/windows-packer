param(
    [string]$DriverPath = "A:\drivers"
)

$ErrorActionPreference = "Stop"

if (Test-Path $DriverPath) {
    Write-Host "Installing drivers from $DriverPath" -ForegroundColor Green
    
    $driverFiles = Get-ChildItem -Path $DriverPath -Recurse -Include *.inf
    
    foreach ($driver in $driverFiles) {
        Write-Host "Installing driver: $($driver.Name)" -ForegroundColor Yellow
        pnputil /add-driver $driver.FullName /install
    }
    
    Write-Host "Driver installation complete" -ForegroundColor Green
} else {
    Write-Host "Driver path not found: $DriverPath - skipping driver installation" -ForegroundColor Yellow
}
