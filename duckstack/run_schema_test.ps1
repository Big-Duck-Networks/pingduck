# Runs PingDuck's migrations and supabase/tests/schema_test.sql against a
# throwaway local DuckStack Postgres instance.
#
# Usage:
#   powershell -File duckstack\run_schema_test.ps1
#   powershell -File duckstack\run_schema_test.ps1 -DuckStackPath C:\path\to\duckstack
param(
  [string]$DuckStackPath = ''
)
$ErrorActionPreference = 'Stop'

$repo = Split-Path $PSScriptRoot -Parent
if (-not $DuckStackPath) {
  $DuckStackPath = Join-Path (Split-Path $repo -Parent) 'duckstack'
}
$schemaTestScript = Join-Path $DuckStackPath 'scripts\schema-test.ts'
if (-not (Test-Path $schemaTestScript)) {
  throw "DuckStack schema-test.ts not found at $schemaTestScript. Pass -DuckStackPath to point to your duckstack checkout."
}

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("pingduck-duckstack-migrations-" + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
try {
  Copy-Item (Join-Path $repo 'duckstack\00_default_grants.sql') $tempDir
  Copy-Item (Join-Path $repo 'supabase\migrations\*.sql') $tempDir

  $testFile = Join-Path $repo 'supabase\tests\schema_test.sql'
  Push-Location $DuckStackPath
  try {
    & node scripts/schema-test.ts --migrations $tempDir --test $testFile
    if ($LASTEXITCODE -ne 0) {
      exit $LASTEXITCODE
    }
  } finally {
    Pop-Location
  }
} finally {
  Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
