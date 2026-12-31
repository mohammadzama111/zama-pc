#!/usr/bin/env python3
"""pc-bot - Telegram se PC control.

Phone se message bhejo -> ye bot command chalata hai (pc ke andar) -> jawab wapas.

Chalane ka tareeqa:
    export PC_BOT_TOKEN=123456:ABC...      # @BotFather se
    export PC_BOT_OWNER=123456789          # tumhara Telegram user id (bot /id se batayega)
    python3 pc-bot.py

Sirf owner ke messages chalte hain. Token kabhi repo me nahi.
"""
import json
import os
import subprocess
import sys
import time
import urllib.parse
import urllib.request

TOKEN = os.environ.get("PC_BOT_TOKEN", "").strip()
OWNER = os.environ.get("PC_BOT_OWNER", "").strip()
PC = os.environ.get("PC_BIN", "pc")
API = f"https://api.telegram.org/bot{TOKEN}"

HELP = """Zama PC bot

/start - ye message
/id - tumhara telegram id (PC_BOT_OWNER me daalo)
/status - PC zinda hai?
<koi bhi command> - pc ke andar chalega

Example: apt-get install -y cowsay && cowsay hi
"""


def call(method, **params):
    data = urllib.parse.urlencode(params).encode()
    req = urllib.request.Request(f"{API}/{method}", data=data)
    with urllib.request.urlopen(req, timeout=70) as r:
        return json.load(r)


def send(chat_id, text):
    text = text if len(text) <= 3800 else text[:3800] + "\n... (kaata gaya)"
    try:
        call("sendMessage", chat_id=chat_id, text=text, parse_mode="")
    except Exception as e:
        print("send fail:", e, file=sys.stderr)


def run(cmd):
    try:
        p = subprocess.run([PC, cmd], capture_output=True, text=True, timeout=600)
        out = (p.stdout or "") + (("\n[stderr]\n" + p.stderr) if p.stderr else "")
        return (out.strip() or "(koi output nahi)") + f"\n--- exit {p.returncode}"
    except subprocess.TimeoutExpired:
        return "10 minute me khatam nahi hua - band kar diya"
    except Exception as e:
        return f"error: {e}"


def main():
    if not TOKEN:
        sys.exit("PC_BOT_TOKEN set karo (BotFather se)")
    print("pc-bot chalu. owner =", OWNER or "(koi bhi /id bhej sakta hai, pehle set karo)")
    offset = 0
    while True:
        try:
            res = call("getUpdates", timeout=50, offset=offset)
        except Exception as e:
            print("poll error:", e, file=sys.stderr)
            time.sleep(5)
            continue
        for upd in res.get("result", []):
            offset = upd["update_id"] + 1
            msg = upd.get("message") or {}
            chat_id = (msg.get("chat") or {}).get("id")
            user_id = str((msg.get("from") or {}).get("id", ""))
            text = (msg.get("text") or "").strip()
            if not chat_id or not text:
                continue
            if OWNER and user_id != OWNER:
                send(chat_id, "Ye bot kisi aur ke liye nahi hai.")
                continue
            if text in ("/start", "/help"):
                send(chat_id, HELP)
                continue
            if text == "/id":
                send(chat_id, f"tumhara id: {user_id}\nPC_BOT_OWNER={user_id}")
                continue
            if text == "/status":
                send(chat_id, run("id -u; . /etc/os-release; echo $PRETTY_NAME; uptime"))
                continue
            send(chat_id, "chal raha hai: " + text[:80])
            send(chat_id, run(text))


if __name__ == "__main__":
    main()
