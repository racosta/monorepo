load("@rules_rust//rust:defs.bzl", "rust_binary", "rust_test")

rust_binary(
    name = "hello",
    srcs = ["src/main.rs"],
    edition = "2021",
)

rust_binary(
    name = "true",
    srcs = ["src/bin/true.rs"],
    edition = "2021",
)

rust_binary(
    name = "false",
    srcs = ["src/bin/false.rs"],
    edition = "2021",
)

rust_test(
    name = "integration_test",
    srcs = ["tests/cli.rs"],
    data = [
        ":false",
        ":hello",
        ":true",
    ],
    env = {
        "HELLO_BIN": "$(rlocationpath :hello)",
        "TRUE_BIN": "$(rlocationpath :true)",
        "FALSE_BIN": "$(rlocationpath :false)",
    },
    deps = [
        "@crates//:assert_cmd",
        "@crates//:pretty_assertions",
        "@rules_rust//rust/runfiles",
    ],
)
