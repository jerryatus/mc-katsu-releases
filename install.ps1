# mc-katsu CLI installer. Based on Multica (https://github.com/multica-ai/multica).
# Install with: irm https://mc.katsu.site/install.ps1 | iex
& {
    $ErrorActionPreference = 'Stop'
    $releases = 'https://github.com/jerryatus/mc-katsu-releases/releases'
    $cpu = $env:PROCESSOR_ARCHITEW6432
    if (-not $cpu) { $cpu = $env:PROCESSOR_ARCHITECTURE }
    switch ($cpu) {
        'AMD64' { $arch = 'amd64' }
        'ARM64' { $arch = 'arm64' }
        default { throw 'Expected a 64-bit Windows installation.' }
    }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $manifest = Join-Path $tmp 'checksums.txt'
        Invoke-WebRequest -UseBasicParsing -Uri "$releases/latest/download/checksums.txt" -OutFile $manifest
        $pattern = '^([a-f0-9]{64})\s+(mc-katsu-cli-([0-9]+\.[0-9]+\.[0-9]+)-windows-' + $arch + '\.zip)$'
        $entries = @(Select-String -Path $manifest -Pattern $pattern -CaseSensitive)
        if ($entries.Count -ne 1) { throw "Missing or ambiguous archive for windows/$arch." }
        $groups = $entries[0].Matches[0].Groups
        $digest = $groups[1].Value
        $name = $groups[2].Value
        $version = $groups[3].Value
        $zip = Join-Path $tmp $name
        Invoke-WebRequest -UseBasicParsing -Uri "$releases/download/v$version/$name" -OutFile $zip
        if ((Get-FileHash -Path $zip -Algorithm SHA256).Hash -ne $digest) {
            throw 'Archive checksum mismatch.'
        }
        Expand-Archive -LiteralPath $zip -DestinationPath $tmp
        $bin = $env:MC_KATSU_BIN_DIR
        if (-not $bin) { $bin = Join-Path $env:USERPROFILE '.mc-katsu\bin' }
        New-Item -ItemType Directory -Path $bin -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $tmp 'mc-katsu.exe') -Destination $bin -Force
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        if (-not $env:MC_KATSU_BIN_DIR -and ($userPath -split ';') -notcontains $bin) {
            [Environment]::SetEnvironmentVariable('Path', "$bin;$userPath", 'User')
        }
        if (($env:Path -split ';') -notcontains $bin) { $env:Path = "$bin;$env:Path" }
        Write-Host "Installed mc-katsu $version at $bin\mc-katsu.exe"
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force
    }
}
