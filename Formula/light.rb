# Rendered by scripts/render-homebrew-formula.sh for each release and pushed to jdtzmn/homebrew-light. Do not edit the
# tap's copy by hand.
class Light < Formula
  desc "Runs stock Pi sessions behind a broker"
  homepage "https://github.com/jdtzmn/light"
  version "0.1.0-beta.6"
  license "MIT"

  # The host needs Node >= 24.8. CI runs the tests on Homebrew's current node nightly, so a new major that breaks Light
  # shows up there first. The wrappers below point at this node, so another node earlier on PATH does not change it.
  depends_on "node"

  on_macos do
    on_arm do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "90564474a32e94250b1056ce4644e2153eaad36e0a4d0857c52197c8d5b4cf00"
    end
    on_intel do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "09220dae7c5a82b94375dd26b689d2064238cb4fbb4bdeec9ac5a6fc00de31e0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5280179b51cd0b61a855c86e5b45f3364d647f1a08db7d8b1f65355267bcb8f3"
    end
    on_intel do
      url "https://github.com/jdtzmn/light/releases/download/v#{version}/light-#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ab49126806c9eb2b106bcb428f4f8417b040d254ebb38c1d4f3e295611d00bdd"
    end
  end

  def install
    # The archive is an install prefix: lightd finds share/light/<version>/host beside its own bin/.
    libexec.install "bin", "share"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.md"

    # Wrappers rather than symlinks or write_env_script, so a LIGHT_NODE the user sets wins, and the real binaries
    # keep their names (`pkill -x lightd`).
    node = formula_opt_bin("node")/"node"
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
      Light runs on Homebrew's node; set LIGHT_NODE to use another Node (>= 24.8).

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
