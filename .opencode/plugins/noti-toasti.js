import { spawn } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const PLUGIN_DIR = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(PLUGIN_DIR, "../..");
const MAC_SCRIPT = path.join(
  REPO_ROOT,
  "plugins/noti-toasti-mac/scripts/noti-toasti-mac.sh",
);
const WIN_SCRIPT = path.join(
  REPO_ROOT,
  "plugins/noti-toasti-windows/scripts/noti-toasti-windows.ps1",
);

function runWithPayload(cmd, args, payload, extraEnv = {}) {
  return new Promise((resolve) => {
    const child = spawn(cmd, args, {
      stdio: ["pipe", "ignore", "ignore"],
      env: { ...process.env, ...extraEnv },
    });
    child.on("error", () => resolve());
    child.on("close", () => resolve());
    child.stdin.end(payload);
  });
}

function showStandaloneMac(cwd, sid, message) {
  const projectName = path.basename(cwd.replace(/[\\/]+$/, "")) || "Project";
  const shortSid = sid ? String(sid).slice(0, 8) : "";
  const label = shortSid || projectName;
  const title = `OpenCode [${label}]`;
  const sound = process.env.NOTI_SOUND || process.env.CLAUDE_NOTI_SOUND || "Glass";
  const body = [message, `Agent: ${label}`, `Path: ${cwd}`]
    .filter(Boolean)
    .join("\n");

  const jxa = `function run(argv) {
  var app = Application.currentApplication();
  app.includeStandardAdditions = true;
  app.displayNotification(argv[2], { withTitle: argv[0], subtitle: argv[1], soundName: argv[3] });
}`;
  return runWithPayload(
    "osascript",
    ["-l", "JavaScript", "-e", jxa, title, projectName, body, sound],
    "",
  );
}

function showStandaloneWindows(cwd, sid, message) {
  const projectName = path.basename(cwd.replace(/[\\/]+$/, "")) || "Project";
  const shortSid = sid ? String(sid).slice(0, 8) : "";
  const label = shortSid || projectName;
  const title = `OpenCode [${label}]`;
  const body = `${message}\nAt ${projectName} (${cwd})`;

  const ps = `$ErrorActionPreference = 'SilentlyContinue'
Function Esc([string]$s) { [System.Security.SecurityElement]::Escape($s) }
$toastXml = '<toast><visual><binding template="ToastGeneric">' +
  "<text>$(Esc $env:NOTI_TITLE)</text><text>$(Esc $env:NOTI_BODY)</text>" +
  '</binding></visual><audio src="ms-winsoundevent:Notification.Default"/></toast>'
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType=WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType=WindowsRuntime] | Out-Null
$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$xml.LoadXml($toastXml)
$toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
$appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\\WindowsPowerShell\\v1.0\\powershell.exe'
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)`;

  return runWithPayload(
    "powershell.exe",
    ["-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", ps],
    "",
    { NOTI_TITLE: title, NOTI_BODY: body },
  );
}

function resolveNotificationMessage(event) {
  const props = event?.properties || event?.data || {};
  if (event?.type === "session.idle") {
    return "Waiting for your input";
  }
  if (event?.type === "session.error") {
    return "Session stopped with error";
  }
  if (event?.type === "permission.asked") {
    const perm = props.permission ? `: ${props.permission}` : "";
    return `Permission required${perm}`;
  }
  if (
    event?.type === "permission.updated" &&
    (props.status === "pending" || props.status === "asked")
  ) {
    const perm = props.permission ? `: ${props.permission}` : "";
    return `Permission required${perm}`;
  }
  return null;
}

export const NotiToastiPlugin = async ({ directory, worktree }) => {
  const cwd = directory || worktree || process.cwd();

  return {
    event: async ({ event }) => {
      const message = resolveNotificationMessage(event);
      if (!message) return;

      const props = event?.properties || event?.data || {};
      const sid = props.sessionID || props.sessionId || "";
      const payload = JSON.stringify({
        cwd,
        session_id: sid,
        session_name: props.title || props.sessionTitle || "",
        hook_event_name: event.type,
        message,
      });

      if (process.platform === "darwin") {
        if (fs.existsSync(MAC_SCRIPT)) {
          await runWithPayload(
            "bash",
            [MAC_SCRIPT, "--harness", "opencode"],
            payload,
          );
        } else {
          await showStandaloneMac(cwd, sid, message);
        }
      } else if (process.platform === "win32") {
        if (fs.existsSync(WIN_SCRIPT)) {
          await runWithPayload(
            "powershell.exe",
            [
              "-NoProfile",
              "-ExecutionPolicy",
              "Bypass",
              "-File",
              WIN_SCRIPT,
              "-Harness",
              "opencode",
            ],
            payload,
          );
        } else {
          await showStandaloneWindows(cwd, sid, message);
        }
      } else if (
        process.platform === "linux" &&
        process.env.WSL_DISTRO_NAME
      ) {
        if (fs.existsSync(MAC_SCRIPT)) {
          await runWithPayload(
            "bash",
            [MAC_SCRIPT, "--harness", "opencode"],
            payload,
          );
        } else {
          await showStandaloneWindows(cwd, sid, message);
        }
      }
    },
  };
};
