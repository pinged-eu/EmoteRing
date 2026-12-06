#!/usr/bin/env pwsh
# This script installs the addon in development mode. Use -Information or -Verbose for logging.
# Usage: .\install.develop.ps1 [-wowDirectory "D:\Games\World of Warcraft"] [-linkType Junction]
# -wowDirectory: your WoW install folder (the default is only the author's path).
# -linkType: Junction (default, no administrator needed) or SymbolicLink (needs administrator).
param(
  [string]$wowDirectory = "C:\BNetGames\World of Warcraft",
  [string]$linkType="Junction" # can be SymbolicLink or Junction
)

# create method Test-IsAdmin; returns boolean
function Test-IsAdmin
{
  $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = New-Object Security.Principal.WindowsPrincipal($identity)
  return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# this directory here
if ($PSScriptRoot) {
  $myAddonDir = $PSScriptRoot
} else {
  $myAddonDir = Get-Location
}

if (!(Test-Path "$wowDirectory"))
{
  Write-Error "WoW Directory $wowDirectory does not exist!"
  exit 1
}

# junctions do not need administrator privileges
if ($linkType -eq "SymbolicLink" -and -not (Test-IsAdmin))
{
  Write-Error "You need administrator privileges to create symbolic links!"
  exit 1
}

$failed = $false
$flavors = @("_retail_", "_classic_", "_classic_era_", "_ptr_", "_classic_beta_", "_beta_", "_anniversary_", "_forever_")
foreach ($flavor in $flavors)
{
  # check if flavor directory exists
  if (!(Test-Path "$wowDirectory\$flavor"))
  {
    Write-Host "WoW Directory $wowDirectory with $flavor flavor does not exist!"
    continue
  }
  $addonDir = "$wowDirectory\$flavor\Interface\AddOns\EmoteRing"
  $existing = Get-Item $addonDir -Force -ErrorAction SilentlyContinue
  if ($existing)
  {
    # a plain folder (e.g. a release copy) would be loaded instead of this working tree
    if ($existing.LinkType -and ($existing.Target -contains $myAddonDir.ToString()))
    {
      Write-Host "EmoteRing addon link already exists in $addonDir"
    } else
    {
      Write-Warning "$addonDir exists but is not a link to $myAddonDir - remove it and run again."
      $failed = $true
    }
    continue
  }
  # create link
  Write-Verbose "Creating link of type $linkType for EmoteRing addon..."
  New-Item -ItemType $linkType -Path $addonDir -Target $myAddonDir | Out-Null
  Write-Host "Link in $flavor created successfully!"
}
if ($failed) { exit 1 }
