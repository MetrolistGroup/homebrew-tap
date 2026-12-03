cask "metrolist" do
  arch arm: "arm64", intel: "x64"
  os macos: "macos", linux: "linux"
  url_end = on_system_conditional macos: "dmg", linux: "AppImage"

  version "14.1.0"
  sha256 arm:          "add45f6e798421b6f91aa87a413fae4b836b287d4e4087982772a22bf2c88fc2",
         intel:        "3223fc39446538b9e481487edc646f5cf177482c42cdf19d34db97429fce7f7e",
         arm64_linux:  "65ac7b42a4d962d51929c0e1c7521a67b0606e75916da522fe717b16efa24d6b",
         x86_64_linux: "30c86547d7f1ae4aa168455ac9bb51a7d6aecab68ccd702b07a3725ec09af03d"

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
