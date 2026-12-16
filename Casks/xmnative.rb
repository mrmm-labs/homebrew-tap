cask "xmnative" do
  # renovate: datasource=github-releases depName=arno4000/xmnative
  version "0.2.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/arno4000/xmnative/releases/download/v#{version}/XMNative-v#{version}.zip"
  name "XMNative"
  desc "Menu bar app to control Sony and Bose headphone settings"
  homepage "https://github.com/arno4000/xmnative"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :tahoe

  app "XMNative.app"

  zap trash: [
    "~/Library/Application Support/ch.siegenthaler.xmnative",
    "~/Library/Caches/ch.siegenthaler.xmnative",
    "~/Library/Preferences/ch.siegenthaler.xmnative.plist",
    "~/Library/Saved Application State/ch.siegenthaler.xmnative.savedState",
  ]

  caveats <<~EOS
    #{token} is ad-hoc signed and not notarized. macOS blocks the first launch:
    open System Settings > Privacy & Security and click "Open Anyway".
  EOS
end
