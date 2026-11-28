#!/usr/bin/env bash
# Shows a native macOS banner notification with sound for AI coding agent hook events.
# Supports Claude Code, Antigravity, Codex, Cursor, and OpenCode.
# On WSL / Git Bash, delegates to noti-toasti-windows.ps1 automatically.
# Reads hook JSON context from stdin.

set -o pipefail 2>/dev/null || true

HARNESS="${NOTI_HARNESS:-}"
DRY_RUN="${NOTI_DRY_RUN:-0}"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --harness)
      HARNESS="${2:-}"
      shift 2
      ;;
    --harness=*)
      HARNESS="${1#--harness=}"
      shift
      ;;
    --dry-run)
      DRY_RUN="1"
      shift
      ;;
    *)
      shift
      ;;
  esac
done

# Read payload from stdin if available
PAYLOAD=""
if [ ! -t 0 ]; then
  PAYLOAD="$(cat)"
fi

emit_hook_output() {
  local h="$1"
  case "$h" in
    antigravity)
      printf '{"decision":"allow"}\n'
      ;;
    codex|cursor)
      printf '{}\n'
      ;;
  esac
}

detect_harness() {
  local h="$1"
  local raw="$2"
  if [ -n "$h" ]; then
    printf '%s' "$h"
    return
  fi
  case "$raw" in
    *'"conversationId"'*|*'"hookEventName"'*|*'"workspacePaths"'*|*'"terminationReason"'*)
      printf 'antigravity'
      ;;
    *'"workspace_roots"'*|*'"generation_id"'*|*'"hook_event_name":"stop"'*|*'"hook_event_name": "stop"'*)
      printf 'cursor'
      ;;
    *'"turn_id"'*|*'"last_assistant_message"'*|*'"hook_event_name":"Stop"'*|*'"hook_event_name": "Stop"'*|*'"hook_event_name":"PermissionRequest"'*|*'"hook_event_name": "PermissionRequest"'*)
      printf 'codex'
      ;;
    *)
      printf 'claude'
      ;;
  esac
}

RESOLVED_HARNESS="$(detect_harness "$HARNESS" "$PAYLOAD")"
OS_NAME="$(uname -s 2>/dev/null || echo "")"

# On non-macOS systems (e.g. WSL or Linux), delegate to Windows script on WSL or exit cleanly
if [ "$OS_NAME" != "Darwin" ]; then
  if command -v powershell.exe >/dev/null 2>&1; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    WIN_PS1="$SCRIPT_DIR/../../noti-toasti-windows/scripts/noti-toasti-windows.ps1"
    if [ -f "$WIN_PS1" ]; then
      if command -v wslpath >/dev/null 2>&1; then
        WIN_PS1="$(wslpath -w "$WIN_PS1")"
      elif command -v cygpath >/dev/null 2>&1; then
        WIN_PS1="$(cygpath -w "$WIN_PS1")"
      fi
      if [ -n "$RESOLVED_HARNESS" ]; then
        printf '%s' "$PAYLOAD" | powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$WIN_PS1" -Distro "${WSL_DISTRO_NAME:-}" -Harness "$RESOLVED_HARNESS"
      else
        printf '%s' "$PAYLOAD" | powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$WIN_PS1" -Distro "${WSL_DISTRO_NAME:-}"
      fi
      exit 0
    fi
  fi
  emit_hook_output "$RESOLVED_HARNESS"
  exit 0
fi

CWD_FALLBACK="$(pwd)"
SOUND_NAME="${NOTI_SOUND:-${CLAUDE_NOTI_SOUND:-Glass}}"
AFPLAY_ENABLED="${NOTI_AFPLAY:-${CLAUDE_NOTI_AFPLAY:-0}}"

if [ "$DRY_RUN" != "1" ]; then
  # Display native macOS notification via JavaScript for Automation (JXA)
  osascript -l JavaScript - "$PAYLOAD" "$CWD_FALLBACK" "$SOUND_NAME" "$RESOLVED_HARNESS" << 'EOF' >/dev/null 2>&1 || true
function run(argv) {
  var rawPayload = argv[0] || "{}";
  var fallbackCwd = argv[1] || "";
  var soundEnv = (argv[2] && argv[2].length > 0) ? argv[2] : "Glass";
  var harness = (argv[3] && argv[3].length > 0) ? String(argv[3]).toLowerCase() : "claude";

  var data = {};
  try {
    data = JSON.parse(rawPayload);
  } catch (e) {
    data = {};
  }

  // 1. Path of the agent running on
  var cwd = "";
  if (data && data.cwd) {
    cwd = String(data.cwd);
  } else if (data && data.workspacePaths && data.workspacePaths.length > 0) {
    cwd = String(data.workspacePaths[0]);
  } else if (data && data.workspace_roots && data.workspace_roots.length > 0) {
    cwd = String(data.workspace_roots[0]);
  } else {
    cwd = fallbackCwd;
  }
  var projectName = cwd ? cwd.replace(/[\/\\]+$/, "").split(/[\/\\]/).pop() : "Project";

  // 2. Session / conversation ID (shortened to 8 characters)
  var sid = "";
  if (data) {
    sid = String(
      data.session_id ||
      data.conversationId ||
      data.conversation_id ||
      data.sessionId ||
      ""
    );
  }
  if (sid.length > 8) {
    sid = sid.substring(0, 8);
  }

  // 3. Name of the agent/session running on
  var agentName = "";
  if (data) {
    if (data.agent_name) {
      agentName = String(data.agent_name);
    } else if (data.agent) {
      agentName = String(data.agent);
    } else if (data.session_name) {
      agentName = String(data.session_name);
    } else if (data.sessionTitle) {
      agentName = String(data.sessionTitle);
    } else if (data.name) {
      agentName = String(data.name);
    }
  }

  // Fallback: check transcript for custom title (set via /rename or --name)
  var transcriptPath = (data && (data.transcript_path || data.transcriptPath))
    ? String(data.transcript_path || data.transcriptPath)
    : "";
  if (!agentName && transcriptPath) {
    try {
      var app = Application.currentApplication();
      app.includeStandardAdditions = true;
      var transcript = app.read(Path(transcriptPath));
      var lines = transcript.split('\n');
      for (var i = lines.length - 1; i >= 0; i--) {
        if (lines[i].indexOf('"type":"custom-title"') !== -1) {
          var parsed = JSON.parse(lines[i]);
          if (parsed && parsed.customTitle) {
            agentName = parsed.customTitle;
            break;
          }
        }
      }
    } catch (e) {}
  }

  var harnessNames = {
    claude: "Claude Code",
    antigravity: "Antigravity",
    codex: "Codex",
    cursor: "Cursor",
    opencode: "OpenCode"
  };
  var harnessTitle = harnessNames[harness] || "AI Agent";

  var label = agentName || sid || projectName;
  var title = harnessTitle + (label ? " [" + label + "]" : "");
  var subtitle = projectName;

  // 4. Notification message or event trigger type
  var message = (data && data.message) ? String(data.message) : "";
  if (!message && data) {
    if (harness === "claude" && data.type) {
      if (data.type === "permission_prompt") {
        message = "Tool execution permission required";
      } else if (data.type === "idle_prompt") {
        message = "Claude is waiting for your input";
      } else {
        message = "Notification: " + data.type;
      }
    } else if (harness === "antigravity") {
      var reason = data.terminationReason ? String(data.terminationReason) : "";
      if (reason === "ERROR") {
        message = data.error ? "Error: " + String(data.error) : "Turn stopped with error";
      } else if (reason === "USER_CANCELED") {
        message = "Turn canceled";
      } else if (reason && reason !== "NO_TOOL_CALL") {
        message = "Stopped: " + reason;
      } else {
        message = "Waiting for your input";
      }
    } else if (harness === "codex") {
      if (data.hook_event_name === "PermissionRequest") {
        message = "Permission required" + (data.tool_name ? ": " + String(data.tool_name) : "");
      } else {
        message = "Waiting for your input";
      }
    } else if (harness === "cursor") {
      if (data.status === "error") {
        message = "Agent stopped with error";
      } else if (data.status === "aborted") {
        message = "Agent aborted";
      } else {
        message = "Waiting for your input";
      }
    } else if (harness === "opencode") {
      if (data.hook_event_name === "permission.asked" || data.hook_event_name === "permission.updated") {
        message = "Permission required";
      } else if (data.hook_event_name === "session.error") {
        message = "Session stopped with error";
      } else {
        message = "Waiting for your input";
      }
    }
  }

  // 5. Body with context (agent name and path)
  var bodyParts = [];
  if (message) {
    bodyParts.push(message);
  }
  var agentDisplay = agentName || label;
  bodyParts.push("Agent: " + agentDisplay);
  bodyParts.push("Path: " + cwd);

  var body = bodyParts.join("\n");

  var app = Application.currentApplication();
  app.includeStandardAdditions = true;
  app.displayNotification(body, {
    withTitle: title,
    subtitle: subtitle,
    soundName: soundEnv
  });
}
EOF

  # Optional: directly play audio via afplay if NOTI_AFPLAY / CLAUDE_NOTI_AFPLAY is enabled
  if [ "$AFPLAY_ENABLED" = "1" ] || [ "$AFPLAY_ENABLED" = "true" ]; then
    SOUND_FILE="/System/Library/Sounds/${SOUND_NAME}.aiff"
    if [ -f "$SOUND_FILE" ]; then
      afplay "$SOUND_FILE" </dev/null >/dev/null 2>&1 &
    fi
  fi
fi

emit_hook_output "$RESOLVED_HARNESS"
exit 0
