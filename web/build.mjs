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
 * @param {{ title: string, description: string, canonicalPath: string, content: string, noindex?: boolean }} page
 * @returns {string}
 */
function applyLayout(
  layout,
  {
    title,
    description,
    canonicalPath,
    content,
    noindex = false,
    linksOnly = false,
  },
) {
  const canonical = `${SITE_ORIGIN}${canonicalPath}`;
  let html = layout
    .replaceAll("{{TITLE}}", () => escapeHtml(title))
    .replaceAll("{{DESCRIPTION}}", () => escapeHtml(description))
    .replaceAll("{{CANONICAL}}", () => escapeHtml(canonical))
    .replaceAll("{{CONTENT}}", () => content);

  if (linksOnly) {
    html = html
      .replace(/\s*<nav class="site-nav"[\s\S]*?<\/nav>/, "")
      .replace(/\s*<nav class="footer-links"[\s\S]*?<\/nav>/, "");
  }

  if (noindex) {
    html = html.replace(
      "</head>",
      '    <meta name="robots" content="noindex" />\n  </head>',
    );
  }

  return html;
}

/**
 * Copy shared static assets (`logo.svg` and `site.css`) into `outDir/assets`.
 * @param {string} outDir
 */
async function copyStaticAssets(outDir) {
  const assetsOutDir = path.join(outDir, "assets");
  await fs.mkdir(assetsOutDir, { recursive: true });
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
}

/**
 * Build the static Nearbae website into `outDir`.
 * @param {string} [outDir]
 */
export async function build(outDir = path.join(__dirname, "public")) {
  const templatesDir = path.join(__dirname, "templates");
  const legalDir = path.join(__dirname, "legal");

  await Promise.all([
    copyStaticAssets(outDir),
    fs.mkdir(path.join(outDir, "terms"), { recursive: true }),
    fs.mkdir(path.join(outDir, "privacy"), { recursive: true }),
    fs.mkdir(path.join(outDir, "delete-account"), { recursive: true }),
  ]);

  const [
    layout,
    indexTpl,
    deleteTpl,
    joinTpl,
    notFoundTpl,
    termsRaw,
    privacyRaw,
  ] = await Promise.all([
    fs.readFile(path.join(templatesDir, "layout.html"), "utf8"),
    fs.readFile(path.join(templatesDir, "index.html"), "utf8"),
    fs.readFile(path.join(templatesDir, "delete-account.html"), "utf8"),
    fs.readFile(path.join(templatesDir, "join.html"), "utf8"),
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
      file: path.join(outDir, "join.html"),
      title: "You've been invited to a circle on Nearbae",
      description:
        "Open this invite link in the Nearbae app on your Android phone or get Nearbae on Google Play.",
      canonicalPath: "/join",
      content: joinTpl,
      noindex: true,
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

const SHA256_FINGERPRINT_RE = /^([0-9A-F]{2}:){31}[0-9A-F]{2}$/;

/**
 * Validate `web/assetlinks.config.json` before building link-only Hosting output.
 * @param {{ packageName?: unknown, sha256CertFingerprints?: unknown }} config
 */
export function validateAssetLinksConfig(config) {
  if (
    !config ||
    typeof config !== "object" ||
    typeof config.packageName !== "string" ||
    config.packageName.trim() === ""
  ) {
    throw new Error(
      "Invalid packageName in web/assetlinks.config.json: expected a non-empty string.",
    );
  }

  if (
    !Array.isArray(config.sha256CertFingerprints) ||
    config.sha256CertFingerprints.length === 0
  ) {
    throw new Error(
      "Invalid sha256CertFingerprints in web/assetlinks.config.json: expected a non-empty array of SHA-256 fingerprints.",
    );
  }

  for (const fp of config.sha256CertFingerprints) {
    if (typeof fp !== "string" || !SHA256_FINGERPRINT_RE.test(fp)) {
      throw new Error(
        `Invalid SHA-256 fingerprint "${String(fp)}" in web/assetlinks.config.json. Replace placeholders with uppercase colon-separated 32-byte SHA-256 fingerprints.`,
      );
    }
  }
}

/**
 * Build Phase 2 links-only Firebase Hosting output into `outDir`.
 * Empties `outDir` and writes ONLY `/.well-known/assetlinks.json`,
 * `/auth/email-link/index.html`, `/join.html` (ADR 0030), `/404.html`, and shared `/assets/*`.
 * @param {{ outDir?: string, configPath?: string }} [options]
 */
export async function buildLinksOnly({
  outDir = path.join(__dirname, "public"),
  configPath = path.join(__dirname, "assetlinks.config.json"),
} = {}) {
  const rawConfig = await fs.readFile(configPath, "utf8");
  const config = JSON.parse(rawConfig);
  validateAssetLinksConfig(config);

  const templatesDir = path.join(__dirname, "templates");
  const [layout, emailLinkTpl, joinTpl, notFoundTpl] = await Promise.all([
    fs.readFile(path.join(templatesDir, "layout.html"), "utf8"),
    fs.readFile(path.join(templatesDir, "email-link.html"), "utf8"),
    fs.readFile(path.join(templatesDir, "join.html"), "utf8"),
    fs.readFile(path.join(templatesDir, "404.html"), "utf8"),
  ]);

  await fs.rm(outDir, { recursive: true, force: true });
  await Promise.all([
    copyStaticAssets(outDir),
    fs.mkdir(path.join(outDir, ".well-known"), { recursive: true }),
    fs.mkdir(path.join(outDir, "auth", "email-link"), { recursive: true }),
  ]);

  const assetLinks = [
    {
      relation: ["delegate_permission/common.handle_all_urls"],
      target: {
        namespace: "android_app",
        package_name: config.packageName,
        sha256_cert_fingerprints: config.sha256CertFingerprints,
      },
    },
  ];

  const linksOnlyNotFoundContent = notFoundTpl.replace(
    /\s*<a\b[^>]*href="\/(?:terms|privacy|delete-account)"[^>]*>[\s\S]*?<\/a>/g,
    "",
  );

  await Promise.all([
    fs.writeFile(
      path.join(outDir, ".well-known", "assetlinks.json"),
      `${JSON.stringify(assetLinks, null, 2)}\n`,
      "utf8",
    ),
    fs.writeFile(
      path.join(outDir, "join.html"),
      applyLayout(layout, {
        title: "You've been invited to a circle on Nearbae",
        description:
          "Open this invite link in the Nearbae app on your Android phone or get Nearbae on Google Play.",
        canonicalPath: "/join",
        content: joinTpl,
        noindex: true,
        linksOnly: true,
      }),
      "utf8",
    ),
    fs.writeFile(
      path.join(outDir, "auth", "email-link", "index.html"),
      applyLayout(layout, {
        title: "Open Nearbae on your phone",
        description:
          "Open your Nearbae sign-in link in the Nearbae app on your phone.",
        canonicalPath: "/auth/email-link",
        content: emailLinkTpl,
        noindex: true,
        linksOnly: true,
      }),
      "utf8",
    ),
    fs.writeFile(
      path.join(outDir, "404.html"),
      applyLayout(layout, {
        title: "Page not found — Nearbae",
        description: "The requested page could not be found.",
        canonicalPath: "/404.html",
        content: linksOnlyNotFoundContent,
        linksOnly: true,
      }),
      "utf8",
    ),
  ]);
}

const isDirectRun =
  Boolean(process.argv[1]) &&
  pathToFileURL(path.resolve(process.argv[1])).href === import.meta.url;

if (isDirectRun) {
  if (process.argv.includes("--links-only")) {
    await buildLinksOnly();
  } else {
    await build();
  }
}
