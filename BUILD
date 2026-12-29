load("@aspect_rules_js//js:defs.bzl", "js_library")
load("@buildifier_prebuilt//:rules.bzl", "buildifier")
load("@gazelle//:def.bzl", "gazelle")
load("@npm//:defs.bzl", "npm_link_all_packages")

# gazelle:prefix github.com/racosta/monorepo
# gazelle:build_file_name BUILD,BUILD.bazel
gazelle(name = "gazelle")

alias(
    name = "format",
    actual = "//tools/format:format",
)

exports_files([
    ".clang-tidy",
    ".editorconfig",
    ".rustfmt.toml",
    ".shellcheckrc",
    ".taplo.toml",
    ".yamlfmt.yaml",
    ".yamllint.yaml",
    "maven_install.json",
    "pyproject.toml",
])

npm_link_all_packages()

js_library(
    name = "pkg",
    srcs = ["package.json"],
    visibility = ["//visibility:public"],
)

# Formats files in-place and fixes lint issues
buildifier(
    name = "buildifier",
    exclude_patterns = ["./.git/*"],
    lint_mode = "fix",
    mode = "fix",
)

# Checks formatting without modifying files (ideal for CI)
buildifier(
    name = "buildifier.check",
    exclude_patterns = ["./.git/*"],
    lint_mode = "warn",
    mode = "diff",
)
