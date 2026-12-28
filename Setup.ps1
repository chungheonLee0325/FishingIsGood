#requires -Version 7.0
[CmdletBinding()]
param(
    [string]$UnityPath = $env:UNITY_EDITOR,
    [switch]$CheckOnly,
    [switch]$PrepareOnly,
    [switch]$NoOpen
)
$ErrorActionPreference = 'Stop'
$project = Join-Path $PSScriptRoot 'UnityProject'
$scene = Join-Path $project 'Assets\FishingV2\Scenes\FishingV2Prototype.unity'
$version = (Select-String -LiteralPath (Join-Path $project 'ProjectSettings\ProjectVersion.txt') -Pattern '^m_EditorVersion: (.+)$').Matches.Groups[1].Value.Trim()
if (!$version) { throw 'Missing Unity editor version.' }
foreach ($file in @($scene, "$scene.meta", (Join-Path $project 'Packages\manifest.json'))) {
    if (![IO.File]::Exists($file)) { throw "Missing file $file" }
}
$null = Get-Content -Raw -LiteralPath (Join-Path $project 'Packages\manifest.json') | ConvertFrom-Json
if ($PrepareOnly -and !$CheckOnly) { Write-Host "Project ready for Unity $version"; return }
if (!$UnityPath) {
    $roots = @("$env:ProgramFiles\Unity\Hub\Editor")
    $hub = "$env:APPDATA\UnityHub\secondaryInstallPath.json"
    if (Test-Path -LiteralPath $hub) {
        $custom = Get-Content -Raw -LiteralPath $hub | ConvertFrom-Json
        if ($custom -is [string]) { $roots += $custom }
    }
    foreach ($disk in [IO.DriveInfo]::GetDrives()) {
        if ($disk.DriveType -ne 'Fixed' -or !$disk.IsReady) { continue }
        $roots += Join-Path $disk.RootDirectory.FullName 'Unity'
        $roots += Join-Path $disk.RootDirectory.FullName 'Unity\Hub\Editor'
    }
    foreach ($root in $roots) {
        $file = Join-Path $root "$version\Editor\Unity.exe"
        if ([IO.File]::Exists($file)) { $UnityPath = $file; break }
    }
}
if (!$UnityPath -or ![IO.File]::Exists($UnityPath)) { throw "Install Unity $version with Unity Hub or pass -UnityPath <path to Unity.exe>." }
$editor = Get-Item -LiteralPath $UnityPath
if (!$editor.VersionInfo.ProductVersion.StartsWith($version)) { throw "Unity $version required. Found $($editor.VersionInfo.ProductVersion)." }
Write-Host "Editor $($editor.FullName)"
if ($CheckOnly) { return }
if (Test-Path -LiteralPath (Join-Path $project 'Temp\UnityLockfile')) { throw 'Close this Unity project first.' }
$log = Join-Path ([IO.Path]::GetTempPath()) "Fishing-Setup-$([guid]::NewGuid()).log"
Write-Host "Importing packages and compiling. Log: $log"
$proc = Start-Process -FilePath $editor.FullName -ArgumentList "-batchmode -nographics -quit -projectPath ""$project"" -logFile ""$log""" -PassThru -Wait -WindowStyle Hidden
if ($proc.ExitCode -ne 0 -or !(Test-Path -LiteralPath $log) -or (Select-String -LiteralPath $log -Quiet -Pattern 'error CS\d+|Scripts have compiler errors|An error occurred while resolving packages')) {
    throw "Unity import failed. Check Unity Hub activation and $log"
}
Write-Host "Unity project compiled. Scene: $scene"
if (!$NoOpen) { Start-Process -FilePath $editor.FullName -ArgumentList "-projectPath ""$project"" -openfile ""$scene""" }
