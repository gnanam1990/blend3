$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot 'julia-next/engine')
try {
    cargo test --release --locked --lib
    if ($LASTEXITCODE) { throw 'Julia bridge tests failed' }
    cargo build --release --locked --lib
    if ($LASTEXITCODE) { throw 'Julia bridge build failed' }
    Copy-Item target/release/julia984_eval.dll (Join-Path $PSScriptRoot 'julia984_eval.dll') -Force
} finally { Pop-Location }
& (Join-Path $PSScriptRoot 'build-candidates.ps1') -Work $PSScriptRoot
