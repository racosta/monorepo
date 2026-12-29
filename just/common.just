bazel := env_var_or_default("BAZEL", "bazelisk")
repo_root := justfile_directory()
# Relative path from repo root to the directory where `just` was invoked
project_dir := trim_start_match(invocation_directory(), justfile_directory() + "/")
test_output_options := env_var_or_default("TEST_OUTPUT_OPTIONS", "--test_output=errors")
