# AI pundit proxy — Cloudflare Worker

Прокси, который держит ключ Groq на сервере. Приложение (`GroqLLMClient`) ходит на
`POST /chat`, воркер вызывает Groq и возвращает `{ reply }`.

Воркер: **winter-resonance-bac4.harley-6.workers.dev**
Код: [`worker.js`](./worker.js)

## Деплой через дашборд (как сейчас)

1. Открой воркер `winter-resonance-bac4` → вкладка **Edit code**.
2. Полностью замени содержимое `worker.js` на код из [`worker.js`](./worker.js) и нажми **Deploy**.
3. **Settings → Variables and Secrets** → добавь два секрета (тип **Secret**):
   - `GROQ_API_KEY` — ключ с https://console.groq.com (бесплатный тариф есть).
   - `CLIENT_SECRET` — то же значение, что в приложении (см. ниже).
   - (опц.) `MODEL` — если дефолтная модель устареет; актуальные id: https://console.groq.com/docs/models
4. **Deploy** ещё раз, чтобы секреты применились.

## Значения для этого проекта

| Где | Значение |
|-----|----------|
| `workerBaseURL` (в приложении) | `https://winter-resonance-bac4.harley-6.workers.dev` |
| `CLIENT_SECRET` (в Cloudflare **и** в приложении) | `sadhiaushduhasuhsiadufhiydfiwar7ry2dfkjadsfuhy37y42yruwhsfuhs` |
| `GROQ_API_KEY` (только в Cloudflare) | *вставь свой ключ Groq* |

> ⚠️ `CLIENT_SECRET` и ключ Groq — секреты. Не коммить их в публичный репозиторий.
> В приложении они лежат в `SoccerBracket/SoccerBracket/Services/Secrets.swift`,
> который уже в `.gitignore`. Уже прописаны туда.

## Проверка

```bash
curl -X POST https://winter-resonance-bac4.harley-6.workers.dev/chat \
  -H "Content-Type: application/json" \
  -H "X-Client-Secret: sadhiaushduhasuhsiadufhiydfiwar7ry2dfkjadsfuhy37y42yruwhsfuhs" \
  -d '{"messages":[{"role":"user","content":"Say hi in 3 words"}],"temperature":0.8,"maxTokens":40}'
```

Ожидаемо: `{"reply":"..."}`.
- `401` — не совпал `CLIENT_SECRET`.
- `502` + `detail` — проблема с `GROQ_API_KEY` или моделью.
- `429` — лимит Groq; приложение само откатится на офлайн-стаб.

## Альтернатива: деплой через Wrangler (CLI)

```bash
npm i -g wrangler
wrangler login
# в этой папке:
wrangler deploy worker.js --name winter-resonance-bac4
wrangler secret put GROQ_API_KEY    # вставит ключ Groq
wrangler secret put CLIENT_SECRET   # вставит client secret
```
