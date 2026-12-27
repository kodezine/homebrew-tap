cask "rustycan-studio" do
  version "0.1.0"
  sha256 "2f900d2e8f9b0634f678fe9b3710de58992de4900133f2b4c27e26c10f85e0ab"

  url "https://kodezine.com/downloads/studio/studio-v0.1.0/rustycan-studio-v0.1.0-aarch64-apple-darwin.dmg"
  name "RustyCAN Studio Preview"
  desc "Browser-based preview of the RustyCAN workspace"
  homepage "https://kodezine.com/software/rustycan.html"

  depends_on arch: :arm64
  depends_on :macos

  app "RustyCAN Studio Preview.app"
  binary "#{appdir}/RustyCAN Studio Preview.app/Contents/MacOS/rustycan-studio"

  preflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{staged_path}}/RustyCAN Studio Preview.app"]
  end

  caveats <<~EOS
    RustyCAN Studio Preview is a UI mock, not a hardware-connected application.

    RustyCAN Studio Preview is not notarized with Apple. If macOS still blocks it, run:
      xattr -dr com.apple.quarantine "/Applications/RustyCAN Studio Preview.app"
  EOS
end
