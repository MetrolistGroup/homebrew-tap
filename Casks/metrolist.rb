cask "metrolist" do
  arch arm: "arm64", intel: "x64"
  os macos: "macos", linux: "linux"
  url_end = on_system_conditional macos: "dmg", linux: "AppImage"

  version "14.2.0"
  sha256 arm:          "ac68590bf52ebdcab1b1d961eff6a63397be4455767206de3a08de17c0a348ce",
         intel:        "b2cecf5de856604d70c8d563570058955a8918b90730424d7bf9125cda13ef26",
         arm64_linux:  "2ea3cec35e5434cfb6dc6b99aea40c027d70775da284ad06bef3928afaf7b115",
         x86_64_linux: "3287edf373718abcc14c3bbe97b5a8cdfc10a7a0281971508b486f0dbbf1b2ff"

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
