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
  version "0.2.1"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "b232a01329e2944bbb937cf90273a266445f80691a2225cbc0eb8ca5034fb8e0"
    else
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "9a73bf11bb5232c914d5deb3c6cad42f9e71b8d0b07d33a22e5ff049c40323df"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-aarch64-linux-musl.tar.gz"
      sha256 "28e59ba9a85fb97c4e9d22d5c97d6c63e1854ad0719db573919e43d0974e5601"
    else
      url "https://github.com/laurentfabre/zlsx/releases/download/v#{version}/zlsx-#{version}-x86_64-linux-musl.tar.gz"
      sha256 "a91d7fa4ddddb3e760d7bbebf40882debb37b609bce92a5f7e23000b8508f9c2"
    end
  end

  def install
    bin.install "bin/zlsx"
    lib.install Dir["lib/*"]
    include.install "include/zlsx.h"
    doc.install "README.md"
  end

  test do
    # Basic sanity: --help prints usage.
    assert_match "usage: zlsx", shell_output("#{bin}/zlsx --help")
  end
end
