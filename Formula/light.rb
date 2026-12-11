# Rendered by scripts/render-homebrew-formula.sh for each release and pushed to jdtzmn/homebrew-light. Do not edit the
# tap's copy by hand.
class Light < Formula
  desc "Runs stock Pi sessions behind a broker"
  homepage "https://github.com/jdtzmn/light"
  version "0.1.0-beta.4"
  license "MIT"

  # The host needs Node >= 24.8; node@24 is keg-only, so the wrappers below point at it.
  depends_on "node@24"

  on_macos do
    on_arm do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "9748147810d5fe7e6cf167573287070d735c82ce1bf4ab7e690abea644e59510"
    end
    on_intel do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "569cd59f9272fb2fa00cf673c7bc748e1d2da132549b98702cff0dda3182d5b5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1c229459c463458008d13bc9131d04ddec8a47b34c1b22650931ef48407c1c3a"
    end
    on_intel do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fa8f0a60d6596f3436f659f95d58a44931f03b4279212eb0046aa9b360398151"
    end
  end

  def install
    # The archive is an install prefix: lightd finds share/light/<version>/host beside its own bin/.
    libexec.install "bin", "share"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.md"

    # Wrappers rather than symlinks or write_env_script, so a LIGHT_NODE the user sets wins, and the real binaries
    # keep their names (`pkill -x lightd`).
    node = formula_opt_bin("node@24")/"node"
    %w[light lightd].each do |name|
      (bin/name).write <<~SH
        #!/bin/sh
        export LIGHT_NODE="${LIGHT_NODE:-#{node}}"
        exec "#{libexec}/bin/#{name}" "$@"
      SH
    end
  end

  def caveats
    <<~EOS
      Light runs on node@24; set LIGHT_NODE to use another Node (>= 24.8).

      Each lightd runs the host files of the release it came from, and `brew upgrade` removes the old release. A
      lightd without its files keeps its sessions, but cannot start a host for a new one. Upgrade while no session is
      running, or keep the old release with
        HOMEBREW_NO_INSTALL_CLEANUP=1 brew upgrade light
      and stop the old lightd (`pkill -x lightd`) once its sessions are done.
    EOS
  end

  test do
    # No session: starting one needs a terminal and a model.
    ENV["HOME"] = testpath
    ENV["LIGHT_SOCKET"] = testpath/"light.sock"
    assert_match "light #{version}", shell_output("#{bin}/light --version")
    assert_match "SESSION", shell_output("#{bin}/light ls")
  end
end
