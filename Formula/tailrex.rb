class Tailrex < Formula
  desc "Use your Mac's Rex terminal sessions from your phone over Tailscale"
  homepage "https://github.com/akameco/tailrex"
  url "https://github.com/akameco/tailrex/releases/download/v0.2.0/tailrex-v0.2.0.tar.gz"
  sha256 "3cd49c9f7945275b5dd675acd2e3797df7985ad4834a8d8028ac82b288304ea6"
  license "MIT"

  depends_on :macos
  depends_on "bun"

  def install
    libexec.install Dir["*"]
    (bin/"tailrex").write <<~SH
      #!/bin/sh
      export TAILREX_INSTALL_DIR="#{opt_libexec}"
      export TAILREX_BUN_BIN="#{Formula["bun"].opt_bin}/bun"
      exec "#{Formula["bun"].opt_bin}/bun" "#{opt_libexec}/cli.js" "$@"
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
