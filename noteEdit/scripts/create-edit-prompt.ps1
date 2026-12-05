param(
  [Parameter(Mandatory = $true)]
  [string]$SourcePath,

  [string]$Date = "",

  [string]$OutputDir = "prompts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $SourcePath)) {
  throw "Source file not found: $SourcePath"
}

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$templatePath = Join-Path $root "templates\edit_prompt.md"

if (-not (Test-Path -LiteralPath $templatePath)) {
  throw "Edit prompt template not found: $templatePath"
}

$resolvedSourcePath = Resolve-Path -LiteralPath $SourcePath
$sourceName = [System.IO.Path]::GetFileNameWithoutExtension($resolvedSourcePath)
$sourceParentName = Split-Path -Leaf (Split-Path -Parent $resolvedSourcePath)

if ([string]::IsNullOrWhiteSpace($Date)) {
  if ($sourceParentName -match '^\d{4}-\d{2}-\d{2}$') {
    $Date = $sourceParentName
  } elseif ($sourceName -match '^(\d{4}-\d{2}-\d{2})') {
    $Date = $Matches[1]
  } else {
    $Date = Get-Date -Format "yyyy-MM-dd"
  }
}

if ($Date -notmatch '^\d{4}-\d{2}-\d{2}$') {
  throw "Date must be yyyy-MM-dd: $Date"
}

$sourceText = Get-Content -LiteralPath $resolvedSourcePath -Raw -Encoding UTF8
$resolvedOutputDir = Join-Path (Join-Path $root $OutputDir) $Date
New-Item -ItemType Directory -Force -Path $resolvedOutputDir | Out-Null

$template = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8
$prompt = $template.Replace("{{source_text}}", $sourceText)
$outputPath = Join-Path $resolvedOutputDir "edit_prompt.md"

Set-Content -LiteralPath $outputPath -Value $prompt -Encoding UTF8
Write-Output $outputPath
