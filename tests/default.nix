# Checks run by `nix flake check` on the commands embedded in ../ssh.toml.
{pkgs}: let
  channel = builtins.fromTOML (builtins.readFile ../ssh.toml);

  # television hands these strings to `sh -c`, so they are linted as POSIX sh.
  script = name: command:
    pkgs.writeText "ssh-toml-${name}.sh" ''
      #!/bin/sh
      ${command}
    '';
in {
  shellcheck =
    pkgs.runCommand "check-ssh-toml-shellcheck" {
      nativeBuildInputs = [pkgs.shellcheck];
    } ''
      shellcheck ${script "source" channel.source.command}
      # SC2046: the preview relies on word splitting to hand every file
      # found under ~/.ssh to awk as a separate argument.
      shellcheck --exclude=SC2046 ${script "preview" channel.preview.command}
      shellcheck ${script "connect" channel.actions.connect.command}
      touch "$out"
    '';

  # Runs source.command against the fake home of ./fixtures and compares the
  # hosts it lists with ./fixtures/expected-hosts. The output is sorted because
  # `grep -R` walks ~/.ssh in directory order.
  source =
    pkgs.runCommand "check-ssh-toml-source" {
      nativeBuildInputs = [pkgs.gnugrep pkgs.gawk pkgs.diffutils];
    } ''
      export HOME=${./fixtures/home}
      sh -c ${pkgs.lib.escapeShellArg channel.source.command} | sort > actual
      diff -u ${./fixtures/expected-hosts} actual
      touch "$out"
    '';
}
