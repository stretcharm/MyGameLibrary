# Start the gamelib DuckDB Quack server so other DuckDB clients (and
# gamelib-export / gamelib-insights) can share playnite.duckdb.
# Run this in a separate terminal; stop it with Ctrl+C.
# Usage: .\run_quack.ps1 [args passed through to gamelib-server, e.g. --port 9494]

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

# uv run uses the project venv, so the duckdb build matches the quack extension.
uv run --project $root gamelib-server @args
exit $LASTEXITCODE
