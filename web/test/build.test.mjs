import assert from "node:assert/strict";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";
import { build } from "../build.mjs";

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
});
