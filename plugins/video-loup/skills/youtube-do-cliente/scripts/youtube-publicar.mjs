#!/usr/bin/env node
// Envio de vídeo ao YouTube (YouTube Data API v3) a partir de uma pasta com publicacao.json.
// Sem dependências: só Node 18+. Segredos ficam FORA da pasta do site, uma pasta por site:
//   <pasta do usuário>/.loup-youtube/<site>/client_secret.json  (baixado do Google Cloud)
//   <pasta do usuário>/.loup-youtube/<site>/token.json          (criado por "auth")
//
// Uso:
//   node youtube-publicar.mjs auth --site=<site>
//   node youtube-publicar.mjs publicar <pasta> --site=<site> --simular
//   node youtube-publicar.mjs publicar <pasta> --site=<site>
// Opções do publicar: --simular, --forcar (envia de novo mesmo com resultado anterior), --confirmo-publico
// Sem --site, usa LOUP_YT_DIR (se existir) ou <pasta do usuário>/.loup-youtube.

import fs from "node:fs";
import path from "node:path";
import os from "node:os";
import http from "node:http";
import crypto from "node:crypto";
import { exec } from "node:child_process";

const SITE = (process.argv.find((a) => a.startsWith("--site=")) || "").slice(7).toLowerCase().replace(/[^a-z0-9.-]/g, "");
const DIR = SITE ? path.join(os.homedir(), ".loup-youtube", SITE) : process.env.LOUP_YT_DIR || path.join(os.homedir(), ".loup-youtube");
const CLIENT_FILE = path.join(DIR, "client_secret.json");
const TOKEN_FILE = path.join(DIR, "token.json");
const SCOPES = [
  "https://www.googleapis.com/auth/youtube.upload",
  "https://www.googleapis.com/auth/youtube.force-ssl",
].join(" ");

const die = (msg) => {
  console.error("\nERRO: " + msg + "\n");
  process.exit(1);
};
const readJson = (f) => JSON.parse(fs.readFileSync(f, "utf8"));

// ---------------------------------------------------------------- autorização
function loadClient() {
  if (!fs.existsSync(CLIENT_FILE)) {
    die(`Não achei ${CLIENT_FILE}. Siga a habilidade youtube-do-cliente (criar o cliente OAuth "App para computador" no Google Cloud) e salve o arquivo nessa pasta.`);
  }
  const j = readJson(CLIENT_FILE);
  const c = j.installed || j.web;
  if (!c || !c.client_id) die("client_secret.json inválido (esperado o JSON do cliente OAuth).");
  return c;
}

async function tokenRequest(params) {
  const r = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams(params),
  });
  const j = await r.json();
  if (!r.ok) die("Falha no login do Google: " + (j.error_description || j.error || r.status));
  return j;
}

async function auth() {
  const c = loadClient();
  const verifier = crypto.randomBytes(48).toString("base64url");
  const challenge = crypto.createHash("sha256").update(verifier).digest("base64url");
  const state = crypto.randomBytes(16).toString("hex");

  const server = http.createServer();
  await new Promise((ok) => server.listen(0, "127.0.0.1", ok));
  const redirect = `http://127.0.0.1:${server.address().port}`;
  const url =
    "https://accounts.google.com/o/oauth2/v2/auth?" +
    new URLSearchParams({
      client_id: c.client_id,
      redirect_uri: redirect,
      response_type: "code",
      scope: SCOPES,
      code_challenge: challenge,
      code_challenge_method: "S256",
      state,
      access_type: "offline",
      prompt: "consent",
    });

  console.log("\nAbra este endereço no navegador, entre com a conta do CANAL e autorize:\n\n" + url + "\n");
  if (process.platform === "win32") exec(`start "" "${url}"`);
  else if (process.platform === "darwin") exec(`open "${url}"`);
  else if (process.platform === "darwin") exec(`open "${url}"`);

  const code = await new Promise((ok, fail) => {
    const timer = setTimeout(() => fail(new Error("Tempo esgotado (5 min).")), 5 * 60 * 1000);
    server.on("request", (req, res) => {
      const u = new URL(req.url, redirect);
      if (u.searchParams.get("state") !== state || !u.searchParams.get("code")) {
        res.writeHead(400).end("Pedido inválido.");
        return;
      }
      res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
      res.end("<h2>Pronto. Pode fechar esta janela e voltar ao terminal.</h2>");
      clearTimeout(timer);
      ok(u.searchParams.get("code"));
    });
  }).catch((e) => die(e.message));
  server.close();

  const t = await tokenRequest({
    code,
    client_id: c.client_id,
    client_secret: c.client_secret || "",
    redirect_uri: redirect,
    grant_type: "authorization_code",
    code_verifier: verifier,
  });
  if (!t.refresh_token) die("O Google não devolveu refresh_token. Tente de novo (revogue o acesso em myaccount.google.com/permissions).");
  fs.mkdirSync(DIR, { recursive: true });
  fs.writeFileSync(
    TOKEN_FILE,
    JSON.stringify({ refresh_token: t.refresh_token, access_token: t.access_token, expires_at: Date.now() + (t.expires_in - 60) * 1000 }, null, 2)
  );
  console.log("Autorizado. Token salvo em " + TOKEN_FILE + " (fora do repositório; não compartilhe).");
}

async function accessToken() {
  if (!fs.existsSync(TOKEN_FILE)) die('Ainda não autorizado. Rode primeiro: node youtube-publicar.mjs auth');
  const tok = readJson(TOKEN_FILE);
  if (tok.access_token && tok.expires_at > Date.now()) return tok.access_token;
  const c = loadClient();
  const t = await tokenRequest({
    client_id: c.client_id,
    client_secret: c.client_secret || "",
    refresh_token: tok.refresh_token,
    grant_type: "refresh_token",
  });
  tok.access_token = t.access_token;
  tok.expires_at = Date.now() + (t.expires_in - 60) * 1000;
  fs.writeFileSync(TOKEN_FILE, JSON.stringify(tok, null, 2));
  return tok.access_token;
}

async function api(url, { method = "GET", json, headers = {}, body } = {}) {
  const h = { Authorization: "Bearer " + (await accessToken()), ...headers };
  if (json !== undefined) {
    h["Content-Type"] = "application/json; charset=UTF-8";
    body = JSON.stringify(json);
  }
  const r = await fetch(url, { method, headers: h, body });
  const txt = await r.text();
  let data = {};
  try { data = txt ? JSON.parse(txt) : {}; } catch { data = { raw: txt }; }
  if (!r.ok) {
    const e = new Error(`${method} ${url.split("?")[0]} -> ${r.status} ${data?.error?.message || txt.slice(0, 200)}`);
    e.status = r.status;
    e.data = data;
    throw e;
  }
  return { data, headers: r.headers };
}

// ---------------------------------------------------------------- publicar
function validar(pub, dir) {
  const erros = [];
  const f = (k) => path.resolve(dir, (pub.arquivos || {})[k] || "");
  if (!pub.titulo || pub.titulo.length > 100) erros.push("titulo vazio ou com mais de 100 caracteres");
  if (!pub.descricao || Buffer.byteLength(pub.descricao) > 5000) erros.push("descricao vazia ou com mais de 5000 bytes");
  if (/[<>]/.test(pub.titulo + pub.descricao)) erros.push("título/descrição não podem ter os sinais < ou >");
  if ((pub.tags || []).join(",").length > 480) erros.push("tags passam de 480 caracteres");
  if (!["private", "unlisted", "public"].includes(pub.privacidade)) erros.push('privacidade deve ser "private", "unlisted" ou "public"');
  for (const k of ["video", "miniatura", "legenda"]) {
    if (pub.arquivos?.[k] && !fs.existsSync(f(k))) erros.push(`arquivo ${k} não existe: ${f(k)}`);
  }
  if (!pub.arquivos?.video) erros.push("arquivos.video é obrigatório");
  if (pub.agendar && pub.privacidade !== "private") erros.push('"agendar" só vale com privacidade "private"');
  return { erros, f };
}

async function enviarVideo(pub, videoPath) {
  const size = fs.statSync(videoPath).size;
  const montar = (comSintetico) => ({
    snippet: {
      title: pub.titulo,
      description: pub.descricao,
      tags: pub.tags || [],
      categoryId: String(pub.categoria || "27"),
      defaultLanguage: pub.idioma || "pt-BR",
      defaultAudioLanguage: pub.idioma || "pt-BR",
    },
    status: {
      privacyStatus: pub.privacidade,
      ...(pub.agendar ? { publishAt: pub.agendar } : {}),
      selfDeclaredMadeForKids: !!pub.paraCriancas,
      embeddable: true,
      publicStatsViewable: true,
      ...(comSintetico ? { containsSyntheticMedia: !!pub.conteudoSintetico } : {}),
    },
  });

  const iniciar = async (meta) =>
    api("https://www.googleapis.com/upload/youtube/v3/videos?uploadType=resumable&part=snippet,status", {
      method: "POST",
      json: meta,
      headers: { "X-Upload-Content-Length": String(size), "X-Upload-Content-Type": "video/*" },
    });

  let ini;
  try {
    ini = await iniciar(montar(pub.conteudoSintetico !== undefined));
  } catch (e) {
    if (e.status === 400 && /containsSyntheticMedia/i.test(JSON.stringify(e.data))) {
      console.log("  aviso: a API não aceitou containsSyntheticMedia; envio sem ele. Marque a opção no YouTube Studio.");
      ini = await iniciar(montar(false));
    } else throw e;
  }
  const location = ini.headers.get("location");
  if (!location) throw new Error("A API não devolveu o endereço de envio.");

  console.log(`  enviando ${(size / 1048576).toFixed(1)} MB...`);
  const buf = fs.readFileSync(videoPath);
  let ultimo;
  for (let tent = 1; tent <= 3; tent++) {
    try {
      const r = await fetch(location, {
        method: "PUT",
        headers: { "Content-Type": "video/*", "Content-Length": String(size) },
        body: buf,
      });
      const j = await r.json();
      if (!r.ok) throw new Error(`${r.status} ${j?.error?.message || ""}`);
      return j;
    } catch (e) {
      ultimo = e;
      console.log(`  tentativa ${tent} falhou: ${e.message}`);
      await new Promise((ok) => setTimeout(ok, 3000 * tent));
    }
  }
  throw ultimo;
}

async function miniatura(videoId, file) {
  await api(`https://www.googleapis.com/upload/youtube/v3/thumbnails/set?videoId=${videoId}&uploadType=media`, {
    method: "POST",
    headers: { "Content-Type": "image/jpeg" },
    body: fs.readFileSync(file),
  });
}

async function legenda(videoId, file, pub) {
  const boundary = "loup" + crypto.randomBytes(8).toString("hex");
  const meta = JSON.stringify({
    snippet: { videoId, language: pub.legendaIdioma || "pt-BR", name: pub.legendaNome || "Português (Brasil)", isDraft: false },
  });
  const body = Buffer.concat([
    Buffer.from(`--${boundary}\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n${meta}\r\n--${boundary}\r\nContent-Type: application/octet-stream\r\n\r\n`),
    fs.readFileSync(file),
    Buffer.from(`\r\n--${boundary}--`),
  ]);
  await api("https://www.googleapis.com/upload/youtube/v3/captions?uploadType=multipart&part=snippet", {
    method: "POST",
    headers: { "Content-Type": `multipart/related; boundary=${boundary}` },
    body,
  });
}

async function listaDeReproducao(videoId, nome) {
  const { data } = await api("https://www.googleapis.com/youtube/v3/playlists?part=snippet&mine=true&maxResults=50");
  let pl = (data.items || []).find((i) => i.snippet.title.toLowerCase() === nome.toLowerCase());
  if (!pl) {
    const r = await api("https://www.googleapis.com/youtube/v3/playlists?part=snippet,status", {
      method: "POST",
      json: { snippet: { title: nome, description: "Histórias da internet, de um jeito simples." }, status: { privacyStatus: "public" } },
    });
    pl = r.data;
  }
  await api("https://www.googleapis.com/youtube/v3/playlistItems?part=snippet", {
    method: "POST",
    json: { snippet: { playlistId: pl.id, resourceId: { kind: "youtube#video", videoId } } },
  });
  return pl.id;
}

async function publicar(dir, flags) {
  if (!dir) die("Informe a pasta: node youtube-publicar.mjs publicar <pasta> [--simular]");
  dir = path.resolve(dir);
  const pubFile = path.join(dir, "publicacao.json");
  if (!fs.existsSync(pubFile)) die("Não achei " + pubFile);
  const pub = readJson(pubFile);
  const { erros, f } = validar(pub, dir);
  if (erros.length) die("publicacao.json com problemas:\n - " + erros.join("\n - "));

  const resFile = path.join(dir, "resultado-youtube.json");
  console.log("\n=== Resumo ===");
  console.log("Título:      " + pub.titulo);
  console.log("Privacidade: " + pub.privacidade + (pub.agendar ? " (agendado para " + pub.agendar + ")" : ""));
  console.log("Vídeo:       " + f("video"));
  console.log("Miniatura:   " + (pub.arquivos.miniatura ? f("miniatura") : "(nenhuma)"));
  console.log("Legenda:     " + (pub.arquivos.legenda ? f("legenda") : "(nenhuma)"));
  console.log("Lista:       " + (pub.playlist || "(nenhuma)"));
  console.log("Sintético:   " + (pub.conteudoSintetico ? "sim" : "não") + " | Para crianças: " + (pub.paraCriancas ? "sim" : "não"));
  console.log("Tags:        " + (pub.tags || []).length);

  if (flags.has("--simular")) {
    console.log("\nSIMULAÇÃO: nada foi enviado. Arquivos e campos estão válidos.");
    return;
  }
  if (pub.privacidade === "public" && !flags.has("--confirmo-publico")) {
    die('privacidade "public" publica na hora para todo mundo. Use "private" ou "unlisted", ou rode com --confirmo-publico se tiver certeza.');
  }
  if (fs.existsSync(resFile) && !flags.has("--forcar")) {
    die("Já existe " + resFile + " (vídeo enviado antes). Use --forcar só se quiser enviar de novo.");
  }

  console.log("\n1/4 Enviando o vídeo...");
  const v = await enviarVideo(pub, f("video"));
  const resultado = { videoId: v.id, url: "https://youtu.be/" + v.id, studio: "https://studio.youtube.com/video/" + v.id + "/edit", enviadoEm: new Date().toISOString(), pendencias: [] };
  fs.writeFileSync(resFile, JSON.stringify(resultado, null, 2));
  console.log("  OK: " + resultado.url);

  const passo = async (rotulo, fn) => {
    try { await fn(); console.log("  OK: " + rotulo); }
    catch (e) { console.log("  PENDENTE (" + rotulo + "): " + e.message); resultado.pendencias.push(rotulo + ": " + e.message); }
  };
  if (pub.arquivos.miniatura) { console.log("2/4 Miniatura..."); await passo("miniatura", () => miniatura(v.id, f("miniatura"))); }
  if (pub.arquivos.legenda) { console.log("3/4 Legenda..."); await passo("legenda", () => legenda(v.id, f("legenda"), pub)); }
  if (pub.playlist) { console.log("4/4 Lista de reprodução..."); await passo("lista de reprodução", async () => { resultado.playlistId = await listaDeReproducao(v.id, pub.playlist); }); }

  fs.writeFileSync(resFile, JSON.stringify(resultado, null, 2));
  console.log("\n=== Pronto ===");
  console.log("Vídeo: " + resultado.url);
  console.log("Studio: " + resultado.studio);
  if (pub.comentarioFixado) console.log("\nComentário para fixar manualmente (a API não fixa):\n" + pub.comentarioFixado);
  if (resultado.pendencias.length) console.log("\nPendências (resolva no Studio):\n - " + resultado.pendencias.join("\n - "));
}

// ---------------------------------------------------------------- entrada
const [, , cmd, ...rest] = process.argv;
const flags = new Set(rest.filter((a) => a.startsWith("--")));
const args = rest.filter((a) => !a.startsWith("--"));
if (cmd === "auth") await auth();
else if (cmd === "publicar") await publicar(args[0], flags);
else console.log("Comandos:\n  node youtube-publicar.mjs auth\n  node youtube-publicar.mjs publicar <pasta> [--simular] [--forcar] [--confirmo-publico]");
