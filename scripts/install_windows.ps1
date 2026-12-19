# Install the Architect MCP for SketchUp 2022 on Windows.
#
# Run from the repository folder in PowerShell:
#     powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1
#
# What it does (nothing else):
#   1. copies the SketchUp extension into SketchUp 2022's Plugins folder
#   2. copies the skills into %USERPROFILE%\.claude\skills (used by Claude Code)
#   3. prints the exact lines to connect Claude Code / Claude Desktop
# Close SketchUp before running it.

param(
    [string]$SketchUpVersion = "2022",
    [switch]$SkipSkills
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Ext = Join-Path $Root "extension"
$Server = Join-Path $Root "mcp_server\sketchup_mcp_server.py"

# 1. SketchUp extension
$Plugins = Join-Path $env:APPDATA "SketchUp\SketchUp $SketchUpVersion\SketchUp\Plugins"
if (-not (Test-Path $Plugins)) {
    Write-Host "Plugins folder not found: $Plugins" -ForegroundColor Yellow
    Write-Host "Open SketchUp $SketchUpVersion once, close it, then run this script again."
    exit 1
}
Copy-Item (Join-Path $Ext "mzory_architect_mcp.rb") $Plugins -Force
$Target = Join-Path $Plugins "mzory_architect_mcp"
if (Test-Path $Target) { Remove-Item $Target -Recurse -Force }
Copy-Item (Join-Path $Ext "mzory_architect_mcp") $Plugins -Recurse -Force
Write-Host "[1/3] Extension copied to $Plugins" -ForegroundColor Green

# 2. Skills for Claude Code
if (-not $SkipSkills) {
    $Skills = Join-Path $env:USERPROFILE ".claude\skills"
    New-Item -ItemType Directory -Force -Path $Skills | Out-Null
    Get-ChildItem (Join-Path $Root "skills") -Directory | ForEach-Object {
        $dest = Join-Path $Skills $_.Name
        if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
        Copy-Item $_.FullName $dest -Recurse -Force
    }
    Write-Host "[2/3] Skills copied to $Skills" -ForegroundColor Green
}

# 3. Python and connection lines
$py = Get-Command python -ErrorAction SilentlyContinue
if (-not $py) {
    Write-Host "Python 3 was not found. Install it from https://www.python.org/downloads/windows/ (tick 'Add python.exe to PATH')." -ForegroundColor Yellow
} else {
    Write-Host "[3/3] Python found: $($py.Source)" -ForegroundColor Green
    Write-Host "      For the Design DNA tools (styles, layout and lighting checks):  python -m pip install pydantic"
}

$json = $Server.Replace("\", "\\")
Write-Host ""
Write-Host "Claude Code (one line, in any terminal):" -ForegroundColor Cyan
Write-Host "  claude mcp add --scope user sketchup-architect -- python `"$Server`""
Write-Host ""
Write-Host "Claude Desktop: add this to %APPDATA%\Claude\claude_desktop_config.json and restart Claude:" -ForegroundColor Cyan
Write-Host "  { `"mcpServers`": { `"sketchup-architect`": { `"command`": `"python`", `"args`": [`"$json`"] } } }"
Write-Host ""
Write-Host "Then open SketchUp ${SketchUpVersion}: Extensions > Architect MCP (Claude) > Start server"
Write-Host "Test the link:  python `"$Server`" --check"
