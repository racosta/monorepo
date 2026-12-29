set shell := ["bash", "-euo", "pipefail", "-c"]

import 'common.just'

# Default target
default: build

# Build Python targets (including Cython extensions)
build *targets="//projects/python/...":
    bazel build --config=lint {{targets}}

# Run Python tests with deterministic hashing
test *targets="//projects/python/...":
    bazel test --config=lint --test_env=PYTHONHASHSEED=0 {{test_output_options}} {{targets}}

# Inspect coverage for a specific Python package or target
coverage *targets="//projects/python/...":
    bazel coverage --config=lint {{test_output_options}} --combined_report=lcov {{targets}}

# Generate HTML coverage report from the combined LCOV output
coverage-report *targets="//projects/python/...": (coverage targets)
    cd "{{repo_root}}" && \
      genhtml --branch-coverage --legend --num-spaces=2 --output genhtml "$({{bazel}} info output_path)/_coverage/_coverage_report.dat"


# Run the first Python binary in the current directory tree
[group('current-directory')]
run *args="":
    {{bazel}} query "kind('py_binary', //{{project_dir}}/...)" --output=label | \
        head -n 1 | \
        xargs -I{} {{bazel}} run {} -- {{args}}
