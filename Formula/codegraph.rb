class Codegraph < Formula
  desc "Local-first code intelligence for AI coding agents"
  homepage "https://github.com/colbymchenry/codegraph"
  version "1.6.7" # CODEGRAPH_VERSION
  license "MIT"

  # Checksums come from the upstream release's SHA256SUMS asset.
  # scripts/bump-formula.rb rewrites the marked lines on every release.
  base = "https://github.com/colbymchenry/codegraph/releases/download/v#{version}"

  on_macos do
    on_arm do
      url "#{base}/codegraph-darwin-arm64.tar.gz"
      sha256 "76ed0835ec605ee7c3542325c33af358e53f75db9280eae1eea6636f62f7542e" # CODEGRAPH_SHA_darwin_arm64
    end

    on_intel do
      url "#{base}/codegraph-darwin-x64.tar.gz"
      sha256 "7948dfea4a74d63bfb68c700091de89dbd372e76c47ba9ce56fecb021afa430e" # CODEGRAPH_SHA_darwin_x64
    end
  end

  on_linux do
    on_arm do
      url "#{base}/codegraph-linux-arm64.tar.gz"
      sha256 "bc1628a1c1aed58db08976fcbf7f297c9a166b6a112c09ca08c588549c4e4dec" # CODEGRAPH_SHA_linux_arm64
    end

    on_intel do
      url "#{base}/codegraph-linux-x64.tar.gz"
      sha256 "55910bef8053997c5ffd0224e87d6543a498f0ad7ac320458fb33df662217a16" # CODEGRAPH_SHA_linux_x64
    end
  end

  def install
    # Each archive contains one top-level codegraph-<target>/ directory holding
    # the vendored Node runtime, the compiled app, and bin/codegraph.
    bundle = Dir.children(".").find { |entry| entry.start_with?("codegraph-") }
    prefix.install Dir["#{bundle}/*"]
    chmod 0755, bin/"codegraph"
  end

  def caveats
    <<~EOS
      This formula is managed by Homebrew. Do not run `codegraph upgrade`;
      use `brew upgrade codegraph` instead.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/codegraph --version")
  end
end
