class Metrolist < Formula
  desc "YouTube Music client"
  homepage "https://github.com/MetrolistGroup/Metrolist"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.1/metrolist-desktop-macos-arm64-14.2.1.dmg",
          using: :nounzip
      sha256 "9972291ce5a7d166bb6b3ad9c249bc7d6a8720c5e47fb530f97a307982faff5d"
    else
      url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.1/metrolist-desktop-macos-x64-14.2.1.dmg",
          using: :nounzip
      sha256 "b338fe6eee7d7679d44fe1f3fa99cd9ffab9831ef0e037aeb91a551f82864d86"
    end
  elsif Hardware::CPU.arm?
    url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.1/metrolist-desktop-linux-arm64-14.2.1.AppImage"
    sha256 "a7b3474affa9ef5ba5409e8d809a142cca2667bd027ca501da68f9edb496dc91"
  else
    url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.1/metrolist-desktop-linux-x64-14.2.1.AppImage"
    sha256 "b21604c61501ddb3c32a7f6060f596a6f97008ce99a2438bbf43f7803ad914ef"
  end
  license "GPL-3.0-only"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    depends_on "sevenzip" => :build
  end

  # The bundled JDK uses @rpath install names and has no header pad for absolute paths.
  preserve_rpath

  def install
    if OS.mac?
      # The build sandbox cannot mount a DMG. -snld keeps the runtime's symlinks.
      system "7zz", "x", "-snld", "-y", "-oextracted", Dir["*.dmg"].first
      libexec.install "extracted/Metrolist/Metrolist.app"
      # The jpackage launcher finds its runtime relative to its own path.
      (bin/"metrolist").write <<~SH
        #!/bin/sh
        exec "#{libexec}/Metrolist.app/Contents/MacOS/Metrolist" "$@"
      SH
    else
      appimage = Dir["*.AppImage"].first
      chmod 0755, appimage
      # The AppImage runtime unpacks itself without FUSE.
      system "./#{appimage}", "--appimage-extract"
      # Desktops match the window to the entry by app ID, which releases after 14.2.0 changed.
      app_id = File.read(Dir["squashfs-root/*.desktop"].first)[/^StartupWMClass=(.+)$/, 1]
      libexec.install Dir["squashfs-root/*"]
      (bin/"metrolist").write <<~SH
        #!/bin/sh
        # AppRun expects the AppImage runtime to set APPDIR.
        APPDIR="#{libexec}" exec "#{libexec}/AppRun" "$@"
      SH
      (share/"applications/metrolist.desktop").write <<~DESKTOP
        [Desktop Entry]
        Type=Application
        Name=Metrolist
        Comment=YouTube Music client
        Exec=#{opt_bin}/metrolist %u
        Icon=#{opt_libexec}/Metrolist.png
        StartupWMClass=#{app_id}
        Categories=AudioVideo;Audio;Player;
        MimeType=x-scheme-handler/metrolist;x-scheme-handler/metrolist-auth;
        Terminal=false
      DESKTOP
    end
  end

  def caveats
    if OS.mac?
      <<~EOS
        Metrolist is not signed or notarized. If macOS blocks the first launch, verify the
        download, then use Open Anyway in System Settings > Privacy & Security:
          https://support.apple.com/en-us/102445
      EOS
    else
      <<~EOS
        To show Metrolist in your application menu, link its desktop entry:
          ln -sf #{opt_share}/applications/metrolist.desktop ~/.local/share/applications/
      EOS
    end
  end

  test do
    if OS.mac?
      assert_predicate libexec/"Metrolist.app/Contents/MacOS/Metrolist", :executable?
    else
      assert_predicate libexec/"AppRun", :executable?
      assert_path_exists libexec/"bin/Metrolist"
    end
  end
end
