#!/usr/bin/env python3
"""Envío de informes ClaimAR por Telegram (salida únicamente).

Uso:
  export TELEGRAM_BOT_TOKEN="..."   # nunca lo commitees
  python bot.py --chat-id <id> --file informe.txt
  python bot.py --chat-id <id> --text "mensaje"

Solo ENVÍA informes a un chat indicado. No escucha ni responde mensajes
(el bot no da acceso/control a terceros; el token debe mantenerse privado).
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import urllib.parse
import urllib.request

API = "https://api.telegram.org/bot{token}/{method}"


def call(token: str, method: str, data: dict) -> dict:
    url = API.format(token=token, method=method)
    body = urllib.parse.urlencode(data).encode()
    req = urllib.request.Request(url, data=body)
    with urllib.request.urlopen(req, timeout=20) as r:
        return json.loads(r.read().decode())


def send_message(token: str, chat_id: str, text: str) -> dict:
    return call(token, "sendMessage", {"chat_id": chat_id, "text": text, "parse_mode": "Markdown"})


def main() -> int:
    parser = argparse.ArgumentParser(description="Envía un informe ClaimAR por Telegram")
    parser.add_argument("--chat-id", required=True, help="ID del chat destino")
    parser.add_argument("--text", help="Texto del informe a enviar")
    parser.add_argument("--file", help="Archivo con el texto del informe")
    parser.add_argument("--token", default=os.environ.get("TELEGRAM_BOT_TOKEN"), help="Token (o TELEGRAM_BOT_TOKEN)")
    args = parser.parse_args()

    if not args.token:
        print("Falta el token. Define TELEGRAM_BOT_TOKEN o usa --token.", file=sys.stderr)
        return 2

    text = args.text
    if args.file:
        text = open(args.file, encoding="utf-8").read()
    if not text:
        print("Falta --text o --file.", file=sys.stderr)
        return 2

    res = send_message(args.token, args.chat_id, text)
    print(json.dumps(res, ensure_ascii=False, indent=2))
    return 0 if res.get("ok") else 1


if __name__ == "__main__":
    raise SystemExit(main())
