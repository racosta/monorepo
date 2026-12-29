set shell := ["bash", "-euo", "pipefail", "-c"]

import 'common.just'

# Build C++ targets
build *targets="//projects/cpp/...":
    bazel build --config=lint {{targets}}

# Run C++ unit tests (GoogleTest / ApprovalTests)
test *targets="//projects/cpp/...":
    bazel test --config=lint {{test_output_options}} {{targets}}

# Debug a failing C++ build or link step with sandbox preserved
debug-build *targets="//projects/cpp/...":
    bazel build --config=lint --verbose_failures --sandbox_debug {{targets}}

# Inspect coverage for a specific C++ package or target
coverage *targets="//projects/cpp/...":
    bazel coverage --config=lint {{test_output_options}} --combined_report=lcov {{targets}}

# Generate HTML coverage report from the combined LCOV output
coverage-report *targets="//projects/cpp/...": (coverage targets)
    cd "{{repo_root}}" && \
      genhtml --branch-coverage --legend --num-spaces=2 --output genhtml "$({{bazel}} info output_path)/_coverage/_coverage_report.dat"
