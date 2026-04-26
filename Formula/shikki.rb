class Shikki < Formula
  desc "Sovereign workspace orchestrator — agent-agnostic AI dev environment"
  homepage "https://obyw.one"
  version "0.1.0"
  license "AGPL-3.0-or-later"

  on_macos do
    on_arm do
      url "https://github.com/obyw-one/shikki/releases/download/v0.1.0/shikki-v0.1.0-macos-arm64.tar.gz"
      sha256 "REPLACE_AT_RELEASE_TIME_arm64"
    end
    on_intel do
      url "https://github.com/obyw-one/shikki/releases/download/v0.1.0/shikki-v0.1.0-macos-x86_64.tar.gz"
      sha256 "REPLACE_AT_RELEASE_TIME_x86_64"
    end
  end

  depends_on :macos
  depends_on "postgresql@17"  # Native PG, per project_infra-roadmap-2026-04
  # Optional: add more deps as setup-e2e probes them

  def install
    bin.install "shi"
    bin.install "shikki-mcp"
    # Man pages and completions if produced by build:
    # man1.install "shi.1" if File.exist?("shi.1")
    # bash_completion.install "completions/shi.bash" if File.exist?("completions/shi.bash")
    # zsh_completion.install "completions/_shi" if File.exist?("completions/_shi")
    # fish_completion.install "completions/shi.fish" if File.exist?("completions/shi.fish")
  end

  def post_install
    (var/"shikki").mkpath
    # Note: do NOT run setup.sh here. User runs `shi setup` explicitly
    # so they control timing and see TUI progress.
  end

  def caveats
    <<~EOS
      Shikki is installed but not yet bootstrapped. Run:

        shi setup

      This will provision the local PostgreSQL@17 instance, write
      .mcp.json with the right env block, and link required symlinks.

      First run takes ~30s. Re-running is idempotent.

      Documentation: https://github.com/obyw-one/shikki
      Issue tracker: https://github.com/obyw-one/shikki/issues
    EOS
  end

  service do
    # Future: shikki-mcp could run as a brew service. Defer until
    # multi-instance contract (project_shikki-multi-instance-architecture)
    # is fully wired. Leave this as a placeholder block:
    # run [opt_bin/"shikki-mcp", "--instance", "default"]
    # keep_alive true
    # log_path var/"log/shikki.log"
    # error_log_path var/"log/shikki.err"
  end

  test do
    # `brew test shikki` — runs after install, must exit 0
    output = shell_output("#{bin}/shi --version")
    assert_match "shikki", output.downcase

    # Health-check probe (binary refuses to fail audibly even without DB):
    system bin/"shikki-mcp", "--help"
  end
end
