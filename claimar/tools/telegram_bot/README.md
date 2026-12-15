# Bot de Telegram – ClaimAR (solo envío de informes)

Bot: `@ClaimAR_bot`. Uso limitado a **enviar informes** a un chat (sin modo escucha ni respuestas a terceros).

## Seguridad
- **Nunca** commitees ni compartas el token. Quien tenga el token controla el bot.
- Si el token se expuso, regénéralo en @BotFather: `/revoke`.
- El token se lee solo de la variable de entorno `TELEGRAM_BOT_TOKEN`.

## Enviar un informe
```bash
export TELEGRAM_BOT_TOKEN="TU_TOKEN"   # no lo guardes en el repo
python3 tools/telegram_bot/bot.py --chat-id <CHAT_ID> --file informe.txt
# o
python3 tools/telegram_bot/bot.py --chat-id <CHAT_ID> --text "texto del informe"
```

`<CHAT_ID>` es el chat donde se publica el informe (tu usuario o un grupo). El script solo hace `sendMessage`; no procesa mensajes entrantes.
