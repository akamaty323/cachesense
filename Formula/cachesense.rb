# Homebrew formula for CacheSense
# To install: brew tap akamaty323/cachesense && brew install cachesense

class Cachesense < Formula
  desc "Transparent macOS Cache Cleaner"
  homepage "https://github.com/akamaty323/cachesense"
  url "https://github.com/akamaty323/cachesense/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "02dcb388e7625fd96ccaced783d2f60827204f30015960295ed4079f025ab98c"
  license "MIT"
  head "https://github.com/akamaty323/cachesense.git", branch: "main"

  depends_on xcode: ["14.0", :build]
  depends_on :macos

  def install
    system "swift", "build", "-c", "release", "--disable-sandbox"
    bin.install ".build/release/cachesense"

    # Also install shell script version
    bin.install "scripts/cachesense.sh" => "cachesense-sh"
  end

  test do
    system "#{bin}/cachesense", "--version"
  end
end
