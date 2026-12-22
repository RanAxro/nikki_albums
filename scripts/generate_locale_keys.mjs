#!/usr/bin/env node

import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const scriptDirectory = path.dirname(fileURLToPath(import.meta.url));
const repositoryRoot = path.resolve(scriptDirectory, "..");
const projectRoot = path.join(repositoryRoot, "src", "nikki_albums");

const sourceDirectory = "assets/localizations";
const templateFile = "zh-CN.json";
const outputDirectory = "lib/gen";
const outputFile = "locale_keys.dart";

const sourcePath = path.join(projectRoot, sourceDirectory);
const templatePath = path.join(sourcePath, templateFile);
const generatedPath = path.join(projectRoot, outputDirectory, outputFile);

if (!existsSync(sourcePath)) {
  throw new Error(`Localization directory does not exist: ${sourcePath}`);
}

if (!existsSync(templatePath)) {
  throw new Error(`Template localization file does not exist: ${templatePath}`);
}

const generatorArguments = [
  "run",
  "easy_localization:generate",
  "-S",
  sourceDirectory,
  "-s",
  templateFile,
  "-O",
  outputDirectory,
  "-o",
  outputFile,
  "-f",
  "keys",
];

const isWindows = process.platform === "win32";
const dartCommand = ["dart", ...generatorArguments].join(" ");
const [command, commandArguments] = isWindows
  ? [
      process.env.ComSpec ?? "cmd.exe",
      ["/d", "/s", "/c", dartCommand],
    ]
  : ["dart", generatorArguments];

const result = spawnSync(command, commandArguments, {
  cwd: projectRoot,
  stdio: "inherit",
});

if (result.error) {
  throw new Error(`Unable to run the Dart generator: ${result.error.message}`);
}

if (result.status !== 0) {
  throw new Error(
    `easy_localization generator failed with exit code ${result.status}.`,
  );
}

if (!existsSync(generatedPath)) {
  throw new Error(
    `The generator finished without creating: ${generatedPath}`,
  );
}

console.log(`Generated locale keys: ${generatedPath}`);
