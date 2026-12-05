param(
  [Parameter(Mandatory = $true)]
  [string]$DraftPath,

  [string]$Date = "",

  [string]$OutputDir = "prompts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $DraftPath)) {
  throw "Draft file not found: $DraftPath"
}

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$templatePath = Join-Path $root "templates\thumbnail_prompt.md"

if (-not (Test-Path -LiteralPath $templatePath)) {
  throw "Thumbnail prompt template not found: $templatePath"
}

$resolvedDraftPath = Resolve-Path -LiteralPath $DraftPath
$sourceName = [System.IO.Path]::GetFileNameWithoutExtension($resolvedDraftPath)
$draftParentName = Split-Path -Leaf (Split-Path -Parent $resolvedDraftPath)

if ([string]::IsNullOrWhiteSpace($Date)) {
  if ($draftParentName -match '^\d{4}-\d{2}-\d{2}$') {
    $Date = $draftParentName
  } elseif ($sourceName -match '^(\d{4}-\d{2}-\d{2})') {
    $Date = $Matches[1]
  } else {
    $Date = Get-Date -Format "yyyy-MM-dd"
  }
}

if ($Date -notmatch '^\d{4}-\d{2}-\d{2}$') {
  throw "Date must be yyyy-MM-dd: $Date"
}

$markdown = Get-Content -LiteralPath $resolvedDraftPath -Raw -Encoding UTF8
$lines = $markdown -split "`r?`n"
$title = $sourceName

foreach ($line in $lines) {
  if ($line -match '^\s*#\s+(.+?)\s*$') {
    $title = $Matches[1]
    break
  }
}

$bodyStartMarker = "<!-- note-body-start -->"
$bodyEndMarker = "<!-- note-body-end -->"
$bodyStart = $markdown.IndexOf($bodyStartMarker)

if ($bodyStart -ge 0) {
  $bodyStart = $bodyStart + $bodyStartMarker.Length
  $bodyEnd = $markdown.IndexOf($bodyEndMarker, $bodyStart)

  if ($bodyEnd -lt 0) {
    $bodyEnd = $markdown.Length
  }

  $articleText = $markdown.Substring($bodyStart, $bodyEnd - $bodyStart).Trim()
} else {
  $articleText = $markdown.Trim()
}

$resolvedOutputDir = Join-Path (Join-Path $root $OutputDir) $Date
New-Item -ItemType Directory -Force -Path $resolvedOutputDir | Out-Null

$template = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8
$prompt = $template.Replace("{{title}}", $title)
$prompt = $prompt.Replace("{{article_text}}", $articleText)
$outputPath = Join-Path $resolvedOutputDir "thumbnail_prompt.md"

Set-Content -LiteralPath $outputPath -Value $prompt -Encoding UTF8
Write-Output $outputPath
