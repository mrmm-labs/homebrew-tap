class YabaiMrmm < Formula
  desc "Tiling window manager with the macOS 27 window-move patch"
  homepage "https://github.com/mrmm-labs/yabai"
  url "https://github.com/mrmm-labs/yabai/releases/download/v7.1.25-mrmm.1/yabai-v7.1.25-mrmm.1.tar.gz"
  version "7.1.25-mrmm.1"
  sha256 "0b6e05a6d2211952f30440a2988e3507025beff7038943f6a1b0aaa135382f6c"

  depends_on :macos

  conflicts_with "asmvik/formulae/yabai", because: "both install the yabai binary"

  def install
    bin.install "yabai"
  end

  test do
    assert_match "yabai-v", shell_output("#{bin}/yabai --version")
  end
end
