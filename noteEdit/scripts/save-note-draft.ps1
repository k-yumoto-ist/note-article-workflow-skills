param(
  [Parameter(Mandatory = $true)]
  [string]$DraftPath,

  [int]$Port = 9222,

  [string]$ChromePath = "C:\Program Files\Google\Chrome\Application\chrome.exe",

  [string]$UserDataDir = ".chrome-note-draft",

  [switch]$UploadThumbnail,

  [switch]$NoLaunch
)

$ErrorActionPreference = "Stop"

function Invoke-CdpEvaluate {
  param(
    [Parameter(Mandatory = $true)]
    [string]$WebSocketUrl,

    [Parameter(Mandatory = $true)]
    [string]$Expression
  )

  $socket = [System.Net.WebSockets.ClientWebSocket]::new()
  $socket.ConnectAsync([System.Uri]::new($WebSocketUrl), [Threading.CancellationToken]::None).GetAwaiter().GetResult() | Out-Null

  try {
    $payload = @{
      id = 1
      method = "Runtime.evaluate"
      params = @{
        expression = $Expression
        awaitPromise = $true
        returnByValue = $true
      }
    } | ConvertTo-Json -Depth 20 -Compress

    $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
    $socket.SendAsync(
      [ArraySegment[byte]]::new($bytes),
      [System.Net.WebSockets.WebSocketMessageType]::Text,
      $true,
      [Threading.CancellationToken]::None
    ).GetAwaiter().GetResult() | Out-Null

    $buffer = New-Object byte[] 1048576
    $chunks = New-Object System.Collections.Generic.List[byte]

    do {
      $result = $socket.ReceiveAsync(
        [ArraySegment[byte]]::new($buffer),
        [Threading.CancellationToken]::None
      ).GetAwaiter().GetResult()

      if ($result.Count -gt 0) {
        for ($i = 0; $i -lt $result.Count; $i++) {
          $chunks.Add($buffer[$i])
        }
      }
    } while (-not $result.EndOfMessage)

    $text = [System.Text.Encoding]::UTF8.GetString($chunks.ToArray())
    return $text | ConvertFrom-Json
  } finally {
    if ($socket.State -eq [System.Net.WebSockets.WebSocketState]::Open) {
      $socket.CloseAsync(
        [System.Net.WebSockets.WebSocketCloseStatus]::NormalClosure,
        "done",
        [Threading.CancellationToken]::None
      ).GetAwaiter().GetResult() | Out-Null
    }

    $socket.Dispose()
  }
}

function Get-DevToolsPages {
  param([Parameter(Mandatory = $true)][int]$TargetPort)

  $content = (Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$TargetPort/json/list").Content
  return @($content | ConvertFrom-Json)
}

function Get-DraftTitle {
  param([Parameter(Mandatory = $true)][string]$ResolvedDraftPath)

  $markdown = Get-Content -LiteralPath $ResolvedDraftPath -Raw -Encoding UTF8
  foreach ($line in ($markdown -split "`r?`n")) {
    if ($line -match '^\s*#\s+(.+?)\s*$') {
      return $Matches[1]
    }
  }

  return [System.IO.Path]::GetFileNameWithoutExtension($ResolvedDraftPath)
}

function Get-DraftThumbnailPath {
  param(
    [Parameter(Mandatory = $true)][string]$ResolvedDraftPath,
    [Parameter(Mandatory = $true)][string]$Date,
    [Parameter(Mandatory = $true)][string]$RootPath
  )

  $markdown = Get-Content -LiteralPath $ResolvedDraftPath -Raw -Encoding UTF8

  foreach ($line in ($markdown -split "`r?`n")) {
    if ($line -match '^\s*-\s*(?:thumbnail|サムネ画像):\s*(.+?)\s*$') {
      $candidate = [Environment]::ExpandEnvironmentVariables($Matches[1].Trim())
      if ($candidate -notmatch '^[A-Za-z]:[\\/]' -and
          ($candidate -match '^[\\/]' -or $candidate.Contains(':'))) {
        throw "Thumbnail must be a local filesystem path."
      }
      if (Test-Path -LiteralPath $candidate) {
        return [string](Resolve-Path -LiteralPath $candidate)
      }
    }
  }

  $assetDir = Join-Path (Join-Path $RootPath "assets") $Date

  if (Test-Path -LiteralPath $assetDir) {
    $asset = Get-ChildItem -LiteralPath $assetDir -File -Include *.png,*.jpg,*.jpeg,*.webp -Recurse |
      Sort-Object @{ Expression = { if ($_.Name -match '1280x670') { 0 } else { 1 } }; Ascending = $true }, @{ Expression = { $_.LastWriteTime }; Descending = $true } |
      Select-Object -First 1

    if ($asset) {
      return [string]$asset.FullName
    }
  }

  return ""
}

function Invoke-CdpUploadThumbnail {
  param(
    [Parameter(Mandatory = $true)][string]$WebSocketUrl,
    [Parameter(Mandatory = $true)][string]$ThumbnailPath
  )

  $socket = [System.Net.WebSockets.ClientWebSocket]::new()
  $socket.ConnectAsync([System.Uri]::new($WebSocketUrl), [Threading.CancellationToken]::None).GetAwaiter().GetResult() | Out-Null
  $nextId = 1
  $pending = @{}

  function Send-CdpMessage {
    param(
      [Parameter(Mandatory = $true)][string]$Method,
      [hashtable]$Params = @{}
    )

    $id = $script:nextId
    $script:nextId++
    $payload = @{ id = $id; method = $Method; params = $Params } | ConvertTo-Json -Depth 20 -Compress
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
    $script:socket.SendAsync(
      [ArraySegment[byte]]::new($bytes),
      [System.Net.WebSockets.WebSocketMessageType]::Text,
      $true,
      [Threading.CancellationToken]::None
    ).GetAwaiter().GetResult() | Out-Null
    return $id
  }

  function Receive-CdpMessage {
    $buffer = New-Object byte[] 1048576
    $chunks = New-Object System.Collections.Generic.List[byte]
    $cts = [Threading.CancellationTokenSource]::new()
    $cts.CancelAfter(1000)

    try {
      do {
        $result = $script:socket.ReceiveAsync(
          [ArraySegment[byte]]::new($buffer),
          $cts.Token
        ).GetAwaiter().GetResult()

        if ($result.Count -gt 0) {
          for ($i = 0; $i -lt $result.Count; $i++) {
            $chunks.Add($buffer[$i])
          }
        }
      } while (-not $result.EndOfMessage)
    } catch [System.OperationCanceledException] {
      return $null
    } finally {
      $cts.Dispose()
    }

    return ([System.Text.Encoding]::UTF8.GetString($chunks.ToArray()) | ConvertFrom-Json)
  }

  function Wait-CdpResponse {
    param([Parameter(Mandatory = $true)][int]$Id)

    while ($true) {
      $message = Receive-CdpMessage

      if (-not $message) {
        continue
      }

      if ($message.id -eq $Id) {
        return $message
      }

      if ($message.method -eq "Page.fileChooserOpened") {
        $script:fileChooserEvent = $message
      }
    }
  }

  try {
    $script:socket = $socket
    $script:nextId = $nextId
    $script:fileChooserEvent = $null

    Wait-CdpResponse -Id (Send-CdpMessage -Method "Page.enable") | Out-Null
    Wait-CdpResponse -Id (Send-CdpMessage -Method "DOM.enable") | Out-Null
    Wait-CdpResponse -Id (Send-CdpMessage -Method "Page.setInterceptFileChooserDialog" -Params @{ enabled = $true }) | Out-Null

    $prepareExpression = @"
(async () => {
  const addLabel = '画像を追加';
  const uploadLabel = '画像をアップロード';
  let uploadButton = Array.from(document.querySelectorAll('button')).find((button) => button.innerText.includes(uploadLabel));

  if (!uploadButton) {
    const buttons = Array.from(document.querySelectorAll('button'));
    const addButton = buttons.find((button) => button.getAttribute('aria-label') === addLabel);
    if (!addButton) {
      return {
        ok: false,
        reason: 'add image button not found',
        buttons: buttons.map((button) => button.innerText.trim() || button.getAttribute('aria-label')).filter(Boolean).slice(0, 40)
      };
    }

    addButton.click();
    await new Promise((resolve) => setTimeout(resolve, 500));
    uploadButton = Array.from(document.querySelectorAll('button')).find((button) => button.innerText.includes(uploadLabel));
  }

  if (!uploadButton) {
    return {
      ok: false,
      reason: 'upload button not found',
      buttons: Array.from(document.querySelectorAll('button')).map((button) => button.innerText.trim() || button.getAttribute('aria-label')).filter(Boolean).slice(0, 40)
    };
  }

  const rect = uploadButton.getBoundingClientRect();
  return { ok: true, x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
})()
"@

    $prepareId = Send-CdpMessage -Method "Runtime.evaluate" -Params @{ expression = $prepareExpression; awaitPromise = $true; returnByValue = $true }
    $prepareResponse = Wait-CdpResponse -Id $prepareId
    $prepareValue = $prepareResponse.result.result.value

    if (-not $prepareValue.ok) {
      return @{
        ok = $false
        reason = $prepareValue.reason
        buttons = $prepareValue.buttons
      }
    }

    Wait-CdpResponse -Id (Send-CdpMessage -Method "Input.dispatchMouseEvent" -Params @{ type = "mouseMoved"; x = $prepareValue.x; y = $prepareValue.y; button = "none" }) | Out-Null
    Wait-CdpResponse -Id (Send-CdpMessage -Method "Input.dispatchMouseEvent" -Params @{ type = "mousePressed"; x = $prepareValue.x; y = $prepareValue.y; button = "left"; clickCount = 1 }) | Out-Null
    $clickId = Send-CdpMessage -Method "Input.dispatchMouseEvent" -Params @{ type = "mouseReleased"; x = $prepareValue.x; y = $prepareValue.y; button = "left"; clickCount = 1 }
    $deadline = [DateTime]::UtcNow.AddSeconds(15)
    $clickResponse = $null

    while ([DateTime]::UtcNow -lt $deadline -and (-not $script:fileChooserEvent)) {
      $message = Receive-CdpMessage

      if (-not $message) {
        continue
      }

      if ($message.id -eq $clickId) {
        $clickResponse = $message
      } elseif ($message.method -eq "Page.fileChooserOpened") {
        $script:fileChooserEvent = $message
      }
    }

    if (-not $script:fileChooserEvent) {
      return @{ ok = $false; reason = "file chooser was not opened" }
    }

    $params = @{
      files = @($ThumbnailPath)
      backendNodeId = $script:fileChooserEvent.params.backendNodeId
    }

    Wait-CdpResponse -Id (Send-CdpMessage -Method "DOM.setFileInputFiles" -Params $params) | Out-Null
    Wait-CdpResponse -Id (Send-CdpMessage -Method "Page.setInterceptFileChooserDialog" -Params @{ enabled = $false }) | Out-Null

    Start-Sleep -Seconds 7

    $verifyExpression = @"
(() => {
  const images = Array.from(document.querySelectorAll('img')).map((img) => ({ alt: img.alt, src: img.src, width: img.naturalWidth, height: img.naturalHeight }));
  return {
    ok: images.length > 0,
    imageCount: images.length,
    images: images.slice(0, 10),
    url: location.href,
    title: document.title
  };
})()
"@
    $verifyResponse = Wait-CdpResponse -Id (Send-CdpMessage -Method "Runtime.evaluate" -Params @{ expression = $verifyExpression; returnByValue = $true })
    return $verifyResponse.result.result.value
  } finally {
    if ($socket.State -eq [System.Net.WebSockets.WebSocketState]::Open) {
      $socket.CloseAsync(
        [System.Net.WebSockets.WebSocketCloseStatus]::NormalClosure,
        "done",
        [Threading.CancellationToken]::None
      ).GetAwaiter().GetResult() | Out-Null
    }

    $socket.Dispose()
  }
}

function Convert-MarkdownToNoteHtmlExpression {
  param(
    [Parameter(Mandatory = $true)][string]$Title,
    [Parameter(Mandatory = $true)][string]$Body
  )

  $titleBase64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($Title))
  $bodyBase64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($Body))

  return @"
(async () => {
  const decodeBase64 = (value) => new TextDecoder().decode(Uint8Array.from(atob(value), (char) => char.charCodeAt(0)));
  const title = decodeBase64('$titleBase64');
  const markdown = decodeBase64('$bodyBase64');
  const escapeHtml = (s) => s.replace(/[&<>\"]/g, (c) => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
  const blocks = [];
  let para = [];
  let list = [];
  const flushPara = () => {
    if (para.length) {
      blocks.push('<p>' + para.map(escapeHtml).join('<br>') + '</p>');
      para = [];
    }
  };
  const flushList = () => {
    if (list.length) {
      blocks.push('<ul>' + list.map((item) => '<li>' + escapeHtml(item) + '</li>').join('') + '</ul>');
      list = [];
    }
  };

  for (const rawLine of markdown.split(/\r?\n/)) {
    const line = rawLine.trimEnd();

    if (!line.trim()) {
      flushPara();
      continue;
    }

    const h2 = line.match(/^##\s+(.+)$/);
    const h3 = line.match(/^###\s+(.+)$/);
    const hr = line.match(/^---+$/);
    const bullet = line.match(/^\s*[-*+]\s+(.+)$/);

    if (bullet) {
      flushPara();
      list.push(bullet[1]);
      continue;
    }

    if (h2) {
      flushPara();
      flushList();
      blocks.push('<h2>' + escapeHtml(h2[1]) + '</h2>');
      continue;
    }

    if (h3) {
      flushPara();
      flushList();
      blocks.push('<h3>' + escapeHtml(h3[1]) + '</h3>');
      continue;
    }

    if (hr) {
      flushPara();
      flushList();
      blocks.push('<hr>');
      continue;
    }

    flushList();
    para.push(line);
  }

  flushPara();
  flushList();

  let titleEl = null;
  let editor = null;
  const deadline = Date.now() + 20000;

  while (Date.now() < deadline) {
    titleEl = document.querySelector('textarea');
    editor = document.querySelector('[contenteditable="true"][role="textbox"], .ProseMirror[contenteditable="true"]');

    if (titleEl && editor) {
      break;
    }

    await new Promise((resolve) => setTimeout(resolve, 500));
  }

  if (!titleEl || !editor) {
    return { ok: false, reason: 'title/editor not found', url: location.href, title: document.title };
  }

  const valueSetter = Object.getOwnPropertyDescriptor(window.HTMLTextAreaElement.prototype, 'value').set;
  valueSetter.call(titleEl, title);
  titleEl.dispatchEvent(new Event('input', { bubbles: true }));
  titleEl.dispatchEvent(new Event('change', { bubbles: true }));

  const html = blocks.join('');
  const plainText = markdown.replace(/^---+$/gm, '').replace(/\n{3,}/g, '\n\n').trim();

  editor.focus();
  const selection = window.getSelection();
  const range = document.createRange();
  range.selectNodeContents(editor);
  selection.removeAllRanges();
  selection.addRange(range);
  document.execCommand('delete', false, null);
  await new Promise((resolve) => setTimeout(resolve, 300));

  const clipboardData = new DataTransfer();
  clipboardData.setData('text/html', html);
  clipboardData.setData('text/plain', plainText);

  const pasteEvent = new ClipboardEvent('paste', {
    bubbles: true,
    cancelable: true,
    clipboardData
  });

  editor.focus();
  const handled = editor.dispatchEvent(pasteEvent);
  await new Promise((resolve) => setTimeout(resolve, 1000));

  if (handled && editor.innerText.trim().length === 0) {
    document.execCommand('insertHTML', false, html);
  }

  editor.dispatchEvent(new InputEvent('input', { bubbles: true, inputType: 'insertFromPaste', data: plainText }));

  await new Promise((resolve) => setTimeout(resolve, 1000));

  return {
    ok: true,
    url: location.href,
    title: document.title,
    titleValue: titleEl.value,
    bodyStart: editor.innerText.slice(0, 120),
    bodyLength: editor.innerText.length
  };
})()
"@
}

function Get-SaveDraftExpression {
  $saveButtonTextBase64 = "5LiL5pu444GN5L+d5a2Y"
  $temporarySaveButtonTextBase64 = "5LiA5pmC5L+d5a2Y"

  return @"
(async () => {
  const decodeBase64 = (value) => new TextDecoder().decode(Uint8Array.from(atob(value), (char) => char.charCodeAt(0)));
  const saveLabel = decodeBase64('$saveButtonTextBase64');
  const temporarySaveLabel = decodeBase64('$temporarySaveButtonTextBase64');
  const buttons = Array.from(document.querySelectorAll('button'));
  const saveButton = buttons.find((button) => {
    const text = button.innerText.trim();
    return text === saveLabel || text === temporarySaveLabel;
  });

  if (!saveButton) {
    return {
      ok: false,
      reason: 'save button not found',
      url: location.href,
      title: document.title,
      buttons: buttons.map((button) => button.innerText.trim()).filter(Boolean).slice(0, 20)
    };
  }

  const beforeDisabled = saveButton.disabled || saveButton.getAttribute('aria-disabled');
  saveButton.click();
  await new Promise((resolve) => setTimeout(resolve, 4000));

  const titleEl = document.querySelector('textarea');
  const editor = document.querySelector('[contenteditable="true"][role="textbox"], .ProseMirror[contenteditable="true"]');

  return {
    ok: true,
    beforeDisabled,
    url: location.href,
    title: document.title,
    titleValue: titleEl && titleEl.value,
    bodyStart: editor && editor.innerText.slice(0, 120),
    bodyLength: editor && editor.innerText.length,
    buttons: Array.from(document.querySelectorAll('button')).map((button) => button.innerText.trim()).filter(Boolean).slice(0, 20)
  };
})()
"@
}

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$resolvedDraftPath = Resolve-Path -LiteralPath $DraftPath
$transferScript = Join-Path $PSScriptRoot "create-note-transfer.ps1"

if (-not (Test-Path -LiteralPath $transferScript)) {
  throw "create-note-transfer.ps1 not found: $transferScript"
}

$transferPath = & $transferScript -DraftPath $resolvedDraftPath
$date = Split-Path -Leaf (Split-Path -Parent $transferPath)
$bodyPath = Join-Path (Join-Path $root "exports") (Join-Path $date "note_body.md")

if (-not (Test-Path -LiteralPath $bodyPath)) {
  throw "note_body.md not found: $bodyPath"
}

$title = Get-DraftTitle -ResolvedDraftPath $resolvedDraftPath
$body = Get-Content -LiteralPath $bodyPath -Raw -Encoding UTF8
$thumbnailPath = Get-DraftThumbnailPath -ResolvedDraftPath $resolvedDraftPath -Date $date -RootPath $root
$profilePath = Join-Path $root $UserDataDir

$cdpReady = $false
$existingEditorUrls = @()
try {
  $initialPages = Get-DevToolsPages -TargetPort $Port
  $existingEditorUrls = @($initialPages |
    Where-Object { $_.type -eq "page" -and $_.url -like "https://editor.note.com/*" } |
    ForEach-Object { $_.url })
  $cdpReady = $true
} catch {
  $cdpReady = $false
}

if (-not $cdpReady) {
  if ($NoLaunch) {
    throw "Chrome DevTools is not reachable on port $Port."
  }

  if (-not (Test-Path -LiteralPath $ChromePath)) {
    throw "Chrome not found: $ChromePath"
  }

  New-Item -ItemType Directory -Force -Path $profilePath | Out-Null
  Start-Process -FilePath $ChromePath -ArgumentList @(
    "--remote-debugging-port=$Port",
    "--user-data-dir=$profilePath",
    "--no-first-run",
    "--new-window",
    "https://note.com/notes/new"
  )
  Start-Sleep -Seconds 3
} else {
  Start-Process -FilePath $ChromePath -ArgumentList @(
    "--remote-debugging-port=$Port",
    "--user-data-dir=$profilePath",
    "--new-window",
    "https://note.com/notes/new"
  )
  Start-Sleep -Seconds 3
}

$pages = Get-DevToolsPages -TargetPort $Port
$deadline = [DateTime]::UtcNow.AddSeconds(20)
$page = $null

while ([DateTime]::UtcNow -lt $deadline -and (-not $page)) {
  $pages = Get-DevToolsPages -TargetPort $Port
  $page = $pages |
    Where-Object {
      $_.type -eq "page" -and
      $_.url -like "https://editor.note.com/*" -and
      ($existingEditorUrls -notcontains $_.url)
    } |
    Select-Object -First 1

  if (-not $page) {
    Start-Sleep -Milliseconds 500
  }
}

if (-not $page) {
  $page = $pages |
    Where-Object { $_.type -eq "page" -and $_.url -like "https://note.com/login*" } |
    Select-Object -First 1

  if ($page) {
    Write-Output "LOGIN_REQUIRED"
    Write-Output "Chrome opened note login. Log in, then run this command again:"
    Write-Output "powershell -ExecutionPolicy Bypass -File .\scripts\save-note-draft.ps1 -DraftPath `"$resolvedDraftPath`""
    exit 2
  }

  Write-Output "EDITOR_NOT_FOUND"
  Write-Output "A new note editor was not found. Existing editor tabs were not reused to avoid overwriting a previous draft."
  exit 3
}

$fillResult = Invoke-CdpEvaluate -WebSocketUrl $page.webSocketDebuggerUrl -Expression (Convert-MarkdownToNoteHtmlExpression -Title $title -Body $body)
$fillValue = $fillResult.result.result.value

if (-not $fillValue.ok) {
  $fillValue | ConvertTo-Json -Depth 10
  throw "Failed to fill note editor."
}

$thumbnailStatus = "SKIPPED"

if ($UploadThumbnail) {
  if (-not [string]::IsNullOrWhiteSpace($thumbnailPath)) {
    $thumbnailResult = Invoke-CdpUploadThumbnail -WebSocketUrl $page.webSocketDebuggerUrl -ThumbnailPath $thumbnailPath

    if (-not $thumbnailResult.ok) {
      $thumbnailResult | ConvertTo-Json -Depth 10
      throw "Failed to upload thumbnail."
    }

    $thumbnailStatus = "UPLOADED"
  } else {
    $thumbnailStatus = "NOT_FOUND"
  }
}

$saveResult = Invoke-CdpEvaluate -WebSocketUrl $page.webSocketDebuggerUrl -Expression (Get-SaveDraftExpression)
$saveValue = $saveResult.result.result.value

if (-not $saveValue.ok) {
  $saveValue | ConvertTo-Json -Depth 10
  throw "Failed to click save draft."
}

[PSCustomObject]@{
  status = "SAVED_DRAFT"
  url = $saveValue.url
  title = $saveValue.titleValue
  bodyLength = $saveValue.bodyLength
  thumbnailStatus = $thumbnailStatus
  thumbnailPath = $thumbnailPath
  transferPage = [string]$transferPath
  bodyPath = [string](Resolve-Path -LiteralPath $bodyPath)
}
