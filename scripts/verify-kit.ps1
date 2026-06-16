#!/usr/bin/env pwsh
# Sanity-check MoBlend_SRE stack: broker + harness + ndx.moblend flows.
# Usage: pwsh -File scripts/verify-kit.ps1 [-HarnessPort 8080] [-BrokerUrl http://127.0.0.1:8000] [-McpListen 8280]

param(
  [string]$HarnessPort = "8080",
  [string]$BrokerUrl = "http://127.0.0.1:8000",
  [string]$McpListen = "8280",
  [string]$ProjectPath = (Split-Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = "Continue"
$fail = 0

function Test-Step($name, $script) {
  try {
    & $script
    Write-Host "[OK]  $name" -ForegroundColor Green
  } catch {
    Write-Host "[FAIL] $name — $($_.Exception.Message)" -ForegroundColor Red
    $script:fail++
  }
}

Write-Host "=== MoBlend_SRE verify-kit ===" -ForegroundColor Cyan
Write-Host "Project: $ProjectPath" -ForegroundColor DarkGray

$configPath = Join-Path $ProjectPath ".sentinel\config.json"
$token = $null
$cfg = $null
if (Test-Path $configPath) {
  $cfg = Get-Content $configPath -Raw | ConvertFrom-Json
  if ($cfg.api.tokens -and $cfg.api.tokens.Count -gt 0) {
    $token = $cfg.api.tokens[0]
  }
}

$harnessHeaders = @{}
if ($token) { $harnessHeaders["Authorization"] = "Bearer $token" }

Test-Step "Broker health $BrokerUrl/api/v1/health" {
  $h = Invoke-RestMethod -Uri "$BrokerUrl/api/v1/health" -TimeoutSec 3
  if (-not $h.loaded) { throw "broker not loaded" }
}

Test-Step "Harness health :$HarnessPort/hl" {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:$HarnessPort/hl" -Headers $harnessHeaders -TimeoutSec 3 -UseBasicParsing
  if ($r.StatusCode -ne 200) { throw "status $($r.StatusCode)" }
}

Test-Step "Kit listed on /hl/kt" {
  $raw = (Invoke-WebRequest -Uri "http://127.0.0.1:$HarnessPort/hl/kt" -Headers $harnessHeaders -UseBasicParsing).Content
  if ($raw -notmatch "moblend") { throw "ndx.moblend not in /hl/kt" }
}

if (-not $token -and $cfg -and $cfg.api.debug_mode -ne $true) {
  Write-Host "[WARN] No api.tokens and debug_mode false — flow runs will need Bearer auth" -ForegroundColor Yellow
}

$flowHeaders = @{ "Content-Type" = "application/json" }
if ($token) { $flowHeaders["Authorization"] = "Bearer $token" }

function Wait-FlowResult($runResponse, [int]$timeoutSec = 30) {
  $r = $runResponse
  if ($r.id) {
    $deadline = (Get-Date).AddSeconds($timeoutSec)
    while ((Get-Date) -lt $deadline) {
      if ($r.status -eq "SUCCESS" -or $r.status -eq "COMPLETED" -or $r.status -eq "FAILED") { break }
      Start-Sleep -Milliseconds 500
      $r = Invoke-RestMethod -Uri "http://127.0.0.1:$HarnessPort/ex/$($r.id)" -Headers $harnessHeaders -TimeoutSec 10
    }
  }
  if ($r.status -eq "SUCCESS" -or $r.status -eq "COMPLETED") { return $r }
  throw ($r.err ?? $r.status ?? "flow failed")
}

Test-Step "Flow ndx-moblend:list-templates" {
  $run = Invoke-RestMethod -Uri "http://127.0.0.1:$HarnessPort/fl/ndx-moblend:list-templates/run" `
    -Method POST -Headers $flowHeaders -Body "{}" -TimeoutSec 30
  $done = Wait-FlowResult $run
  if (-not $done.result.ok) { throw ($done.result.error ?? "list-templates not ok") }
}

Test-Step "Flow ndx-moblend:health" {
  $run = Invoke-RestMethod -Uri "http://127.0.0.1:$HarnessPort/fl/ndx-moblend:health/run" `
    -Method POST -Headers $flowHeaders -Body "{}" -TimeoutSec 30
  $done = Wait-FlowResult $run
  if (-not $done.result.broker_ok) { throw "broker_ok=false status=$($done.result.status)" }
}

try {
  Invoke-WebRequest -Uri "http://127.0.0.1:$McpListen" -Method POST -TimeoutSec 2 -UseBasicParsing `
    -Headers @{ "Content-Type" = "application/json"; Accept = "application/json, text/event-stream" } `
    -Body '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' | Out-Null
  Write-Host "[OK]  MCP listener :$McpListen (initialize accepted)" -ForegroundColor Green
} catch {
  Write-Host "[WARN] MCP :$McpListen not reachable — check --mcp-listen and .cursor/mcp.json" -ForegroundColor Yellow
}

if ($fail -gt 0) {
  Write-Host "`n$fail check(s) failed. See docs/OPERATOR-RUNBOOK.md" -ForegroundColor Red
  exit 1
}
Write-Host "`nAll checks passed." -ForegroundColor Green
exit 0