class Metrolist < Formula
  desc "YouTube Music client"
  homepage "https://github.com/MetrolistGroup/Metrolist"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.0/metrolist-desktop-macos-arm64-14.2.0.dmg",
          using: :nounzip
      sha256 "ac68590bf52ebdcab1b1d961eff6a63397be4455767206de3a08de17c0a348ce"
    else
      url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.0/metrolist-desktop-macos-x64-14.2.0.dmg",
          using: :nounzip
      sha256 "b2cecf5de856604d70c8d563570058955a8918b90730424d7bf9125cda13ef26"
    end
  elsif Hardware::CPU.arm?
    url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.0/metrolist-desktop-linux-arm64-14.2.0.AppImage"
    sha256 "2ea3cec35e5434cfb6dc6b99aea40c027d70775da284ad06bef3928afaf7b115"
  else
    url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.2.0/metrolist-desktop-linux-x64-14.2.0.AppImage"
    sha256 "3287edf373718abcc14c3bbe97b5a8cdfc10a7a0281971508b486f0dbbf1b2ff"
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
