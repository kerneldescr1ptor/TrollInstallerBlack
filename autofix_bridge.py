#!/usr/bin/env python3
"""Local bridge: device log -> OpenCode session prompt -> autofix."""

import glob
import hashlib
import json
import os
import subprocess
import threading
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = r"C:\dev\TID-Rebuild\TheosWin"
LOG_DIR = os.path.join(ROOT, "device_logs")
WORKSPACE = r"C:\Users\ПК\OneDrive\Документы\Default Project"
PORT = 8787


def find_cli():
    appdata = os.environ.get("APPDATA", "")
    base = os.path.join(appdata, "ai.opencode.desktop", "cli")
    candidates = sorted(glob.glob(os.path.join(base, "*", "opencode-cli.exe")))
    return candidates[-1] if candidates else "opencode"


def find_session_id(cli):
    env_id = os.environ.get("OPENCODE_SESSION_ID")
    if env_id:
        return env_id
    try:
        out = subprocess.check_output(
            [cli, "api", "get", "/api/session"],
            cwd=WORKSPACE,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        data = json.loads(out)
        sessions = data.get("data", [])
        for session in sessions:
            if "TrollInstallerBlack" in session.get("title", ""):
                return session["id"]
        return sessions[0]["id"]
    except Exception as exc:
        print("[bridge] session discovery failed:", exc)
        return "ses_ddd1a0208ffesWnbQTS9W3kCpz"


def send_prompt(log_path, log_text):
    cli = find_cli()
    session_id = find_session_id(cli)
    tail = log_text[-30000:]
    prompt = f"""AUTOFIX_BRIDGE: устройство прислало новый лог TrollInstallerBlack.

Полный лог: {log_path}
Последние строки лога:
```text
{tail}
```

Задача:
1. Проанализируй строки `[pe]`, `[lara]` и все сообщения об ошибках.
2. Если лог содержит `root acquired safely by direct ucred patch` И `Successfully installed TrollStore` — ничего не меняй, ответь коротко: `AUTOFIX: success, no changes`.
3. Иначе найди ПЕРВУЮ сломанную проверку или запись и внеси минимальный безопасный автофикс в `{ROOT}\\Sources\\PEBypass.m` (или тесно связанный файл, если причина вне PE).
4. ОБЯЗАТЕЛЬНО сохраняй предохранители: только iOS 17.0-17.3.1, валидация proc/proc_ro/ucred/label, readback. НЕ возвращай кражу ucred launchd и НЕ снимай версионный guard — это вызывало ребуты.
5. Пересобери через `C:\\msys64\\usr\\bin\\bash.exe -lc 'cd /c/dev/TID-Rebuild/TheosWin && bash build.sh'`, проверь `python verify_ipa.py packages/TrollInstallerBlack.ipa`, синхронизируй IPA/PEBypass.m/README.md в исходный проект и напиши, что именно исправлено и почему.
6. Если причина неоднозначна — не делай рискованный патч, напиши конкретный вопрос.
"""
    data = json.dumps({"text": prompt}, ensure_ascii=False)
    try:
        result = subprocess.run(
            [cli, "api", "post", f"/api/session/{session_id}/prompt", "--data", data],
            cwd=WORKSPACE,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=120,
        )
        print("[bridge] prompt sent to", session_id)
        if result.stdout:
            print(result.stdout.strip())
        if result.returncode != 0 and result.stderr:
            print("[bridge] cli stderr:", result.stderr.strip())
    except Exception as exc:
        print("[bridge] failed to send prompt:", exc)


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        path = self.path.split("?", 1)[0]
        if path != "/log":
            self.send_error(404)
            return

        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length)
        try:
            payload = json.loads(raw.decode("utf-8", "replace"))
            log_text = payload.get("log", "")
            source = payload.get("source", "unknown")
        except Exception:
            log_text = raw.decode("utf-8", "replace")
            source = "raw"

        os.makedirs(LOG_DIR, exist_ok=True)
        stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        saved = os.path.join(LOG_DIR, f"device_{stamp}.log")
        with open(saved, "w", encoding="utf-8", newline="") as handle:
            handle.write(log_text)
        latest = os.path.join(LOG_DIR, "device_latest.log")
        with open(latest, "w", encoding="utf-8", newline="") as handle:
            handle.write(log_text)

        digest = hashlib.sha256(log_text.encode("utf-8", "replace")).hexdigest()
        last_hash_path = os.path.join(LOG_DIR, "last_hash.txt")
        previous = ""
        if os.path.exists(last_hash_path):
            with open(last_hash_path, "r", encoding="utf-8") as handle:
                previous = handle.read().strip()
        with open(last_hash_path, "w", encoding="utf-8") as handle:
            handle.write(digest)

        dryrun = "dryrun=1" in self.path
        print(f"[bridge] received {len(log_text)} chars from {source} -> {saved}")
        if digest != previous and not dryrun:
            threading.Thread(target=send_prompt, args=(saved, log_text), daemon=True).start()
        elif dryrun:
            print("[bridge] dryrun: prompt not sent")

        body = json.dumps({"ok": True, "duplicate": digest == previous, "dryrun": dryrun}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print("[http]", fmt % args)


if __name__ == "__main__":
    os.makedirs(LOG_DIR, exist_ok=True)
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    print(f"[bridge] listening on 0.0.0.0:{PORT}; logs -> {LOG_DIR}")
    server.serve_forever()
