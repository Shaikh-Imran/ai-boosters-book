# Shows a Windows toast for AI coding agent hook events (Claude Code, Antigravity, Codex, Cursor, OpenCode).
# Reads hook JSON on stdin.
param(
  [string]$Distro = '',
  [string]$Harness = ''
)
$ErrorActionPreference = 'SilentlyContinue'

if (-not $Distro -and $env:WSL_DISTRO_NAME) {
  $Distro = [string]$env:WSL_DISTRO_NAME
}

$raw = ''
try {
  if ([Console]::IsInputRedirected) {
    $raw = [Console]::In.ReadToEnd()
  }
} catch {}

$data = $null
if ($raw) {
  try { $data = $raw | ConvertFrom-Json } catch {}
}

$resolvedHarness = if ($Harness) { $Harness.ToLowerInvariant() } else { '' }
if (-not $resolvedHarness -and $data) {
  if ($null -ne $data.conversationId -or $null -ne $data.hookEventName -or $null -ne $data.workspacePaths -or $null -ne $data.terminationReason) {
    $resolvedHarness = 'antigravity'
  } elseif ($data.hook_event_name -ceq 'stop' -or $null -ne $data.workspace_roots -or $null -ne $data.generation_id) {
    $resolvedHarness = 'cursor'
  } elseif ($data.hook_event_name -ceq 'Stop' -or $data.hook_event_name -ceq 'PermissionRequest' -or $null -ne $data.turn_id -or $null -ne $data.last_assistant_message) {
    $resolvedHarness = 'codex'
  }
}
if (-not $resolvedHarness) {
  $resolvedHarness = 'claude'
}

$cwd = ''
if ($data -and $data.cwd) {
  $cwd = [string]$data.cwd
} elseif ($data -and $data.workspacePaths -and $data.workspacePaths.Count -gt 0) {
  $cwd = [string]$data.workspacePaths[0]
} elseif ($data -and $data.workspace_roots -and $data.workspace_roots.Count -gt 0) {
  $cwd = [string]$data.workspace_roots[0]
} else {
  $cwd = (Get-Location).Path
}
$projectName = Split-Path -Leaf $cwd.TrimEnd('\', '/')
if (-not $projectName) { $projectName = 'Project' }

$sid = ''
if ($data) {
  if ($data.session_id) { $sid = [string]$data.session_id }
  elseif ($data.conversationId) { $sid = [string]$data.conversationId }
  elseif ($data.conversation_id) { $sid = [string]$data.conversation_id }
  elseif ($data.sessionId) { $sid = [string]$data.sessionId }
}
if ($sid.Length -gt 8) { $sid = $sid.Substring(0, 8) }

# Session/agent name resolution with transcript custom-title fallback
$sessionName = ''
if ($data) {
  if ($data.agent_name) { $sessionName = [string]$data.agent_name }
  elseif ($data.agent) { $sessionName = [string]$data.agent }
  elseif ($data.session_name) { $sessionName = [string]$data.session_name }
  elseif ($data.sessionTitle) { $sessionName = [string]$data.sessionTitle }
  elseif ($data.name) { $sessionName = [string]$data.name }
}

$tp = ''
if (-not $sessionName -and $data) {
  if ($data.transcript_path) { $tp = [string]$data.transcript_path }
  elseif ($data.transcriptPath) { $tp = [string]$data.transcriptPath }
  # Under WSL the payload holds a Linux path; map it to the \\wsl.localhost share so Windows can read it.
  if ($Distro -and $tp -and $tp.StartsWith('/')) {
    $tp = "\\wsl.localhost\$Distro" + $tp.Replace('/', '\')
  }
}
if (-not $sessionName -and $tp -and (Test-Path -LiteralPath $tp)) {
  $m = Select-String -LiteralPath $tp -Pattern '"type":"custom-title"' -SimpleMatch | Select-Object -Last 1
  if ($m) { try { $sessionName = [string]($m.Line | ConvertFrom-Json).customTitle } catch {} }
}

$harnessNames = @{
  'claude'      = 'Claude Code'
  'antigravity' = 'Antigravity'
  'codex'       = 'Codex'
  'cursor'      = 'Cursor'
  'opencode'    = 'OpenCode'
}
$harnessTitle = if ($harnessNames.ContainsKey($resolvedHarness)) { $harnessNames[$resolvedHarness] } else { 'AI Agent' }

$label = if ($sessionName) { $sessionName } elseif ($sid) { $sid } else { $projectName }
$title = "$harnessTitle" + $(if ($label) { " [$label]" } else { '' })

$message = if ($data -and $data.message) { [string]$data.message } else { '' }
if (-not $message -and $data) {
  if ($resolvedHarness -eq 'antigravity') {
    $reason = if ($data.terminationReason) { [string]$data.terminationReason } else { '' }
    if ($reason -eq 'ERROR') {
      $message = if ($data.error) { "Error: $($data.error)" } else { 'Turn stopped with error' }
    } elseif ($reason -eq 'USER_CANCELED') {
      $message = 'Turn canceled'
    } elseif ($reason -and $reason -ne 'NO_TOOL_CALL') {
      $message = "Stopped: $reason"
    } else {
      $message = 'Waiting for your input'
    }
  } elseif ($resolvedHarness -eq 'codex') {
    if ($data.hook_event_name -eq 'PermissionRequest') {
      $message = 'Permission required' + $(if ($data.tool_name) { ": $($data.tool_name)" } else { '' })
    } else {
      $message = 'Waiting for your input'
    }
  } elseif ($resolvedHarness -eq 'cursor') {
    if ($data.status -eq 'error') {
      $message = 'Agent stopped with error'
    } elseif ($data.status -eq 'aborted') {
      $message = 'Agent aborted'
    } else {
      $message = 'Waiting for your input'
    }
  } elseif ($resolvedHarness -eq 'opencode') {
    if ($data.hook_event_name -eq 'permission.asked' -or $data.hook_event_name -eq 'permission.updated') {
      $message = 'Permission required'
    } elseif ($data.hook_event_name -eq 'session.error') {
      $message = 'Session stopped with error'
    } else {
      $message = 'Waiting for your input'
    }
  } elseif ($data.type) {
    if ($data.type -eq 'permission_prompt') {
      $message = 'Tool execution permission required'
    } elseif ($data.type -eq 'idle_prompt') {
      $message = 'Claude is waiting for your input'
    } else {
      $message = "Notification: $($data.type)"
    }
  }
}

$body = if ($message) {
  "$message`nAt $projectName ($cwd)"
} else {
  "$harnessTitle At $projectName ($cwd)"
}

Function Esc([string]$s) { [System.Security.SecurityElement]::Escape($s) }

$toastXml = '<toast><visual><binding template="ToastGeneric">' +
    "<text>$(Esc $title)</text><text>$(Esc $body)</text>" +
    '</binding></visual><audio src="ms-winsoundevent:Notification.Default"/></toast>'

[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType=WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType=WindowsRuntime] | Out-Null
$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$xml.LoadXml($toastXml)
$toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
$appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)

switch ($resolvedHarness) {
  'antigravity' { Write-Output '{"decision":"allow"}' }
  'codex'       { Write-Output '{}' }
  'cursor'      { Write-Output '{}' }
}

exit 0
