$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

Install-ChocolateyZipPackage -PackageName 'pendule-chaos' -UnzipLocation $toolsDir `
    -Url64bit       'https://github.com/glime32/pendule-chaos/releases/download/v1.1.0/pendule-chaos-1.1.0-windows-x86_64.zip' `
    -Checksum64     '9dccf05bc642b85f1b73f247dd25b1a4eb81d07adf217774e6644d491865f160' `
    -ChecksumType64 'sha256'
