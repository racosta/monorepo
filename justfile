set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

import 'just/common.just'

# Submodules
mod cpp 'just/cpp.just'
mod go 'just/go.just'
mod py 'just/py.just'

# Show available commands grouped by category
default:
    @just --list --list-submodules --unsorted

# Build targets (defaults to all)
[group('bazel')]
build *targets="//...":
    bazel build --config=lint {{targets}}

# Run tests (defaults to all)
[group('bazel')]
test *targets="//...":
    bazel test --config=lint {{targets}}

# Run unified multi-language LCOV coverage across the monorepo
[group('bazel')]
coverage *targets="//...":
    bazel coverage --config=lint {{test_output_options}} --combined_report=lcov {{targets}}
    @echo "Combined LCOV report: bazel-out/_coverage/_coverage_report.dat"

# Generate an HTML coverage summary locally using genhtml (from lcov)
[group('bazel')]
coverage-report *targets="//...": (coverage targets)
    cd "{{repo_root}}" && \
      genhtml --branch-coverage --legend --num-spaces=2 --output genhtml "$({{bazel}} info output_path)/_coverage/_coverage_report.dat"
    @echo "Open coverage_html/index.html in your browser"

# Run full CI suite matching GitHub Actions
[group('bazel')]
ci:
    bazel build --config=lint //...
    bazel test --config=lint //...

# Run formatting aspects
[group('bazel')]
format:
    bazel run //:format

# Sync Bzlmod lockfile and check formatting
[group('deps')]
tidy:
    bazel mod tidy
    bazel run //:buildifier

# Clean Bazel output base or convenience symlinks
[group('maintenance')]
clean *flags="":
    bazel clean {{flags}}

# Remove all Bazel output and reset the workspace to pristine state
[group('maintenance')]
pristine *flags="":
    bazel clean --expunge {{flags}}
