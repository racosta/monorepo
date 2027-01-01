use assert_cmd::Command;
use pretty_assertions::assert_eq;
use runfiles::{Runfiles, rlocation};

fn bin_command(env_var: &str) -> Command {
  let r = Runfiles::create().expect("Failed to create Runfiles");
  let rpath = std::env::var(env_var).unwrap_or_else(|_| panic!("{env_var} env var not set"));
  let bin_path =
    rlocation!(r, &rpath).unwrap_or_else(|| panic!("Failed to resolve {rpath} in runfiles"));

  Command::new(bin_path)
}

#[test]
fn runs() {
  let mut cmd = bin_command("HELLO_BIN");
  let output = cmd.output().expect("fail");
  assert!(output.status.success());
  let stdout = String::from_utf8(output.stdout).expect("invalid UTF-8");
  assert_eq!(stdout, "Hello, world!\n");
}

#[test]
fn true_ok() {
  let mut cmd = bin_command("TRUE_BIN");
  cmd.assert().success();
}

#[test]
fn false_not_ok() {
  let mut cmd = bin_command("FALSE_BIN");
  cmd.assert().failure();
}
