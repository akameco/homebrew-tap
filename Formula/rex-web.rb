class RexWeb < Formula
  desc "Use your Mac's Rex terminal sessions from your phone over Tailscale"
  homepage "https://github.com/akameco/rex-web"
  url "https://github.com/akameco/rex-web/releases/download/v0.1.0/rex-web-v0.1.0.tar.gz"
  sha256 "cc1f09340ffdd6fcd464260f3de7c59445a609627b2d72b96cc1fa3e457524d1"
  license "MIT"

  depends_on :macos
  depends_on "bun"

  def install
    libexec.install Dir["*"]
    (bin/"rex-web").write <<~SH
      #!/bin/sh
      export REX_WEB_INSTALL_DIR="#{opt_libexec}"
      export REX_WEB_BUN_BIN="#{Formula["bun"].opt_bin}/bun"
      exec "#{Formula["bun"].opt_bin}/bun" "#{opt_libexec}/cli.js" "$@"
    SH
    (bin/"rex-web").chmod 0755
  end

  def caveats
    <<~EOS
      Run setup to register the LaunchAgent and publish on your tailnet:
        rex-web setup

      After `brew upgrade rex-web`, the running server picks up the new version
      automatically within a minute (or run `rex-web restart` immediately).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rex-web --version")
  end
end
