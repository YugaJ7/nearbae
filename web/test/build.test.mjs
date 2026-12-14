import assert from "node:assert/strict";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";
import {
  build,
  buildLinksOnly,
  validateAssetLinksConfig,
} from "../build.mjs";

/** Reads `key: value` front-matter from a legal source file (the test must not hardcode legal text). */
async function frontMatter(name) {
  const source = await fs.readFile(
    new URL(`../legal/${name}.md`, import.meta.url),
    "utf8",
  );
  const block = source.split("---")[1] ?? "";
  return Object.fromEntries(
    block
      .split(/\r?\n/)
      .map((line) => line.match(/^(\w+):\s*"?(.*?)"?\s*$/))
      .filter(Boolean)
      .map((m) => [m[1], m[2]]),
  );
}

function escapeRegExp(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

describe("Nearbae static web build", () => {
  let outDir;

  before(async () => {
    outDir = await fs.mkdtemp(path.join(os.tmpdir(), "nearbae-web-test-"));
    await build(outDir);
  });

  after(async () => {
    if (outDir) {
      await fs.rm(outDir, { recursive: true, force: true });
    }
  });

  const htmlPages = [
    "index.html",
    path.join("terms", "index.html"),
    path.join("privacy", "index.html"),
    path.join("delete-account", "index.html"),
    "join.html",
    "404.html",
  ];

  it("produces all expected HTML pages and static assets", async () => {
    const expectedFiles = [
      ...htmlPages,
      path.join("assets", "site.css"),
      path.join("assets", "logo.svg"),
    ];

    for (const relPath of expectedFiles) {
      const stat = await fs.stat(path.join(outDir, relPath));
      assert.equal(stat.isFile(), true, `Expected file to exist: ${relPath}`);
      assert.ok(stat.size > 0, `Expected non-empty file: ${relPath}`);
    }
  });

  it("renders terms and privacy with <h1>, version, heading anchors, and no front-matter", async () => {
    const termsHtml = await fs.readFile(
      path.join(outDir, "terms", "index.html"),
      "utf8",
    );
    const privacyHtml = await fs.readFile(
      path.join(outDir, "privacy", "index.html"),
      "utf8",
    );

    assert.match(termsHtml, /<title>Nearbae Terms &amp; Conditions<\/title>/);
    assert.match(
      termsHtml,
      /<h1 id="nearbae-terms-conditions">Nearbae Terms &amp; Conditions<\/h1>/,
    );
    const terms = await frontMatter("terms");
    assert.match(
      termsHtml,
      new RegExp(
        `Version ${escapeRegExp(terms.version)} · Effective ${escapeRegExp(terms.effective_date)}`,
      ),
    );
    assert.doesNotMatch(termsHtml, /effective_date:/);

    assert.match(privacyHtml, /<title>Nearbae Privacy Policy<\/title>/);
    assert.match(
      privacyHtml,
      /<h1 id="nearbae-privacy-policy">Nearbae Privacy Policy<\/h1>/,
    );
    const privacy = await frontMatter("privacy");
    assert.match(
      privacyHtml,
      new RegExp(
        `Version ${escapeRegExp(privacy.version)} · Effective ${escapeRegExp(privacy.effective_date)}`,
      ),
    );
    assert.match(privacyHtml, /id="1-data-we-collect"/);
    assert.match(privacyHtml, /id="7-your-rights"/);
    assert.doesNotMatch(privacyHtml, /effective_date:/);
  });

  it("includes footer disclaimer and grievance contact on every page without inline scripts/styles", async () => {
    for (const relPath of htmlPages) {
      const html = await fs.readFile(path.join(outDir, relPath), "utf8");
      assert.match(
        html,
        /Nearbae is not affiliated with any delivery platform\./,
        `Missing disclaimer in ${relPath}`,
      );
      assert.match(
        html,
        /nearbae\.help@gmail\.com/,
        `Missing grievance email in ${relPath}`,
      );
      assert.doesNotMatch(html, /<script/i, `Unexpected script in ${relPath}`);
      assert.doesNotMatch(
        html,
        /\sstyle=/i,
        `Unexpected inline style in ${relPath}`,
      );
    }
  });

  it("renders delete-account page with mailto link and privacy retention links", async () => {
    const html = await fs.readFile(
      path.join(outDir, "delete-account", "index.html"),
      "utf8",
    );
    assert.match(
      html,
      /mailto:nearbae\.help@gmail\.com\?subject=Delete%20my%20Nearbae%20account/,
    );
    assert.match(html, /href="\/privacy#1-data-we-collect"/);
    assert.match(html, /href="\/privacy#7-your-rights"/);
  });

  it("renders join.html invite fallback with Play link, noindex, and no script", async () => {
    const html = await fs.readFile(path.join(outDir, "join.html"), "utf8");
    assert.match(html, /You've been invited to a circle on Nearbae/);
    assert.match(html, /Open in Nearbae/);
    assert.match(
      html,
      /If you have the app, open this link on your Android phone\./,
    );
    assert.match(
      html,
      /https:\/\/play\.google\.com\/store\/apps\/details\?id=com\.nearbae\.app/,
    );
    assert.match(html, /Get it on Google Play/);
    assert.match(html, /<meta\s+name="robots"\s+content="noindex"\s*\/?>/i);
    assert.doesNotMatch(html, /<script/i);
    assert.doesNotMatch(html, /\sstyle=/i);
  });
});

async function listFilesRecursive(rootDir, currentDir = rootDir) {
  const entries = await fs.readdir(currentDir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const fullPath = path.join(currentDir, entry.name);
    if (entry.isDirectory()) {
      files.push(...(await listFilesRecursive(rootDir, fullPath)));
    } else if (entry.isFile()) {
      files.push(path.relative(rootDir, fullPath).replaceAll("\\", "/"));
    }
  }
  return files.sort();
}

function globToRegExp(glob) {
  const escaped = glob
    .replace(/[.+^${}()|[\]\\]/g, "\\$&")
    .replaceAll("**/", "\0GLOBSTAR_SLASH\0")
    .replaceAll("**", "\0GLOBSTAR\0")
    .replaceAll("*", "[^/]*")
    .replaceAll("\0GLOBSTAR_SLASH\0", "(?:.*/)?")
    .replaceAll("\0GLOBSTAR\0", ".*");
  return new RegExp(`^${escaped}$`);
}

describe("Phase 2 links-only build and Firebase config", () => {
  const validFingerprint = Array.from({ length: 32 }, (_, i) =>
    i.toString(16).padStart(2, "0").toUpperCase(),
  ).join(":");

  it("validates SHA-256 fingerprints and rejects placeholders, lowercase, and short values", () => {
    assert.doesNotThrow(() =>
      validateAssetLinksConfig({
        packageName: "com.nearbae.app",
        sha256CertFingerprints: [validFingerprint],
      }),
    );

    assert.throws(
      () =>
        validateAssetLinksConfig({
          packageName: "com.nearbae.app",
          sha256CertFingerprints: ["REPLACE_WITH_DEBUG_SHA256"],
        }),
      /web\/assetlinks\.config\.json/,
    );

    assert.throws(
      () =>
        validateAssetLinksConfig({
          packageName: "com.nearbae.app",
          sha256CertFingerprints: [validFingerprint.toLowerCase()],
        }),
      /web\/assetlinks\.config\.json/,
    );

    assert.throws(
      () =>
        validateAssetLinksConfig({
          packageName: "com.nearbae.app",
          sha256CertFingerprints: ["AA:BB:CC:DD"],
        }),
      /web\/assetlinks\.config\.json/,
    );
  });

  it("rejects a placeholder assetlinks config in buildLinksOnly", async () => {
    const outDir = await fs.mkdtemp(path.join(os.tmpdir(), "nearbae-links-err-"));
    const configPath = path.join(outDir, "assetlinks.config.json");
    await fs.writeFile(
      configPath,
      JSON.stringify({
        packageName: "com.nearbae.app",
        sha256CertFingerprints: ["REPLACE_WITH_DEBUG_SHA256"],
      }),
    );
    try {
      await assert.rejects(
        () => buildLinksOnly({ outDir: path.join(outDir, "out"), configPath }),
        /web\/assetlinks\.config\.json/,
      );
    } finally {
      await fs.rm(outDir, { recursive: true, force: true });
    }
  });

  it("writes only the 6 expected files in links-only mode with valid assetlinks, assets, and no dead legal links", async () => {
    const tempRoot = await fs.mkdtemp(
      path.join(os.tmpdir(), "nearbae-links-ok-"),
    );
    const outDir = path.join(tempRoot, "public");
    const configPath = path.join(tempRoot, "assetlinks.config.json");

    try {
      await fs.mkdir(path.join(outDir, "terms"), { recursive: true });
      await fs.writeFile(
        path.join(outDir, "terms", "index.html"),
        "stale",
        "utf8",
      );
      await fs.writeFile(
        configPath,
        JSON.stringify({
          packageName: "com.nearbae.app",
          sha256CertFingerprints: [validFingerprint],
        }),
        "utf8",
      );

      await buildLinksOnly({ outDir, configPath });

      const files = await listFilesRecursive(outDir);
      assert.deepEqual(files, [
        ".well-known/assetlinks.json",
        "404.html",
        "assets/logo.svg",
        "assets/site.css",
        "auth/email-link/index.html",
        "join.html",
      ]);

      const assetLinksRaw = await fs.readFile(
        path.join(outDir, ".well-known", "assetlinks.json"),
        "utf8",
      );
      const assetLinks = JSON.parse(assetLinksRaw);
      assert.deepEqual(assetLinks, [
        {
          relation: ["delegate_permission/common.handle_all_urls"],
          target: {
            namespace: "android_app",
            package_name: "com.nearbae.app",
            sha256_cert_fingerprints: [validFingerprint],
          },
        },
      ]);

      const [emailLinkHtml, notFoundHtml, joinHtml] = await Promise.all([
        fs.readFile(
          path.join(outDir, "auth", "email-link", "index.html"),
          "utf8",
        ),
        fs.readFile(path.join(outDir, "404.html"), "utf8"),
        fs.readFile(path.join(outDir, "join.html"), "utf8"),
      ]);

      assert.doesNotMatch(joinHtml, /<script/i);
      assert.match(joinHtml, /play\.google\.com\/store\/apps\/details\?id=com\.nearbae\.app/);

      for (const [label, html] of [
        ["auth/email-link/index.html", emailLinkHtml],
        ["404.html", notFoundHtml],
        ["join.html", joinHtml],
      ]) {
        assert.doesNotMatch(
          html,
          /href="\/(?:terms|privacy|delete-account)"/,
          `Unexpected unpublished legal link in ${label}`,
        );
        assert.match(html, /\/assets\/logo\.svg/, `Missing logo in ${label}`);
        assert.match(
          html,
          /Nearbae is not affiliated with any delivery platform\./,
          `Missing footer disclaimer in ${label}`,
        );
      }

      assert.doesNotMatch(emailLinkHtml, /<script/i);
      assert.doesNotMatch(emailLinkHtml, /\sstyle=/i);
      assert.match(
        emailLinkHtml,
        /<meta\s+name="robots"\s+content="noindex"\s*\/?>/i,
      );
      assert.match(emailLinkHtml, /<title>Open Nearbae on your phone<\/title>/);
      assert.match(
        emailLinkHtml,
        /https:\/\/play\.google\.com\/store\/apps\/details\?id=com\.nearbae\.app/,
      );
    } finally {
      await fs.rm(tempRoot, { recursive: true, force: true });
    }
  });

  it("firebase.json parses, does not ignore .well-known/assetlinks.json, and sets Phase 2 headers", async () => {
    const raw = await fs.readFile(
      new URL("../firebase.json", import.meta.url),
      "utf8",
    );
    const config = JSON.parse(raw);
    const ignore = config.hosting.ignore;

    assert.ok(Array.isArray(ignore));
    assert.equal(ignore.includes("**/.*"), false);
    assert.equal(globToRegExp("**/.DS_Store").test("a/.DS_Store"), true);
    assert.equal(globToRegExp("**/.DS_Store").test(".DS_Store"), true);
    assert.equal(globToRegExp("**/.env*").test(".env.local"), true);
    for (const pattern of ignore) {
      assert.equal(
        globToRegExp(pattern).test(".well-known/assetlinks.json"),
        false,
        `Ignore pattern ${pattern} must not exclude .well-known/assetlinks.json`,
      );
    }

    const assetLinksHeaderRule = config.hosting.headers.find(
      (rule) => rule.source === "/.well-known/assetlinks.json",
    );
    assert.ok(assetLinksHeaderRule);
    assert.deepEqual(assetLinksHeaderRule.headers, [
      { key: "Content-Type", value: "application/json" },
      { key: "Cache-Control", value: "public, max-age=300" },
    ]);

    const emailLinkHeaderRule = config.hosting.headers.find(
      (rule) => rule.source === "/auth/email-link",
    );
    assert.ok(emailLinkHeaderRule);
    assert.deepEqual(emailLinkHeaderRule.headers, [
      { key: "Cache-Control", value: "no-store" },
      { key: "Referrer-Policy", value: "no-referrer" },
    ]);

    const joinRewrite = config.hosting.rewrites?.find(
      (rule) => rule.source === "/join/**",
    );
    assert.deepEqual(joinRewrite, {
      source: "/join/**",
      destination: "/join.html",
    });

    const globalHeaderRule = config.hosting.headers.find(
      (rule) => rule.source === "**",
    );
    const cspHeader = globalHeaderRule?.headers.find(
      (h) => h.key === "Content-Security-Policy",
    );
    assert.ok(cspHeader);
    assert.match(cspHeader.value, /script-src 'none'/);
  });
});
