#!/usr/bin/env fish

function prompt_for_value -a prompt default_value
    set -l value
    read -P "$prompt [$default_value]: " value
    if test -z "$value"
        printf '%s\n' "$default_value"
    else
        printf '%s\n' (string trim -- "$value")
    end
end

function ensure_command -a command_name
    if not command -q "$command_name"
        echo "Missing required command: $command_name" >&2
        exit 1
    end
end

function validate_pattern -a pattern label value
    if not string match -qr -- "$pattern" "$value"
        printf 'Invalid %s: %s\n' "$label" "$value" >&2
        exit 1
    end
end

function write_npmrc -a owner
    printf '%s\n' "@$owner:registry=https://npm.pkg.github.com" \
        '//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}' >.npmrc
end

function update_project_files -a owner package_name repo_name codename description
    set -l keyword_inputs typescript library github-packages "$package_name" "$repo_name" "$codename"

    node -e '
const fs = require("fs");
const pkgPath = "package.json";
const pkg = JSON.parse(fs.readFileSync(pkgPath, "utf8"));
const oldPackageName = pkg.name;
const owner = process.argv[1];
const packageName = process.argv[2];
const repoName = process.argv[3];
const codename = process.argv[4];
const description = process.argv[5];
const keywordValues = process.argv.slice(6);

const filteredKeywords = keywordValues
  .map((value) => String(value).trim())
  .filter(Boolean)
  .map((value) => value.toLowerCase());

pkg.name = `@${owner}/${packageName}`;
pkg.description = description;
pkg.keywords = [...new Set(filteredKeywords)];
pkg.repository = {
  type: "git",
  url: `git+https://github.com/${owner}/${repoName}.git`,
};
pkg.bugs = {
  url: `https://github.com/${owner}/${repoName}/issues`,
};
pkg.homepage = `https://github.com/${owner}/${repoName}#readme`;
fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + "\n");

for (const typeTestPath of ["test/types/index.mts", "test/types/index.cts"]) {
  if (fs.existsSync(typeTestPath)) {
    const typeTest = fs.readFileSync(typeTestPath, "utf8");
    fs.writeFileSync(typeTestPath, typeTest.replaceAll(oldPackageName, pkg.name));
  }
}

const licensePath = "LICENSE";
if (fs.existsSync(licensePath)) {
  const license = fs.readFileSync(licensePath, "utf8");
  const updatedLicense = license.replace(
    /Copyright \(c\) \d{4} [^\n]+/,
    `Copyright (c) ${new Date().getFullYear()} ${owner}`,
  );
  fs.writeFileSync(licensePath, updatedLicense);
}

const lockPath = "package-lock.json";
if (fs.existsSync(lockPath)) {
  const lock = JSON.parse(fs.readFileSync(lockPath, "utf8"));
  lock.name = pkg.name;
  lock.version = pkg.version;
  const rootPackage = lock.packages?.[""];
  if (rootPackage) {
    rootPackage.name = pkg.name;
    rootPackage.version = pkg.version;
    rootPackage.license = pkg.license;
  }
  fs.writeFileSync(lockPath, JSON.stringify(lock, null, 2) + "\n");
}

const readme = [
  `# ${codename} - \`@${owner}/${packageName}\``,
  "",
  description,
  "",
  "## Quick start",
  "",
  "```bash",
  `npm install @${owner}/${packageName}`,
  "```",
  "",
  "## Development",
  "",
  "```bash",
  "npm ci",
  "npm test",
  "```",
  "",
  "## Publishing",
  "",
  "This package is configured for GitHub Packages. Set `NODE_AUTH_TOKEN` when publishing locally, or push a `v`-prefixed tag that matches `package.json` to use GitHub Actions.",
  "",
  "## Repository",
  "",
  `[${owner}/${repoName}](https://github.com/${owner}/${repoName})`,
  "",
  "## License",
  "",
  "MIT",
  "",
].join("\n");
fs.writeFileSync("README.md", readme + "\n");

const publishPath = ".github/workflows/publish.yml";
const publish = fs.readFileSync(publishPath, "utf8");
const scopePattern = /scope: "@[^"]+"/;
if (!scopePattern.test(publish)) {
  throw new Error("Could not find the GitHub Packages scope in .github/workflows/publish.yml");
}
const updatedPublish = publish.replace(scopePattern, `scope: "@${owner}"`);
fs.writeFileSync(publishPath, updatedPublish);
' "$owner" "$package_name" "$repo_name" "$codename" "$description" $keyword_inputs
end

function print_summary -a owner package_name repo_name codename description
    printf "\nUpdated package metadata:\n"
    printf "  scope: %s\n" "@$owner"
    printf "  name: %s\n" "$package_name"
    printf "  repo: %s\n" "$repo_name"
    printf "  codename: %s\n" "$codename"
    printf "  description: %s\n" "$description"
    printf "\nNext steps:\n"
    printf "  npm ci\n"
    printf "  npm test\n"
    printf "  Set NODE_AUTH_TOKEN before publishing locally; it is not written to .npmrc.\n"
    printf "\n"
end

function main
    ensure_command node

    set -l owner (string lower -- (prompt_for_value "GitHub owner/org for package scope" "your-org"))
    set -l package_name (prompt_for_value "Package name (without scope)" "my-library")
    set -l repo_name (prompt_for_value "Repository name" "$package_name")
    set -l codename (prompt_for_value "Codename" "atlas")
    set -l description (prompt_for_value "Short package description" "A minimal TypeScript library")

    validate_pattern '^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$' "GitHub owner" "$owner"
    validate_pattern '^[a-z0-9][a-z0-9._-]*$' "package name" "$package_name"
    validate_pattern '^[A-Za-z0-9_.-]+$' "repository name" "$repo_name"

    if test (string length -- "$owner") -gt 39
        echo "GitHub owner names cannot exceed 39 characters." >&2
        exit 1
    end

    update_project_files "$owner" "$package_name" "$repo_name" "$codename" "$description"
    or exit $status
    write_npmrc "$owner"
    or exit $status
    print_summary "$owner" "$package_name" "$repo_name" "$codename" "$description"
end

main $argv
