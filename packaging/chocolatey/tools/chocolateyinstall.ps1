$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

Install-ChocolateyZipPackage -PackageName 'pendule-chaos' -UnzipLocation $toolsDir `
    -Url64bit       'https://github.com/glime32/pendule-chaos/releases/download/v1.1.0/pendule-chaos-1.1.0-windows-x86_64.zip' `
    -Checksum64     '07ac95cb30598fe07ea9c6beeac40e0b81b8970e7ab087f5141b256eac7806ef' `
    -ChecksumType64 'sha256'
