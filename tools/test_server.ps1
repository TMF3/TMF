<#
.SYNOPSIS
    Runs the test mission (tmf_test.Stratis) on a local dedicated server.

.DESCRIPTION
    Starts a server and a headless client with the last `hemtt build`, CBA_A3 and ACRE2, then starts the game and joins.
    Slots are given automatically: the first player is the NATO commander.
    Log in as admin with `#login tmf`. Close the server window to stop everything.

.EXAMPLE
    .\tools\test_server.ps1
    .\tools\test_server.ps1 -Players 2   # Adds TestPlayer2 on CSAT in a small window, with the same Steam account
    .\tools\test_server.ps1 -Auto   # Only the automatic checks, without the game. Exit code 1 if one fails
    .\tools\test_server.ps1 -Lan    # Let others on the network join (port 2402, password tmf)
#>
param(
    [string]$ArmaDir = "F:\Games\steamapps\common\Arma 3",
    [switch]$Auto,
    [switch]$Lan,
    # Number of game windows, each needs about 4 GB of memory
    [ValidateRange(1, 3)][int]$Players = 1,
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
skipLobby = 1;
loopback = $([int](-not $Lan));
kickDuplicate = 0; // Test players share a Steam account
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

    # Returns the log in a folder once it matches the pattern, or stops with an error
    function Wait-Log($Folder, $Pattern, $Seconds) {
        $end = (Get-Date).AddSeconds($Seconds)
        while ((Get-Date) -lt $end) {
            Start-Sleep 2
            $log = Get-ChildItem $Folder -Filter *.rpt | Select-Object -First 1
            if ($log) {
                $text = Get-Content $log.FullName -Raw
                if ($text -match $Pattern) { return $text }
            }
            if ($server.HasExited) { throw "The server stopped, see $profiles" }
        }
        throw "Timed out waiting for '$Pattern', see $Folder"
    }

    # Returns true once the player is in the mission, false if the game stays in the main menu or closes
    function Wait-Player($Number, $Game, $StartTime) {
        $folder = if ($Number -eq 1) { "$env:LOCALAPPDATA\Arma 3" } else { "$profiles\player$Number" }
        $menuSince = $null
        while ($true) {
            Start-Sleep 2
            if ($server.HasExited) { throw "The server stopped, see $profiles" }
            $log = Get-ChildItem $profiles -Filter *.rpt | Select-Object -First 1
            if ((Get-Content $log.FullName -Raw) -match "TMF TEST PLAYER $Number") { return $true }
            if ($Game.HasExited) { return $false }
            $gameLog = Get-ChildItem $folder -Filter arma3_x64*.rpt | Where-Object { $_.CreationTime -ge $StartTime } | Select-Object -First 1
            if (-not $gameLog) { continue }
            $text = Get-Content $gameLog.FullName -Raw
            if ($text -match "Analytics" -and $text -notmatch "Starting mission") {
                if (-not $menuSince) { $menuSince = Get-Date }
                if (((Get-Date) - $menuSince).TotalSeconds -gt 20) { return $false }
            }
        }
    }

    if ($Auto) {
        $text = Wait-Log $profiles "TMF TEST DONE" 180
        $results = $text -split "`r?`n" | Where-Object { $_ -match "TMF TEST (PASS|FAIL|SKIP|DONE)" }
        $results | ForEach-Object { Write-Host ($_ -replace '^.*?TMF TEST ', '') }
        $failed = [bool]($results -match "TMF TEST FAIL")
    } else {
        Wait-Log $profiles "CfgMovesMaleSdr load time" 120 | Out-Null
        Start-Sleep 5
        $started += Start-Process $serverExe -WorkingDirectory $ArmaDir -PassThru -ArgumentList "-client -connect=127.0.0.1:$Port -password=tmf -profiles=`"$profiles\hc`" -name=hc $modArg -noSound"
        # The headless client has to be in before the mission starts, which is when the first player joins
        Wait-Log "$profiles\hc" "sessionID" 120 | Out-Null
        Start-Sleep 5

        for ($i = 1; $i -le $Players; $i++) {
            # Write the port after the address, the game often fails to join with -port
            $arguments = "$modArg -connect=127.0.0.1:$Port -password=tmf -skipIntro -noSplash -showScriptErrors"
            if ($i -gt 1) {
                New-Item -ItemType Directory "$profiles\player$i" | Out-Null
                $arguments += " -name=TestPlayer$i -profiles=`"$profiles\player$i`" -window -x=960 -y=540 -noPause -noSound"
            }
            # The game sometimes fails to join and stays in the main menu, start it again then
            for ($try = 1; $try -le 3; $try++) {
                $time = Get-Date
                $game = Start-Process (Join-Path $ArmaDir "arma3_x64.exe") -WorkingDirectory $ArmaDir -PassThru -ArgumentList $arguments
                if ($i -gt 1) { $started += $game } # Your own game stays open
                Write-Host "Player $i started"
                if (Wait-Player $i $game $time) { break }
                if ($try -eq 3) { throw "Player $i could not join, see $profiles" }
                Write-Host "Player $i did not join, trying again"
                if (-not $game.HasExited) { Stop-Process -Id $game.Id -Force -Confirm:$false; $game.WaitForExit() }
            }
        }
        Write-Host "Close the server window to stop the server, the headless client and the test players."
        $server.WaitForExit()
    }
} finally {
    $started | Where-Object { -not $_.HasExited } | ForEach-Object { Stop-Process -Id $_.Id -Force -Confirm:$false }
    cmd /c rmdir "$link" # Removes the link only, not the mission
}
if ($failed) { exit 1 }
