"""Extracts a sysroot from a set of package builds."""

load("@bazel_lib//lib:repo_utils.bzl", "repo_utils")

def _extract_sysroot_impl(rctx):
    rctx.file(
        "sysroot/BUILD.bazel",
        """filegroup(
    name = "sysroot",
    srcs = ["."],
    visibility = ["//visibility:public"],
)""",
    )

    host_bsdtar = Label("@bsd_tar_toolchains_%s//:tar" % repo_utils.platform(rctx))
    tar_bin = str(rctx.path(host_bsdtar))

    # Derive the canonical extension prefix from @bookworm_sysroot itself,
    # e.g. ".../external/rules_distroless++apt+bookworm_sysroot" -> "rules_distroless++apt+"
    for pkg_build in rctx.attr.package_builds:
        build_path = rctx.path(pkg_build)

        # Walk up 3 levels: <pkg>/amd64/BUILD.bazel -> rules_distroless++apt+bookworm_sysroot
        apt_repo_dir = build_path.dirname.dirname.dirname
        ext_root = apt_repo_dir.dirname
        prefix = apt_repo_dir.basename.split("bookworm_sysroot")[0]

        content = rctx.read(pkg_build)
        for line in content.splitlines():
            if "//:data" in line and "actual = " in line:
                repo_name = line.split('"')[1].split("//:")[0].lstrip("@")
                pkg_dir = ext_root.get_child(prefix + repo_name)
                tar_files = [f for f in pkg_dir.readdir() if f.basename.startswith("data.tar")]
                if not tar_files:
                    fail("No data.tar* found in %s" % pkg_dir)
                result = rctx.execute([
                    tar_bin,
                    "--extract",
                    "--no-same-owner",
                    "--no-same-permissions",
                    "--file",
                    str(tar_files[0]),
                    "--directory",
                    "sysroot",
                ])
                if result.return_code != 0:
                    fail("Failed extracting %s:\n%s%s" % (tar_files[0], result.stdout, result.stderr))
                break

    if hasattr(rctx, "repo_metadata"):
        return rctx.repo_metadata(reproducible = True)
    return None

extract_sysroot = repository_rule(
    implementation = _extract_sysroot_impl,
    attrs = {
        "package_builds": attr.label_list(
            mandatory = True,
            allow_files = True,
        ),
    },
)
