param([switch]$SkipImport)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$Project=$PSScriptRoot
$Version='4.4.1'
$ToolDir=Join-Path $Project '.sol-tools'
if ($env:SOL_SHARED_TOOL_DIR) { $ToolDir=$env:SOL_SHARED_TOOL_DIR }
$Exe=Join-Path $ToolDir "Godot_v$Version-stable_win64.exe"
$Console=Join-Path $ToolDir "Godot_v$Version-stable_win64_console.exe"
$QA=Join-Path $Project 'Animation_QA'
New-Item -ItemType Directory -Force -Path $QA | Out-Null
New-Item -ItemType File -Force -Path (Join-Path $QA '.gdignore') | Out-Null
$Stamp=Get-Date -Format 'yyyyMMdd_HHmmss'
$Output=Join-Path $QA "SOL_Animation_QA_$Stamp"
$Archive="$Output.zip"
$ExitCode=0
New-Item -ItemType Directory -Force -Path $Output | Out-Null
try {
    if (-not (Test-Path -LiteralPath (Join-Path $Project 'project.godot'))) { throw 'Run this file from the updated SOL project folder.' }
    if (-not (Test-Path -LiteralPath $Exe)) {
        New-Item -ItemType Directory -Force -Path $ToolDir | Out-Null
        $Zip=Join-Path $ToolDir 'qa-godot-download.zip'
        Write-Host 'Downloading official Godot 4.4.1 runtime...'
        Invoke-WebRequest -Uri "https://github.com/godotengine/godot-builds/releases/download/$Version-stable/Godot_v$Version-stable_win64.exe.zip" -OutFile $Zip -UseBasicParsing
        Expand-Archive -LiteralPath $Zip -DestinationPath $ToolDir -Force
        Remove-Item -LiteralPath $Zip
    }
    $RunExe=$Exe
    if (Test-Path -LiteralPath $Console) { $RunExe=$Console }
    $env:SOL_QA_OUTPUT=$Output
    $Log=Join-Path $Output 'godot.log'
    Write-Host 'Preparing isolated QA scene...'
    if (-not $SkipImport) {
        $Import=Start-Process -FilePath $RunExe -ArgumentList ('--headless --path "{0}" --editor --import --quit --log-file "{1}"' -f $Project,(Join-Path $Output 'import.log')) -NoNewWindow -Wait -PassThru
        if ($Import.ExitCode -ne 0) { throw "Project import failed: $($Import.ExitCode)" }
    }
    Write-Host 'Capturing animations. Keep the window open and do not minimize it.'
    $Process=Start-Process -FilePath $RunExe -ArgumentList ('--path "{0}" --rendering-method gl_compatibility --windowed --log-file "{1}" res://AnimationQA.tscn' -f $Project,$Log) -NoNewWindow -PassThru
    if (-not $Process.WaitForExit(900000)) {
        Stop-Process -Id $Process.Id -Force -ErrorAction SilentlyContinue
        throw 'QA watchdog timed out; partial captures and logs are retained.'
    }
    if ($Process.ExitCode -ne 0) { throw "QA stopped with exit code $($Process.ExitCode)" }
    $ReportPath=Join-Path $Output 'report.json'
    if (-not (Test-Path -LiteralPath $ReportPath)) { throw 'QA did not create report.json.' }
    $Report=Get-Content -LiteralPath $ReportPath -Raw | ConvertFrom-Json
    if (-not $Report.completed) { throw 'QA was interrupted before capture finished.' }
    Write-Host ("Completed: {0} captured frames; {1} motion banks; GLB {2}" -f $Report.captured_frames,$Report.motion_banks,$Report.imported_glb)
} catch {
    $ExitCode=1
    $_.Exception.Message | Set-Content -LiteralPath (Join-Path $Output 'launcher_error.txt') -Encoding UTF8
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    Remove-Item Env:SOL_QA_OUTPUT -ErrorAction SilentlyContinue
    try {
        Compress-Archive -Path (Join-Path $Output '*') -DestinationPath $Archive -CompressionLevel Optimal -Force
        Write-Host "QA archive: $Archive" -ForegroundColor Cyan
        Start-Process explorer.exe -ArgumentList ('/select,"{0}"' -f $Archive)
    } catch {
        Write-Host "Could not create archive. Report folder: $Output" -ForegroundColor Yellow
        $ExitCode=1
    }
}
exit $ExitCode
