import { describe, it, expect } from "vitest";
import { readFileSync, readdirSync, statSync, mkdtempSync, cpSync, rmSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const REPO = fileURLToPath(new URL("../../", import.meta.url));
const DIRECTORY = join(REPO, "directory/payit2");

// The Claude directory's allowed list for an organization that is not Verified.
const ALLOWED = /\.(md|txt|json|ya?ml|png|jpe?g|gif|webp|ico)$/i;

const walk = (root: string, rel = ""): string[] =>
  readdirSync(join(root, rel)).flatMap((name) => {
    const path = join(rel, name);
    return statSync(join(root, path)).isDirectory() ? walk(root, path) : [path];
  });

describe("directory copy of the plugin (directory/payit2)", () => {
  it("holds only file types the directory accepts from an unverified organization", () => {
    const refused = walk(DIRECTORY).filter((f) => f !== "LICENSE" && !ALLOWED.test(f));
    expect(refused).toEqual([]);
  });

  it("is a plugin folder, not a marketplace", () => {
    const manifest = JSON.parse(readFileSync(join(DIRECTORY, ".claude-plugin/plugin.json"), "utf8"));
    expect(manifest.name).toBe("payit2");
    expect(walk(DIRECTORY)).not.toContain(".claude-plugin/marketplace.json");
  });

  it("keeps every skill, the agent and the connector from plugin/", () => {
    const files = walk(DIRECTORY);
    for (const f of walk(join(REPO, "plugin")).filter((f) => !f.startsWith("hooks/") && !f.startsWith("scripts/"))) {
      expect(files).toContain(f);
    }
  });

  it("says nothing runs on your computer, and no longer mentions the scripts", () => {
    const readme = readFileSync(join(DIRECTORY, "README.md"), "utf8");
    expect(readme).toContain("Nothing runs on your computer.");
    expect(readme).not.toContain("three small scripts");
  });

  it("matches a fresh ./build-directory.sh run (rebuild and commit after editing plugin/)", () => {
    const tmp = mkdtempSync(join(tmpdir(), "payit2-directory-"));
    try {
      cpSync(join(REPO, "plugin"), join(tmp, "plugin"), { recursive: true });
      cpSync(join(REPO, "build-directory.sh"), join(tmp, "build-directory.sh"));
      execFileSync("bash", [join(tmp, "build-directory.sh")], { stdio: "pipe" });
      const fresh = join(tmp, "directory/payit2");
      const files = walk(fresh).sort();
      expect(walk(DIRECTORY).sort()).toEqual(files);
      for (const f of files) {
        expect(readFileSync(join(DIRECTORY, f)).equals(readFileSync(join(fresh, f))), f).toBe(true);
      }
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });
});
