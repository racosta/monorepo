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

    for pkg_build in rctx.attr.package_builds:
        content = rctx.read(pkg_build)
        for line in content.splitlines():
            if "//:data" in line and "actual = " in line:
                repo_name = line.split('"')[1].split("//:")[0].lstrip("@")

                # Triggers lazy fetch of @<repo_name> on a clean cache
                pkg_dir = rctx.path(Label("@%s//:BUILD.bazel" % repo_name)).dirname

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

    # Rewrite absolute symlinks inside sysroot/ to relative paths so they resolve
    # inside the sysroot instead of pointing to the host (or getting pruned).
    relativize = rctx.execute([
        "python3",
        "-c",
        """
import os
root = os.path.abspath("sysroot")
for dirpath, dirnames, filenames in os.walk(root):
    for name in filenames + dirnames:
        full = os.path.join(dirpath, name)
        if os.path.islink(full):
            target = os.readlink(full)
            if os.path.isabs(target):
                rel = os.path.relpath(os.path.join(root, target.lstrip("/")), dirpath)
                os.unlink(full)
                os.symlink(rel, full)
""",
    ])
    if relativize.return_code != 0:
        fail("Failed relativizing symlinks:\n%s%s" % (relativize.stdout, relativize.stderr))

    # Remove dangling symlinks (e.g. libasan.so -> missing libasan8 package)
    # so Bazel's sandboxer doesn't fail with IOException on unsupported file types.
    cleanup = rctx.execute([
        "find",
        "sysroot",
        "-xtype",
        "l",
        "-delete",
    ])
    if cleanup.return_code != 0:
        fail("Failed cleaning dangling symlinks:\n%s%s" % (cleanup.stdout, cleanup.stderr))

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
