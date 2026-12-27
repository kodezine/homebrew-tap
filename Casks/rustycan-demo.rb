cask "rustycan-demo" do
  version "0.0.0-rc202612271320"
  sha256 "3c90f0a64bfcd8d3ea1e8327b7a2ed003e6c64716e7bc4608bc3895216394a18"

  url "https://kodezine.com/downloads/v0.0.0-rc202612271320/rustycan-demo-v0.0.0-rc202612271320-aarch64-apple-darwin.dmg"
  name "RustyCAN Demo"
  desc "Virtual-only demonstration of the RustyCAN CANopen viewer"
  homepage "https://kodezine.com/software/rustycan.html"

  disable! date: "2026-12-27", because: "not yet released" # enable-on-first-stable-release

  depends_on arch: :arm64
  depends_on :macos

  app "RustyCAN Demo.app"
  binary "#{appdir}/RustyCAN Demo.app/Contents/MacOS/rustycan", target: "rustycan-demo"

  preflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{staged_path}}/RustyCAN Demo.app"]
  end

  caveats <<~EOS
    RustyCAN Demo supports the Virtual adapter only.

    RustyCAN Demo is not notarized with Apple. If macOS still blocks it, run:
      xattr -dr com.apple.quarantine "/Applications/RustyCAN Demo.app"
  EOS
end
