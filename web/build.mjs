import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { Marked } from "marked";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(__dirname, "..");
const SITE_ORIGIN = "https://nearbae-in.web.app";

/**
 * Parse simple YAML front-matter (`---` delimited `key: value` lines).
 * @param {string} raw
 * @returns {{ meta: Record<string, string>, body: string }}
 */
export function parseFrontMatter(raw) {
  const match = raw.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n?/);
  if (!match) {
    return { meta: {}, body: raw };
  }

  const meta = {};
  for (const line of match[1].split(/\r?\n/)) {
    const idx = line.indexOf(":");
    if (idx === -1) continue;
    const key = line.slice(0, idx).trim();
    let value = line.slice(idx + 1).trim();
    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }
    if (key) {
      meta[key] = value;
    }
  }

  return { meta, body: raw.slice(match[0].length) };
}

/**
 * Convert heading text into a URL-safe slug.
 * @param {string} text
 * @returns {string}
 */
export function slugify(text) {
  return text
    .toLowerCase()
    .trim()
    .replace(/[^\w\s-]/g, "")
    .replace(/\s+/g, "-")
    .replace(/-+/g, "-")
    .replace(/^-|-$/g, "");
}

/**
 * Escape text for safe insertion into HTML text/attribute contexts.
 * @param {string} value
 * @returns {string}
 */
function escapeHtml(value) {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

/**
 * Render Markdown to HTML with slugified heading IDs.
 * @param {string} markdown
 * @returns {string}
 */
function renderMarkdown(markdown) {
  const seen = new Map();
  const marked = new Marked({ gfm: true });
  marked.use({
    renderer: {
      heading({ tokens, depth, text }) {
        const inner = this.parser.parseInline(tokens);
        const base = slugify(text) || "section";
        const count = seen.get(base) ?? 0;
        seen.set(base, count + 1);
        const id = count === 0 ? base : `${base}-${count}`;
        return `<h${depth} id="${escapeHtml(id)}">${inner}</h${depth}>\n`;
      },
    },
  });

  return marked.parse(markdown);
}

/**
 * Fill the shared HTML layout template.
 * @param {string} layout
 * @param {{ title: string, description: string, canonicalPath: string, content: string }} page
 * @returns {string}
 */
function applyLayout(layout, { title, description, canonicalPath, content }) {
  const canonical = `${SITE_ORIGIN}${canonicalPath}`;
  return layout
    .replaceAll("{{TITLE}}", () => escapeHtml(title))
    .replaceAll("{{DESCRIPTION}}", () => escapeHtml(description))
    .replaceAll("{{CANONICAL}}", () => escapeHtml(canonical))
    .replaceAll("{{CONTENT}}", () => content);
}

/**
 * Build the static Nearbae website into `outDir`.
 * @param {string} [outDir]
 */
export async function build(outDir = path.join(__dirname, "public")) {
  const templatesDir = path.join(__dirname, "templates");
  const legalDir = path.join(__dirname, "legal");
  const assetsOutDir = path.join(outDir, "assets");

  await fs.mkdir(assetsOutDir, { recursive: true });
  await fs.mkdir(path.join(outDir, "terms"), { recursive: true });
  await fs.mkdir(path.join(outDir, "privacy"), { recursive: true });
  await fs.mkdir(path.join(outDir, "delete-account"), { recursive: true });

  await Promise.all([
    fs.copyFile(
      path.join(REPO_ROOT, "brand", "nearbae-logo.svg"),
      path.join(assetsOutDir, "logo.svg"),
    ),
    fs.copyFile(
      path.join(__dirname, "assets", "site.css"),
      path.join(assetsOutDir, "site.css"),
    ),
  ]);

  const [layout, indexTpl, deleteTpl, notFoundTpl, termsRaw, privacyRaw] =
    await Promise.all([
      fs.readFile(path.join(templatesDir, "layout.html"), "utf8"),
      fs.readFile(path.join(templatesDir, "index.html"), "utf8"),
      fs.readFile(path.join(templatesDir, "delete-account.html"), "utf8"),
      fs.readFile(path.join(templatesDir, "404.html"), "utf8"),
      fs.readFile(path.join(legalDir, "terms.md"), "utf8"),
      fs.readFile(path.join(legalDir, "privacy.md"), "utf8"),
    ]);

  const terms = parseFrontMatter(termsRaw);
  const privacy = parseFrontMatter(privacyRaw);

  const pages = [
    {
      file: path.join(outDir, "index.html"),
      title: "Nearbae",
      description:
        "Pool quick-commerce orders with people in your hostel, PG or flat and skip the delivery fee.",
      canonicalPath: "/",
      content: indexTpl,
    },
    {
      file: path.join(outDir, "terms", "index.html"),
      title: terms.meta.title || "Nearbae Terms & Conditions",
      description: "Terms & Conditions for using the Nearbae app and website.",
      canonicalPath: "/terms",
      content: renderMarkdown(terms.body),
    },
    {
      file: path.join(outDir, "privacy", "index.html"),
      title: privacy.meta.title || "Nearbae Privacy Policy",
      description: "Privacy Policy for the Nearbae app and website.",
      canonicalPath: "/privacy",
      content: renderMarkdown(privacy.body),
    },
    {
      file: path.join(outDir, "delete-account", "index.html"),
      title: "Delete your Nearbae account",
      description:
        "How to delete your Nearbae account and request data erasure.",
      canonicalPath: "/delete-account",
      content: deleteTpl,
    },
    {
      file: path.join(outDir, "404.html"),
      title: "Page not found — Nearbae",
      description: "The requested page could not be found.",
      canonicalPath: "/404.html",
      content: notFoundTpl,
    },
  ];

  await Promise.all(
    pages.map((page) =>
      fs.writeFile(page.file, applyLayout(layout, page), "utf8"),
    ),
  );
}

const isDirectRun =
  Boolean(process.argv[1]) &&
  pathToFileURL(path.resolve(process.argv[1])).href === import.meta.url;

if (isDirectRun) {
  await build();
}
