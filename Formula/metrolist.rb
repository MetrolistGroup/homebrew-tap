class Metrolist < Formula
  desc "YouTube Music client"
  homepage "https://github.com/MetrolistGroup/Metrolist"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.1.0/metrolist-desktop-macos-arm64-14.1.0.dmg",
          using: :nounzip
      sha256 "add45f6e798421b6f91aa87a413fae4b836b287d4e4087982772a22bf2c88fc2"
    else
      url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.1.0/metrolist-desktop-macos-x64-14.1.0.dmg",
          using: :nounzip
      sha256 "3223fc39446538b9e481487edc646f5cf177482c42cdf19d34db97429fce7f7e"
    end
  elsif Hardware::CPU.arm?
    url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.1.0/metrolist-desktop-linux-arm64-14.1.0.AppImage"
    sha256 "65ac7b42a4d962d51929c0e1c7521a67b0606e75916da522fe717b16efa24d6b"
  else
    url "https://github.com/MetrolistGroup/Metrolist/releases/download/v14.1.0/metrolist-desktop-linux-x64-14.1.0.AppImage"
    sha256 "30c86547d7f1ae4aa168455ac9bb51a7d6aecab68ccd702b07a3725ec09af03d"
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
        StartupWMClass=Metrolist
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
