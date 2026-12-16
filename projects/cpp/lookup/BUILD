load("@rules_cc//cc:defs.bzl", "cc_library", "cc_test")

cc_library(
    name = "lookup",
    srcs = ["lookup.cpp"],
    hdrs = ["lookup.h"],
    visibility = ["//visibility:public"],
    deps = ["@sqlite3"],
)

cc_test(
    name = "lookup_test",
    srcs = ["lookup_test.cpp"],
    deps = [
        ":lookup",
        "@googletest//:gtest",
        "@googletest//:gtest_main",
    ],
)
