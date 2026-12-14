param([ValidateSet('Play','Build')][string]$Mode='Play')
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$Project=$PSScriptRoot
$Version='4.4.1'
# Godot's Windows GUI executable does not reliably update LASTEXITCODE
# when invoked directly by Windows PowerShell. Wait for the process explicitly.
$ToolDir=Join-Path $Project '.sol-tools'
if ($env:SOL_SHARED_TOOL_DIR) { $ToolDir=$env:SOL_SHARED_TOOL_DIR }
$Exe=Join-Path $ToolDir "Godot_v$Version-stable_win64.exe"
$Base="https://github.com/godotengine/godot-builds/releases/download/$Version-stable"
function Invoke-Godot([string]$Arguments) {
    $ConsoleExe=Join-Path $ToolDir "Godot_v$Version-stable_win64_console.exe"
    $RunExe=$Exe
    if (Test-Path -LiteralPath $ConsoleExe) { $RunExe=$ConsoleExe }
    $Process=Start-Process -FilePath $RunExe -ArgumentList $Arguments -NoNewWindow -Wait -PassThru
    if ($Process.ExitCode -ne 0) { throw "Godot exited with code $($Process.ExitCode). See output above." }
}
try {
    New-Item -ItemType Directory -Force -Path $ToolDir | Out-Null
    if (-not (Test-Path -LiteralPath $Exe)) {
        Write-Host "Downloading official Godot $Version Windows runtime..."
        $Zip=Join-Path $ToolDir 'godot.zip'
        Invoke-WebRequest -Uri "$Base/Godot_v$Version-stable_win64.exe.zip" -OutFile $Zip -UseBasicParsing
        Expand-Archive -LiteralPath $Zip -DestinationPath $ToolDir -Force
        Remove-Item -LiteralPath $Zip
    }
    if (-not (Test-Path -LiteralPath $Exe)) { throw 'Godot executable not found after extraction.' }
    if ($Mode -eq 'Play') {
        Write-Host 'Preparing SOL project...'
        Invoke-Godot ('--headless --path "{0}" --editor --import --quit' -f $Project)
        Write-Host 'Starting SOL...'
        Invoke-Godot ('--path "{0}" --rendering-method gl_compatibility' -f $Project)
    } else {
        $TemplateDir=Join-Path $env:APPDATA "Godot\export_templates\$Version.stable"
        $Release=Join-Path $TemplateDir 'windows_release_x86_64.exe'
        if (-not (Test-Path -LiteralPath $Release)) {
            Write-Host 'Downloading official Godot export templates (large download)...'
            $Zip=Join-Path $ToolDir 'templates.zip'
            $Temp=Join-Path $ToolDir 'templates-unpacked'
            Invoke-WebRequest -Uri "$Base/Godot_v$Version-stable_export_templates.tpz" -OutFile $Zip -UseBasicParsing
            Expand-Archive -LiteralPath $Zip -DestinationPath $Temp -Force
            New-Item -ItemType Directory -Force -Path $TemplateDir | Out-Null
            Copy-Item -LiteralPath (Join-Path $Temp 'templates\windows_release_x86_64.exe') -Destination $TemplateDir -Force
            if (Test-Path (Join-Path $Temp 'templates\version.txt')) { Copy-Item -LiteralPath (Join-Path $Temp 'templates\version.txt') -Destination $TemplateDir -Force }
            Remove-Item -LiteralPath $Temp -Recurse -Force
            Remove-Item -LiteralPath $Zip -Force
        }
        New-Item -ItemType Directory -Force -Path (Join-Path $Project 'build') | Out-Null
        Invoke-Godot ('--headless --path "{0}" --editor --import --quit' -f $Project)
        $Output=Join-Path $Project 'build\SOL.exe'
        Invoke-Godot ('--headless --path "{0}" --export-release "Windows Desktop" "{1}"' -f $Project,$Output)
        if (-not (Test-Path -LiteralPath $Output)) { throw 'Export failed: SOL.exe was not created.' }
        Write-Host "Built: $(Join-Path $Project 'build\SOL.exe')"
    }
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
