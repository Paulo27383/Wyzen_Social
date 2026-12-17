import express from "express";
import helmet from "helmet";
import { randomBytes } from "node:crypto";

const app = express();
app.use(helmet({ contentSecurityPolicy: false }));
app.use(express.json({ limit: "12kb" }));
app.use(express.urlencoded({ extended: false, limit: "12kb" }));

const PORT = Number(process.env.PORT || 3000);
const PUBLIC_URL = (process.env.APP_PUBLIC_URL || ("http://localhost:" + PORT)).replace(/\/$/, "");
const TTL_MS = 60 * 60 * 1000;
const sessions = new Map();
const allowed = new Set(["social", "chat", "store", "video", "photos"]);

function cleanExpired() {
  const now = Date.now();
  for (const [id, session] of sessions) if (session.expiresAt <= now) sessions.delete(id);
}

app.get("/health", (_req, res) => res.json({ ok: true, service: "WYZEN FORM LAB" }));

app.post("/api/sessions", (req, res) => {
  cleanExpired();
  const template = String(req.body?.template || "");
  if (!allowed.has(template)) return res.status(400).json({ error: "Modelo inválido." });
  const id = randomBytes(18).toString("hex");
  const expiresAt = Date.now() + TTL_MS;
  sessions.set(id, { template, createdAt: Date.now(), expiresAt, submissions: [] });
  res.status(201).json({ id, url: PUBLIC_URL + "/f/" + id, expiresAt: new Date(expiresAt).toISOString() });
});

app.get("/f/:id", (req, res) => {
  cleanExpired();
  const session = sessions.get(req.params.id);
  if (!session) return res.status(404).send("Este link expirou ou não existe.");
  const titles = { social: "Feed social de demonstração", photos: "Galeria de fotos de demonstração", chat: "Mensagens de demonstração", store: "Loja de demonstração", video: "Vídeos curtos de demonstração" };
  res.type("html").send(`<!doctype html><html lang="pt"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>WYZEN FORM LAB</title><style>body{font:16px system-ui;background:#10131b;color:#f4f6fb;padding:24px}main{max-width:480px;margin:7vh auto;background:#1c2230;padding:24px;border-radius:18px}.notice{background:#43351b;color:#ffe5a3;padding:12px;border-radius:10px}label{display:block;margin:16px 0 6px}input,textarea{box-sizing:border-box;width:100%;padding:12px;border-radius:9px;border:1px solid #596176;background:#101722;color:white}button{margin-top:18px;padding:13px;border:0;border-radius:9px;background:#8996ff;font-weight:700}</style><main><p class="notice"><b>AMBIENTE DE TESTE</b><br>Esta demonstração não é um serviço oficial.</p><h1>${titles[session.template]}</h1><p>Modelo visual independente inspirado numa categoria de aplicação. Não representa um serviço oficial. Partilhe apenas dados fictícios ou de teste que aceita enviar.</p><form method="post" action="/f/${req.params.id}/submit"><label>Email de teste (opcional)</label><input name="email" type="email" maxlength="160" autocomplete="off"><label>Telefone de teste (opcional)</label><input name="phone" type="tel" maxlength="40" autocomplete="off"><label>Mensagem de teste (opcional)</label><textarea name="message" maxlength="500"></textarea><label><input required type="checkbox" name="consent" value="yes"> Aceito enviar estes dados de teste.</label><button>Enviar dados de teste</button></form><p>Submissões eliminadas após 1 hora. Nunca introduza palavras-passe.</p></main></html>`);
});

app.post("/f/:id/submit", (req, res) => {
  cleanExpired();
  const session = sessions.get(req.params.id);
  if (!session) return res.status(404).send("Sessão expirada.");
  if (req.body?.consent !== "yes") return res.status(400).send("É necessário aceitar o aviso.");
  session.submissions.push({
    email: String(req.body.email || "").trim().slice(0, 160),
    phone: String(req.body.phone || "").trim().slice(0, 40),
    message: String(req.body.message || "").trim().slice(0, 500),
    submittedAt: new Date().toISOString()
  });
  res.type("html").send("<h2>Teste enviado</h2><p>Os dados de teste foram recebidos.</p>");
});

app.get("/api/sessions/:id", (req, res) => {
  cleanExpired();
  const s = sessions.get(req.params.id);
  if (!s) return res.status(404).json({ error: "Sessão inexistente ou expirada." });
  res.json({ id: req.params.id, template: s.template, createdAt: new Date(s.createdAt).toISOString(), expiresAt: new Date(s.expiresAt).toISOString(), submissions: s.submissions });
});

app.delete("/api/sessions/:id", (req, res) => {
  const deleted = sessions.delete(req.params.id);
  res.status(deleted ? 200 : 404).json({ deleted });
});

if (process.env.NODE_ENV !== "test") app.listen(PORT, () => console.log("WYZEN FORM LAB API on port " + PORT));
export default app;