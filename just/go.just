set shell := ["bash", "-euo", "pipefail", "-c"]

import 'common.just'

# Default target
default: build

# Run Gazelle on the current directory
gazelle *args="":
    bazel run //:gazelle -- {{project_dir}} {{args}}

# Build Go targets
build *targets="//projects/go/...":
    bazel build --config=lint {{targets}}

# Run Go unit tests
test *targets="//projects/go/...":
    bazel test --config=lint {{test_output_options}} {{targets}}

# Inspect coverage for a specific Go package or target
coverage *targets="//projects/go/...":
    bazel coverage --config=lint {{test_output_options}} --combined_report=lcov {{targets}}

# Generate HTML coverage report from the combined LCOV output
coverage-report *targets="//projects/go/...": (coverage targets)
    cd "{{repo_root}}" && \
      genhtml --branch-coverage --legend --num-spaces=2 --output genhtml "$({{bazel}} info output_path)/_coverage/_coverage_report.dat"

# Initialize a Go module using the current directory
[group('current-directory')]
gomod-init:
    cd "{{invocation_directory()}}" && \
        {{bazel}} run @rules_go//go mod init github.com/racosta/monorepo/{{project_dir}}

# Tidy the Go module in the current directory
[group('current-directory')]
gomod-tidy:
    cd "{{invocation_directory()}}" && \
        {{bazel}} run @rules_go//go mod tidy -- -e

# Add the current Go module to the Go workspace
[group('current-directory')]
gowork-use:
    {{bazel}} run @rules_go//go work use {{project_dir}}

# Run the first Go binary in the current directory tree
[group('current-directory')]
run *args="":
    {{bazel}} query "kind('go_binary', //{{project_dir}}/...)" --output=label | \
        head -n 1 | \
        xargs -I{} {{bazel}} run {} -- {{args}}

# Run benchmarks on the first go_test target in the current directory tree
[group('current-directory')]
benchmark *args="":
    {{bazel}} query "kind('go_test', //{{project_dir}}/...)" --output=label | \
        head -n 1 | \
        xargs -I{} {{bazel}} run {} -- -test.bench=. -test.benchmem {{args}}
