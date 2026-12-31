import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
import test from "node:test";

const packageJson = JSON.parse(
  await readFile(new URL("../package.json", import.meta.url), "utf8"),
);
const require = createRequire(import.meta.url);
const esm = await import(packageJson.name);
const commonjs = require(packageJson.name);

test("exposes the ESM entry point", () => {
  assert.equal(esm.greet("Next.js"), "Hello, Next.js!");
  assert.equal(
    esm.createLibrarySummary({ name: "Next.js", version: "1.2.3" }),
    "Next.js v1.2.3",
  );
  assert.equal(esm.default.greet, esm.greet);
});

test("exposes the CommonJS entry point", () => {
  assert.equal(commonjs.greet("Next.js"), "Hello, Next.js!");
  assert.equal(
    commonjs.createLibrarySummary({ name: "Next.js" }),
    "Next.js v0.1.0",
  );
  assert.equal(commonjs.default.greet, commonjs.greet);
});
