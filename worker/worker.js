/**
 * The Bracket Times — AI pundit proxy (Cloudflare Worker).
 *
 * Держит ключ Groq на сервере. Приложение зовёт POST /chat.
 * Контракт совпадает с GroqLLMClient в приложении:
 *   запрос:  POST /chat, заголовок X-Client-Secret, тело { messages, temperature, maxTokens }
 *   ответ:   { reply: "..." }  (на ошибке — не-200 + { error })
 *
 * Секреты (Worker → Settings → Variables and Secrets, тип Secret):
 *   GROQ_API_KEY   — ключ Groq (gsk_...), бери на https://console.groq.com
 *   CLIENT_SECRET  — должен совпадать с Secrets.workerClientSecret в приложении
 * Опционально:
 *   MODEL          — id модели Groq (по умолчанию llama-3.3-70b-versatile)
 */

const GROQ_URL = "https://api.groq.com/openai/v1/chat/completions";

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    // Обслуживаем только POST /chat
    if (request.method !== "POST" || url.pathname !== "/chat") {
      return json({ error: "Not found" }, 404);
    }

    // Проверка общего секрета
    if (!env.CLIENT_SECRET || request.headers.get("X-Client-Secret") !== env.CLIENT_SECRET) {
      return json({ error: "Unauthorized" }, 401);
    }
    if (!env.GROQ_API_KEY) {
      return json({ error: "Server not configured" }, 500);
    }

    // Разбор тела от приложения: { messages, temperature, maxTokens }
    let payload;
    try {
      payload = await request.json();
    } catch {
      return json({ error: "Bad JSON" }, 400);
    }
    const messages = Array.isArray(payload?.messages) ? payload.messages : null;
    if (!messages || messages.length === 0) {
      return json({ error: "messages required" }, 400);
    }
    const temperature = clamp(Number(payload.temperature ?? 0.8), 0, 2);
    const maxTokens = clamp(parseInt(payload.maxTokens ?? 160, 10), 1, 400);

    // Прокси к Groq
    let groqRes;
    try {
      groqRes = await fetch(GROQ_URL, {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${env.GROQ_API_KEY}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          model: env.MODEL || "llama-3.3-70b-versatile",
          messages,
          temperature,
          max_tokens: maxTokens,
        }),
      });
    } catch {
      return json({ error: "Upstream unreachable" }, 502);
    }

    // Пробрасываем 429, чтобы приложение откатилось на офлайн-стаб
    if (groqRes.status === 429) {
      return json({ error: "Rate limited" }, 429);
    }
    if (!groqRes.ok) {
      const detail = await groqRes.text().catch(() => "");
      return json({ error: "Upstream error", detail: detail.slice(0, 500) }, 502);
    }

    const data = await groqRes.json().catch(() => null);
    const reply = data?.choices?.[0]?.message?.content?.trim();
    if (!reply) {
      return json({ error: "Empty reply" }, 502);
    }

    // Приложение декодирует { reply }
    return json({ reply });
  },
};

function json(obj, status = 200) {
  return new Response(JSON.stringify(obj), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

function clamp(n, lo, hi) {
  if (Number.isNaN(n)) return lo;
  return Math.min(hi, Math.max(lo, n));
}
