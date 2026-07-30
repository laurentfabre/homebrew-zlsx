# Homebrew formula for the zlsx CLI.
#
# This file is a template meant to live in a personal Homebrew tap —
# typically https://github.com/<user>/homebrew-zlsx — so users install
# it with:
#
#   brew tap <user>/zlsx
#   brew install zlsx
#
# On each release tag, the release workflow publishes per-platform
# tarballs to GitHub Releases. Bump `version` below and update the two
# macOS sha256 entries (arm and intel) from the SHA256SUMS asset, then
# commit to the tap repo.
#
# The formula ships only the CLI binary. The C library (libzlsx.dylib,
# libzlsx.a) and the header (include/zlsx.h) are also included in the
# tarball so downstream C consumers can install them manually.

class Zlsx < Formula
  desc "Tiny, read-only .xlsx parser + CLI (Zig, no third-party deps)"
  homepage "https://github.com/laurentfabre/zlsx"
  # Keep version synced with build.zig.zon — the smoke `test do` block
  # exercises both `zlsx` and `zlsx-extract-images`, and the latter
  # only ships in 0.3.0+ tarballs. If you cherry-pick this template
  # into a tap pinned to an older release, also drop the
  # zlsx-extract-images line from the test block.
  version "0.5.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "a7785c8bc3a0fa7ed2bd36e0bd8629fbcf0e497fb4f025c1233dadad63959d0c"
    else
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "ebf7dbf9bd96923490e9c32f9b901a1681363be8c2914c4313abefbd624207a2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-aarch64-linux-musl.tar.gz"
      sha256 "d4039140fb56b065df2872bc7ed7a78ba390d53ace1277534ec32e74c222ab74"
    else
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-x86_64-linux-musl.tar.gz"
      sha256 "da85d25ba7f333203b6231159b1d168c423745cebbee5402f4c20fda480a29d6"
    end
  end

  def install
    # 0.3.0+ tarballs ship two binaries: the main `zlsx` CLI and
    # `zlsx-extract-images` (standalone OOXML image extractor that
    # uses the new zlsx_pkg package layer). `bin.install Dir["bin/*"]`
    # picks up both regardless of platform suffix.
    bin.install Dir["bin/*"]
    lib.install Dir["lib/*"]
    include.install "include/zlsx.h"
    doc.install "README.md"
  end

  test do
    # Basic sanity: --help prints usage.
    assert_match "usage: zlsx", shell_output("#{bin}/zlsx --help")
    # extract-images binary is present (0.3.0+) and prints its usage
    # banner on stderr when invoked with no args. Exit code 1 is the
    # documented bad-usage signal.
    assert_match "usage:", shell_output("#{bin}/zlsx-extract-images 2>&1", 1)
  end
end
