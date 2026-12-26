cask "metrolist" do
  arch arm: "arm64", intel: "x64"
  os macos: "macos", linux: "linux"
  url_end = on_system_conditional macos: "dmg", linux: "AppImage"

  version "14.2.1"
  sha256 arm:          "9972291ce5a7d166bb6b3ad9c249bc7d6a8720c5e47fb530f97a307982faff5d",
         intel:        "b338fe6eee7d7679d44fe1f3fa99cd9ffab9831ef0e037aeb91a551f82864d86",
         arm64_linux:  "a7b3474affa9ef5ba5409e8d809a142cca2667bd027ca501da68f9edb496dc91",
         x86_64_linux: "b21604c61501ddb3c32a7f6060f596a6f97008ce99a2438bbf43f7803ad914ef"

  on_macos do
    depends_on macos: :sequoia

    app "Metrolist.app"

    caveats <<~EOS
      Metrolist is not signed or notarized. If macOS blocks the first launch, verify the
      download, then use Open Anyway in System Settings > Privacy & Security:
        https://support.apple.com/en-us/102445
    EOS
  end
  on_linux do
    app_image "metrolist-desktop-linux-#{arch}-#{version}.AppImage", target: "Metrolist.AppImage"
  end

  url "https://github.com/MetrolistGroup/Metrolist/releases/download/v#{version}/metrolist-desktop-#{os}-#{arch}-#{version}.#{url_end}"
  name "Metrolist"
  desc "YouTube Music client"
  homepage "https://github.com/MetrolistGroup/Metrolist"

  livecheck do
    url :url
    strategy :github_latest
  end

  # An absolute XDG_DATA_HOME replaces ~/.local/share for the WebView profile.
  xdg_data_home = ENV.fetch("XDG_DATA_HOME", nil)
  linux_webview = xdg_data_home&.start_with?("/") ? "#{xdg_data_home}/Metrolist" : "~/.local/share/Metrolist"

  zap trash: [
    "~/.cache/metrolist",
    "~/.config/metrolist",
    "~/.local/share/metrolist",
    "~/.local/state/metrolist",
    "~/Library/Application Support/Metrolist",
    "~/Library/Saved Application State/com.metrolist.desktop.savedState",
    linux_webview,
  ]
end
