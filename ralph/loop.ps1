# Ralph Loop - PowerShell version
# Usage: .\loop.ps1 [mode] [max_iterations]
# Examples:
#   .\loop.ps1              # Build mode, unlimited iterations
#   .\loop.ps1 20           # Build mode, max 20 iterations
#   .\loop.ps1 spec         # Spec generation mode, max 5 iterations (default)
#   .\loop.ps1 spec 3       # Spec generation mode, max 3 iterations
#   .\loop.ps1 plan         # Plan mode, unlimited iterations
#   .\loop.ps1 plan 5       # Plan mode, max 5 iterations

param(
    [Parameter(Position = 0)]
    [string]$ModeOrIterations = "",

    [Parameter(Position = 1)]
    [int]$MaxIterationsArg = 0
)

# Setup logging
$LogDir = Join-Path $PSScriptRoot "logs"
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir | Out-Null }
$LogFile = Join-Path $LogDir "ralph-$(Get-Date -Format 'yyyy-MM-dd-HHmmss').log"

function Write-Status {
    param([string]$Message, [string]$Color = "Cyan")
    $timestamp = Get-Date -Format "HH:mm:ss"
    $line = "[$timestamp] $Message"
    Write-Host $line -ForegroundColor $Color
    Add-Content -Path $LogFile -Value $line
}

# Parse arguments
if ($ModeOrIterations -eq "spec") {
    $Mode = "spec"
    $PromptFile = "PROMPT_spec.md"
    # Default to 5 iterations for spec mode (generates 15-25 specs)
    $MaxIterations = if ($MaxIterationsArg -gt 0) { $MaxIterationsArg } else { 5 }
}
elseif ($ModeOrIterations -eq "plan") {
    $Mode = "plan"
    $PromptFile = "PROMPT_plan.md"
    $MaxIterations = $MaxIterationsArg
}
elseif ($ModeOrIterations -match '^\d+$') {
    $Mode = "build"
    $PromptFile = "PROMPT_build.md"
    $MaxIterations = [int]$ModeOrIterations
}
else {
    $Mode = "build"
    $PromptFile = "PROMPT_build.md"
    $MaxIterations = 0
}

$Iteration = 0
$CurrentBranch = git branch --show-current

Write-Host ""
Write-Host "  ╔══════════════════════════════════════╗" -ForegroundColor Yellow
Write-Host "  ║           RALPH LOOP                 ║" -ForegroundColor Yellow
Write-Host "  ╚══════════════════════════════════════╝" -ForegroundColor Yellow
Write-Host ""
Write-Status "Mode:   $Mode"
Write-Status "Branch: $CurrentBranch"
if ($MaxIterations -gt 0) {
    Write-Status "Max:    $MaxIterations iterations"
} else {
    Write-Status "Max:    unlimited (Ctrl+C to stop)"
}
Write-Status "Log:    $LogFile"
Write-Host ""

# Verify prompt file exists
$PromptPath = Join-Path $PSScriptRoot $PromptFile
if (-not (Test-Path $PromptPath)) {
    Write-Error "Error: $PromptFile not found at $PromptPath"
    exit 1
}

while ($true) {
    if ($MaxIterations -gt 0 -and $Iteration -ge $MaxIterations) {
        Write-Host ""
        Write-Status "Reached max iterations: $MaxIterations" "Yellow"

        if ($Mode -eq "spec") {
            Write-Host ""
            Write-Host "  Next steps:" -ForegroundColor Green
            Write-Host "    1. Review generated specs in docs/specs/"
            Write-Host "    2. Run plan mode: .\loop.ps1 plan"
            Write-Host "    3. Run build mode: .\loop.ps1"
        }
        elseif ($Mode -eq "plan") {
            Write-Host ""
            Write-Host "  Next steps:" -ForegroundColor Green
            Write-Host "    Review IMPLEMENTATION_PLAN.md, then run:"
            Write-Host "    .\loop.ps1"
        }
        Write-Host ""
        break
    }

    $Iteration++
    Write-Host ""
    Write-Host "  ┌──────────────────────────────────────┐" -ForegroundColor Magenta
    Write-Host "  │  ITERATION $Iteration $(if ($MaxIterations -gt 0) { "of $MaxIterations" } else { "" })".PadRight(38) + "│" -ForegroundColor Magenta
    Write-Host "  └──────────────────────────────────────┘" -ForegroundColor Magenta
    Write-Host ""

    $startTime = Get-Date
    Write-Status "Starting Claude ($Mode mode)..." "White"
    Write-Host ""
    Write-Host "  ─── Claude Output ───" -ForegroundColor DarkGray
    Write-Host ""

    # Run Ralph iteration with selected prompt
    # -p: Headless mode (non-interactive, reads from stdin)
    # --dangerously-skip-permissions: Auto-approve all tool calls (YOLO mode)
    # --model opus: Primary agent uses Opus for complex reasoning
    Get-Content $PromptPath | claude -p `
        --dangerously-skip-permissions `
        --model opus 2>&1 | Tee-Object -FilePath $LogFile -Append

    $duration = (Get-Date) - $startTime
    Write-Host ""
    Write-Host "  ─── End Claude Output ───" -ForegroundColor DarkGray
    Write-Host ""
    Write-Status "Iteration $Iteration completed in $($duration.ToString('mm\:ss'))" "Green"

    # Push changes after each iteration
    Write-Status "Pushing to $CurrentBranch..." "White"
    $pushResult = git push origin $CurrentBranch 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Status "Creating remote branch..." "Yellow"
        git push -u origin $CurrentBranch
    }
    Write-Status "Push complete" "Green"
}
