param(
  [Parameter(Mandatory = $true)]
  [string]$DraftPath,

  [string]$Date = "",

  [string]$OutputDir = "exports"
)

$ErrorActionPreference = "Stop"

function ConvertTo-ScriptJson {
  param([AllowEmptyString()][string]$Value)

  $json = ConvertTo-Json -InputObject $Value -Compress
  return $json.Replace('<', '\u003c').Replace('>', '\u003e').Replace('&', '\u0026')
}

if (-not (Test-Path -LiteralPath $DraftPath)) {
  throw "Draft file not found: $DraftPath"
}

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$templatePath = Join-Path $root "templates\note_transfer.html"

if (-not (Test-Path -LiteralPath $templatePath)) {
  throw "Transfer template not found: $templatePath"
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
$thumbnailPath = ""

foreach ($line in $lines) {
  if ($line -match '^\s*#\s+(.+?)\s*$') {
    $title = $Matches[1]
    break
  }
}

foreach ($line in $lines) {
  if ($line -match '^\s*-\s*thumbnail:\s*(.+?)\s*$') {
    $thumbnailPath = $Matches[1].Trim()
    break
  }

  if ($line -match '^\s*-\s*サムネ画像:\s*(.+?)\s*$') {
    $thumbnailPath = $Matches[1].Trim()
    break
  }
}

$bodyStartMarker = "<!-- note-body-start -->"
$bodyEndMarker = "<!-- note-body-end -->"
$bodyStopMarker = "<!-- note-transfer-stop -->"
$body = ""

$bodyStart = $markdown.IndexOf($bodyStartMarker)

if ($bodyStart -ge 0) {
  $bodyStart = $bodyStart + $bodyStartMarker.Length
  $bodyEnd = $markdown.IndexOf($bodyEndMarker, $bodyStart)

  if ($bodyEnd -lt 0) {
    $bodyEnd = $markdown.IndexOf($bodyStopMarker, $bodyStart)
  }

  if ($bodyEnd -lt 0) {
    $bodyEnd = $markdown.Length
  }

  $body = $markdown.Substring($bodyStart, $bodyEnd - $bodyStart).Trim()
} else {
  $bodyLines = New-Object System.Collections.Generic.List[string]
  $skipFirstTitle = $true

  foreach ($line in $lines) {
    if ($skipFirstTitle -and $line -match '^\s*#\s+') {
      $skipFirstTitle = $false
      continue
    }

    $skipFirstTitle = $false

    if ($line -match '^\s*<!--\s*note-transfer-stop\s*-->\s*$') {
      break
    }

    if ($line -match '^\s*---\s*$') {
      break
    }

    if ($line -match '^\s*-\s+\[\s*\]\s+') {
      while ($bodyLines.Count -gt 0 -and [string]::IsNullOrWhiteSpace($bodyLines[$bodyLines.Count - 1])) {
        $bodyLines.RemoveAt($bodyLines.Count - 1)
      }

      if ($bodyLines.Count -gt 0 -and $bodyLines[$bodyLines.Count - 1] -match '^\s*##\s+') {
        $bodyLines.RemoveAt($bodyLines.Count - 1)
      }

      break
    }

    $bodyLines.Add($line)
  }

  $body = (($bodyLines -join "`n").Trim())
}

if ([string]::IsNullOrWhiteSpace($body)) {
  $body = $markdown.Trim()
}

$resolvedOutputDir = Join-Path (Join-Path $root $OutputDir) $Date
New-Item -ItemType Directory -Force -Path $resolvedOutputDir | Out-Null

$thumbnailUrl = ""

if (-not [string]::IsNullOrWhiteSpace($thumbnailPath)) {
  $expandedThumbnailPath = [Environment]::ExpandEnvironmentVariables($thumbnailPath)

  if ($expandedThumbnailPath -notmatch '^[A-Za-z]:[\\/]' -and
      ($expandedThumbnailPath -match '^[\\/]' -or $expandedThumbnailPath.Contains(':'))) {
    throw "Thumbnail must be a local filesystem path."
  }

  if (Test-Path -LiteralPath $expandedThumbnailPath) {
    $resolvedThumbnailPath = Resolve-Path -LiteralPath $expandedThumbnailPath
    $thumbnailPath = [string]$resolvedThumbnailPath
    $thumbnailUrl = ([System.Uri]$thumbnailPath).AbsoluteUri
  }
}

if ([string]::IsNullOrWhiteSpace($thumbnailUrl)) {
  $assetDir = Join-Path (Join-Path $root "assets") $Date

  if (Test-Path -LiteralPath $assetDir) {
    $asset = Get-ChildItem -LiteralPath $assetDir -File -Include *.png,*.jpg,*.jpeg,*.webp -Recurse |
      Sort-Object @{ Expression = { if ($_.Name -match '1280x670') { 0 } else { 1 } }; Ascending = $true }, @{ Expression = { $_.LastWriteTime }; Descending = $true } |
      Select-Object -First 1

    if ($asset) {
      $thumbnailPath = [string]$asset.FullName
      $thumbnailUrl = ([System.Uri]$thumbnailPath).AbsoluteUri
    }
  }
}

$bodyPath = Join-Path $resolvedOutputDir "note_body.md"
$htmlPath = Join-Path $resolvedOutputDir "note_transfer.html"
$template = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8

$titleJson = ConvertTo-ScriptJson $title
$bodyJson = ConvertTo-ScriptJson $body
$dateJson = ConvertTo-ScriptJson $Date
$sourceJson = ConvertTo-ScriptJson ([string]$resolvedDraftPath)
$thumbnailPathJson = ConvertTo-ScriptJson $thumbnailPath
$thumbnailUrlJson = ConvertTo-ScriptJson $thumbnailUrl

$html = $template.Replace("{{title_json}}", $titleJson)
$html = $html.Replace("{{body_json}}", $bodyJson)
$html = $html.Replace("{{date_json}}", $dateJson)
$html = $html.Replace("{{source_json}}", $sourceJson)
$html = $html.Replace("{{thumbnail_path_json}}", $thumbnailPathJson)
$html = $html.Replace("{{thumbnail_url_json}}", $thumbnailUrlJson)

Set-Content -LiteralPath $bodyPath -Value $body -Encoding UTF8
Set-Content -LiteralPath $htmlPath -Value $html -Encoding UTF8
Write-Output $htmlPath
