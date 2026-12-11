$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

# serv ships a single static serv.exe per architecture (no 32-bit build).
# Pick the release asset + pinned SHA256 for the host architecture.
$arch = $env:PROCESSOR_ARCHITECTURE
switch ($arch) {
  'ARM64' {
    $url      = 'https://github.com/TillmanBuildsTech/serv/releases/download/v0.4.0/serv-windows-arm64.zip'
    $checksum = '394d45d30522c5daeccce265df32de91beddafa29080f7997b54bdc90e41ed15'
  }
  default {
    # AMD64 (and any 32-bit x86 host, which will run the amd64 binary)
    $url      = 'https://github.com/TillmanBuildsTech/serv/releases/download/v0.4.0/serv-windows-amd64.zip'
    $checksum = '872af238d94c44c7bcddc1b1c36c5d3e31cde2627895de3a9d64639ef92e75b2'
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
