# Export the Playnite library to DuckDB, then rebuild the HTML dashboard.
# Runs through uv so it always uses the project venv (not whatever "python"
# resolves to system-wide); a mismatched duckdb build can't load the quack
# extension and won't reach a running run_quack.ps1 server.
# If run_quack.ps1 is serving the database, both steps go through it.
# Usage: .\run_export.ps1 [args passed through to gamelib-export]

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot

# Load .env (e.g. GAMELIB_QUACK_TOKEN, GAMELIB_LITEDB) without overriding variables already set.
$envFile = Join-Path $root ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
            $name  = $matches[1].Trim()
            $value = $matches[2].Trim().Trim('"').Trim("'")
            if (-not [System.Environment]::GetEnvironmentVariable($name)) {
                [System.Environment]::SetEnvironmentVariable($name, $value, "Process")
            }
        }
    }
}

uv run --project $root gamelib-export @args
$exportCode = $LASTEXITCODE
if ($exportCode -ne 0) {
    # Exit code 1 can mean "some tables failed" with the rest still loaded, so still try the dashboard.
    Write-Warning "gamelib-export exited with code $exportCode; building the dashboard from what was exported."
}

uv run --project $root gamelib-insights
$insightsCode = $LASTEXITCODE

if ($exportCode -ne 0) { exit $exportCode }
exit $insightsCode
