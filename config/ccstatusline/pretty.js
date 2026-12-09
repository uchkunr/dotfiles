import { readFileSync } from "fs";
import { execSync } from "child_process";
import { homedir } from "os";

let d = {};
try { d = JSON.parse(readFileSync(0, "utf8")); } catch {}

const G = "\x1b[38;2;200;200;200m", D = "\x1b[38;2;110;110;110m", R = "\x1b[0m";
const lbl = (t) => `${D}${t}${G}`;
const sep = ` ${D}│${G} `;

const bar = (p) => {
  const n = Math.max(0, Math.min(10, Math.round(p / 10)));
  return "━".repeat(n) + D + "─".repeat(10 - n) + G;
};
const pct = (p) => `${p.toFixed(0)}%`;
const left = (ts) => {
  if (!ts) return "";
  let s = Math.round(ts > 1e12 ? (ts - Date.now()) / 1000 : ts - Date.now() / 1000);
  if (s <= 0) return "0m";
  const dd = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60);
  return dd ? `${dd}d ${h}h` : h ? `${h}h ${m}m` : `${m}m`;
};
const meter = (name, w) => {
  if (!w || w.used_percentage == null) return null;
  const t = left(w.resets_at);
  return `${lbl(name)} ${bar(w.used_percentage)} ${pct(w.used_percentage)}` + (t ? ` ${lbl("reset")} ${t}` : "");
};

const kfmt = (n) => (n >= 1e6 ? `${(n / 1e6).toFixed(n % 1e6 ? 1 : 0)}M` : n >= 1000 ? `${Math.round(n / 1000)}k` : `${n}`);
const context = (() => {
  const cw = d.context_window;
  if (!cw) return null;
  const size = cw.context_window_size;
  const u = cw.current_usage;
  const used = u ? (u.input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0) + (u.cache_read_input_tokens ?? 0) : null;
  let p = cw.used_percentage;
  if (p == null && used != null && size) p = (used / size) * 100;
  if (p == null) return null;
  return `${lbl("ctx")} ${bar(p)} ${pct(p)}` + (used != null && size ? ` ${lbl(`${kfmt(used)}/${kfmt(size)}`)}` : "");
})();

let effort = d.effort?.level ?? d.effort;
if (typeof effort !== "string") {
  try {
    const s = JSON.parse(readFileSync(homedir() + "/.claude/settings.json", "utf8"));
    effort = s.modelSettings?.[d.model?.id]?.effortLevel;
  } catch {}
}

let branch = "";
try {
  branch = execSync("git branch --show-current", { cwd: d.workspace?.current_dir || d.cwd || process.cwd(), stdio: ["ignore", "pipe", "ignore"] }).toString().trim() || "detached";
} catch {}

const tp = Object.fromEntries(new Intl.DateTimeFormat("en-GB", { timeZone: "Asia/Tashkent", weekday: "short", hour: "2-digit", minute: "2-digit", hour12: false }).formatToParts(new Date()).map((x) => [x.type, x.value]));
const time = `${tp.hour}:${tp.minute}`;
const nowMin = (+tp.hour % 24) * 60 + +tp.minute;
const fmt = (m) => (m >= 60 ? (m % 60 ? `${Math.floor(m / 60)}h ${m % 60}m` : `${m / 60}h`) : `${m}m`);
const isFri = tp.weekday === "Fri";
const LUNCH = (isFri ? 12 : 13) * 60, BACK = (isFri ? 15 : 14) * 60, HOME = 18 * 60;
let next = "";
if (nowMin < LUNCH) next = `${lbl("lunch in")} ${fmt(LUNCH - nowMin)}`;
else if (nowMin < BACK) next = `${lbl("back in")} ${fmt(BACK - nowMin)}`;
else if (nowMin < HOME) next = `${lbl("home in")} ${fmt(HOME - nowMin)}`;

const model = (d.model?.display_name ?? "claude").toLowerCase().replace(/\s+/g, "-");
const parts = [
  `❯ ${model}` + (effort ? ` ${lbl(`[${effort}]`)}` : ""),
  context,
  meter("5h", d.rate_limits?.five_hour),
  meter("week", d.rate_limits?.seven_day),
  branch && `${lbl("git")} ${branch}`,
  time,
  next,
].filter(Boolean);
process.stdout.write(G + parts.join(sep) + R);
