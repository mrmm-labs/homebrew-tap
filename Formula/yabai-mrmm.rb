class YabaiMrmm < Formula
  desc "Tiling window manager patched for macOS 27"
  homepage "https://github.com/mrmm-labs/yabai"
  url "https://github.com/mrmm-labs/yabai/releases/download/v7.1.25-mrmm.2/yabai-v7.1.25-mrmm.2.tar.gz"
  version "7.1.25-mrmm.2"
  sha256 "8070e742c0d3e9b2f7d80ad8f307b8f9cec2af361ff3962b41ee7aed5cea35a3"

  depends_on :macos

  conflicts_with "asmvik/formulae/yabai", because: "both install the yabai binary"

  def install
    prefix.install "yabai.app"
    bin.install_symlink prefix/"yabai.app/Contents/MacOS/yabai"
    bin.install "yabai-mrmm-setup"
  end

  def caveats
    <<~EOS
      Needs the scripting addition, so System Integrity Protection must be partly disabled:
        https://github.com/koekeishiya/yabai/wiki/Disabling-System-Integrity-Protection
      After every install or upgrade run:
        yabai-mrmm-setup
    EOS
  end

  test do
    assert_match "yabai-v", shell_output("#{bin}/yabai --version")
  end
end
