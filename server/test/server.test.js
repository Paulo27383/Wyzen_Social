import test from "node:test";
import assert from "node:assert/strict";
process.env.NODE_ENV = "test";
const { default: app } = await import("../src/server.js");

async function withServer(fn) {
  const server = app.listen(0);
  await new Promise(resolve => server.once("listening", resolve));
  try { await fn("http://127.0.0.1:" + server.address().port); }
  finally { await new Promise(resolve => server.close(resolve)); }
}

test("health endpoint", async () => withServer(async base => {
  const r = await fetch(base + "/health");
  assert.equal(r.status, 200);
  assert.equal((await r.json()).ok, true);
}));

test("creates a transparent test page and accepts consented test data", async () => withServer(async base => {
  const created = await fetch(base + "/api/sessions", { method: "POST", headers: {"content-type":"application/json"}, body: JSON.stringify({template:"social"}) });
  assert.equal(created.status, 201);
  const {id} = await created.json();
  const page = await (await fetch(base + "/f/" + id)).text();
  assert.match(page, /AMBIENTE DE TESTE/);
  assert.match(page, /Nunca introduza palavras-passe/);
  const submitted = await fetch(base + "/f/" + id + "/submit", {method:"POST",headers:{"content-type":"application/x-www-form-urlencoded"},body:new URLSearchParams({consent:"yes",email:"tester@example.invalid",message:"Teste"})});
  assert.equal(submitted.status, 200);
  const data = await (await fetch(base + "/api/sessions/" + id)).json();
  assert.equal(data.submissions.length, 1);
  assert.equal(data.submissions[0].email, "tester@example.invalid");
}));

test("rejects unsupported templates", async () => withServer(async base => {
  const r = await fetch(base + "/api/sessions", {method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({template:"brand-login"})});
  assert.equal(r.status, 400);
}));