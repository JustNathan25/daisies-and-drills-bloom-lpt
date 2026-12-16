# Hardened Android Release Build (R8 Shrinking + Dart Symbol Obfuscation)
# Usage: .\scripts\build_release_android.ps1
# Requires a local gitignored .env file (copy from .env.example) and android/key.properties.

$ErrorActionPreference = "Stop"

if (-not (Test-Path ".env")) {
  Write-Error "Missing .env file. Copy .env.example to .env and set SUPABASE_URL & SUPABASE_PUBLISHABLE_KEY."
  exit 1
}

Write-Host "Building obfuscated Android App Bundle (.aab)..." -ForegroundColor Yellow
flutter build appbundle --release `
  --obfuscate `
  --split-debug-info=build/debug-info `
  --dart-define-from-file=.env

if ($LASTEXITCODE -ne 0) {
  exit $LASTEXITCODE
}

Write-Host "Done! Keep build/debug-info/ private for crash symbolication (never commit it)." -ForegroundColor Green
