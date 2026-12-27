<#
.SYNOPSIS
    Runs the test mission (tmf_test.Stratis) on a local dedicated server.

.DESCRIPTION
    Starts a server and a headless client with the last `hemtt build`, CBA_A3 and ACRE2, then starts the game and joins.
    Log in as admin with `#login tmf`. Close the server window to stop everything.

.EXAMPLE
    .\tools\test_server.ps1
    .\tools\test_server.ps1 -Auto   # Only the automatic checks, without the game. Exit code 1 if one fails
    .\tools\test_server.ps1 -Lan    # Let others on the network join (port 2402, password tmf)
#>
param(
    [string]$ArmaDir = "F:\Games\steamapps\common\Arma 3",
    [switch]$Auto,
    [switch]$Lan,
    [int]$Port = 2402
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$workshop = Join-Path $ArmaDir "!Workshop"
$mission = "tmf_test.Stratis"
$serverExe = Join-Path $ArmaDir "arma3server_x64.exe"
$mods = @("$workshop\@CBA_A3", "$workshop\@ACRE2", "$repo\.hemttout\build")
foreach ($path in @($serverExe) + ($mods | ForEach-Object { "$_\addons" })) {
    if (-not (Test-Path $path)) { throw "Not found: $path (run hemtt build first if it is the build folder)" }
}
$modArg = "-mod=`"$($mods -join ';')`""

$link = Join-Path $ArmaDir "MPMissions\$mission"
if (Test-Path $link) { throw "Already exists, remove it first: $link" }

$profiles = Join-Path $env:TEMP "tmf_test_$(Get-Date -Format yyyyMMdd_HHmmss)"
New-Item -ItemType Directory "$profiles\hc" | Out-Null
@"
hostname = "TMF test";
password = "tmf";
passwordAdmin = "tmf";
maxPlayers = 16;
persistent = $([int][bool]$Auto);
BattlEye = 0;
verifySignatures = 0;
upnp = 0;
headlessClients[] = {"127.0.0.1"};
localClient[] = {"127.0.0.1"};
allowedHTMLLoadExtensions[] = {"htm", "html", "xml", "txt", "sqf"};
class Missions { class Test { template = "$mission"; difficulty = "Regular"; }; };
"@ | Out-File "$profiles\server.cfg" -Encoding ascii

$started = @()
$failed = $false
New-Item -ItemType Junction -Path $link -Target (Join-Path $repo $mission) | Out-Null
try {
    $arguments = "-port=$Port -config=`"$profiles\server.cfg`" -profiles=`"$profiles`" -name=server $modArg -noSound"
    if (-not $Lan) { $arguments += " -ip=127.0.0.1" }
    if ($Auto) { $arguments += " -autoInit" }
    $server = Start-Process $serverExe -WorkingDirectory $ArmaDir -PassThru -ArgumentList $arguments
    $started += $server
    Write-Host "Server started, logs in $profiles"

    # Returns the server log once it matches the pattern, or stops with an error
    function Wait-ServerLog($Pattern, $Seconds) {
        $end = (Get-Date).AddSeconds($Seconds)
        while ((Get-Date) -lt $end) {
            Start-Sleep 2
            $log = Get-ChildItem $profiles -Filter *.rpt | Select-Object -First 1
            if ($log) {
                $text = Get-Content $log.FullName -Raw
                if ($text -match $Pattern) { return $text }
            }
            if ($server.HasExited) { throw "The server stopped, see $profiles" }
        }
        throw "Timed out waiting for '$Pattern', see $profiles"
    }

    if ($Auto) {
        $text = Wait-ServerLog "TMF TEST DONE" 180
        $results = $text -split "`r?`n" | Where-Object { $_ -match "TMF TEST (PASS|FAIL|SKIP|DONE)" }
        $results | ForEach-Object { Write-Host ($_ -replace '^.*?TMF TEST ', '') }
        $failed = [bool]($results -match "TMF TEST FAIL")
    } else {
        Wait-ServerLog "Game Port" 120 | Out-Null
        $started += Start-Process $serverExe -WorkingDirectory $ArmaDir -PassThru -ArgumentList "-client -connect=127.0.0.1:$Port -password=tmf -profiles=`"$profiles\hc`" -name=hc $modArg -noSound"
        Start-Process (Join-Path $ArmaDir "arma3_x64.exe") -WorkingDirectory $ArmaDir -ArgumentList "$modArg -connect=127.0.0.1 -port=$Port -password=tmf -skipIntro -noSplash -showScriptErrors"
        Write-Host "Game started. Wait until HC1 is taken in the lobby before you start the mission."
        Write-Host "Close the server window to stop the server and the headless client."
        $server.WaitForExit()
    }
} finally {
    $started | Where-Object { -not $_.HasExited } | ForEach-Object { Stop-Process -Id $_.Id -Force -Confirm:$false }
    cmd /c rmdir "$link" # Removes the link only, not the mission
}
if ($failed) { exit 1 }
