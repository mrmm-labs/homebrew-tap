cask "xmnative" do
  # renovate: datasource=github-releases depName=arno4000/xmnative
  version "0.2.0"
  sha256 "860de48bfe5e7b507a40f713caec78a75344adaa97c3099fa86bc97212702990"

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
