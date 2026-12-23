class Tailrex < Formula
  desc "Use your Mac's Rex terminal sessions from your phone over Tailscale"
  homepage "https://github.com/akameco/tailrex"
  url "https://github.com/akameco/tailrex/releases/download/v0.3.1/tailrex-v0.3.1.tar.gz"
  sha256 "e79b5a7258f9bfe60bc1ee8e76ed9e0c526c9edec5c5f883ee40403041a54f77"
  license "MIT"

  bottle do
    root_url "https://github.com/akameco/tailrex/releases/download/v0.3.1"
    sha256 cellar: :any_skip_relocation, all: "4f2ecc7c3f9f1dcd6f02e2ac52d1fcd8b911ec367c7c6d2d195e3dd72b5758f7"
  end

  depends_on :macos
  depends_on "bun"

  def install
    libexec.install Dir["*"]
    (bin/"tailrex").write <<~'SH'
      #!/bin/sh
      set -eu
      SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
      KEG_DIR="$(dirname -- "$SCRIPT_DIR")"
      if [ -d "$KEG_DIR/opt/tailrex/libexec" ]; then
        INSTALL_DIR="$KEG_DIR/opt/tailrex/libexec"
        BREW_PREFIX="$KEG_DIR"
      elif [ -d "$KEG_DIR/libexec" ]; then
        INSTALL_DIR="$KEG_DIR/libexec"
        BREW_PREFIX="$(dirname -- "$(dirname -- "$(dirname -- "$KEG_DIR")")")"
        if [ -d "$BREW_PREFIX/opt/tailrex/libexec" ]; then
          INSTALL_DIR="$BREW_PREFIX/opt/tailrex/libexec"
        fi
      else
        echo "tailrex: libexec not found" >&2
        exit 1
      fi
      if [ -x "$BREW_PREFIX/opt/bun/bin/bun" ]; then
        BUN_BIN="$BREW_PREFIX/opt/bun/bin/bun"
      else
        BUN_BIN="$(command -v bun)"
      fi
      export TAILREX_INSTALL_DIR="$INSTALL_DIR"
      export TAILREX_BUN_BIN="$BUN_BIN"
      exec "$BUN_BIN" "$INSTALL_DIR/cli.js" "$@"
    SH
    (bin/"tailrex").chmod 0755
  end

  def caveats
    <<~EOS
      Run setup to register the LaunchAgent and publish on your tailnet:
        tailrex setup

      After `brew upgrade tailrex`, the running server picks up the new version
      automatically within a minute (or run `tailrex restart` immediately).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tailrex --version")
  end
end
