# Bind a custom domain to the Hugo blog.
# Usage: scripts\set-domain.cmd blog.example.com

param(
    [Parameter(Mandatory = $true)]
    [string]$Domain
)

$ErrorActionPreference = 'Stop'

$Domain = $Domain.Trim()
if ($Domain -match '^https?://') {
    $Domain = $Domain -replace '^https?://', ''
}
$Domain = $Domain.TrimEnd('/')

if ($Domain -notmatch '^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$') {
    throw "Invalid domain: $Domain"
}

$root  = Split-Path -Parent $PSScriptRoot
$cname = Join-Path $root 'static\CNAME'
$toml  = Join-Path $root 'hugo.toml'

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# 1) static/CNAME
New-Item -ItemType Directory -Force (Split-Path $cname) | Out-Null
[System.IO.File]::WriteAllText($cname, $Domain, $utf8NoBom)

# 2) baseURL in hugo.toml
$content = [System.IO.File]::ReadAllText($toml, $utf8NoBom)
$new = $content -replace "baseURL = '[^']*'", "baseURL = 'https://$Domain/'"
[System.IO.File]::WriteAllText($toml, $new, $utf8NoBom)

Write-Host ""
Write-Host "[ok] static/CNAME  ->  $Domain" -ForegroundColor Green
Write-Host "[ok] baseURL       ->  https://$Domain/" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1) Add a CNAME record: $Domain  ->  <username>.github.io"
Write-Host "  2) git add static/CNAME hugo.toml"
Write-Host "     git commit -m 'chore: bind custom domain'"
Write-Host "     git push"
Write-Host "  3) GitHub repo -> Settings -> Pages -> Custom domain: $Domain"
Write-Host "  4) Wait for DNS check, then enable 'Enforce HTTPS'"
Write-Host ""
