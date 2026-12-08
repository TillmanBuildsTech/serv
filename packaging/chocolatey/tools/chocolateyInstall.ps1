$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

# serv ships a single static serv.exe per architecture (no 32-bit build).
# Pick the release asset + pinned SHA256 for the host architecture.
$arch = $env:PROCESSOR_ARCHITECTURE
switch ($arch) {
  'ARM64' {
    $url      = 'https://github.com/TillmanBuildsTech/serv/releases/download/v0.3.1/serv-windows-arm64.zip'
    $checksum = 'e84bd634c58aed664c2af64e58047244303c56dd5f212d443cdb39b4ed25ed26'
  }
  default {
    # AMD64 (and any 32-bit x86 host, which will run the amd64 binary)
    $url      = 'https://github.com/TillmanBuildsTech/serv/releases/download/v0.3.1/serv-windows-amd64.zip'
    $checksum = 'bcbf896ac6b1f0b9b12cff0ef6ea77da13479dc0af27d7376289c04846f859da'
  }
}

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  unzipLocation = $toolsDir
  url           = $url
  checksum      = $checksum
  checksumType  = 'sha256'
  softwareName  = 'serv*'
}

Install-ChocolateyZipPackage @packageArgs

# Install-ChocolateyZipPackage drops serv.exe into $toolsDir; Chocolatey
# auto-creates a shim (serv on PATH) for it on package install.
