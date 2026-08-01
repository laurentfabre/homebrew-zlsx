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
  version "0.6.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "14b83bfc8b86da25879bfed9323d8e72e7cdd873890107e2b51ad6f5e48915b5"
    else
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "0c646c91645f0c8d0f34fc1b2d72426ec87887ef9247295430df88e6154c1d04"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-aarch64-linux-musl.tar.gz"
      sha256 "c8808232441a5160288f2952257540850a2923b7efa4741d52f682eb52156a04"
    else
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-x86_64-linux-musl.tar.gz"
      sha256 "01b9443ba9316ce16dc7dde6ebd3b4fe53c2d74e86ce238cb73d08502269fd3e"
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
