# Homebrew cask for Conga. Conga's build workflow publishes Conga-v<version>.zip as a
# GitHub release for every v* tag and prints its sha256; bump version + sha256 per release.
#
# The app is signed but not notarized, so the downloaded copy would be quarantined and
# Gatekeeper would refuse to open it; postflight removes the attribute, as AeroSpace's
# cask does.
#
# Install: brew install --cask revan/tap/conga
cask "conga" do
  version "0.2.0"
  sha256 "c9b5a0a5926dfb3986e3d3466c47a12b5202a1d4ac9e9c6e875abb7cf2257902"

  url "https://github.com/revan/conga/releases/download/v#{version}/Conga-v#{version}.zip"
  name "Conga"
  desc "Switch AeroSpace workspaces with a four-finger trackpad swipe"
  homepage "https://github.com/revan/conga"

  depends_on macos: :sonoma

  app "Conga.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Conga.app"], must_succeed: false
  end

  uninstall quit: "io.revan.conga"

  zap trash: "~/Library/Preferences/io.revan.conga.plist"

  caveats <<~EOS
    Conga drives AeroSpace 0.21 or later:
      brew install --cask nikitabobko/tap/aerospace

    It asks for Accessibility (to keep the overlay's swipes from scrolling,
    and to carry windows) and Screen Recording (for window previews).

    Turn off macOS's own four-finger swipes, or set them to three fingers,
    so both do not react: System Settings → Trackpad → More Gestures →
    "Swipe between full-screen applications" and "Mission Control".
  EOS
end
