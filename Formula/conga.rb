# Homebrew formula for Conga. Bump url + sha256 per release.
#
# A formula (source build), not a cask: there is no Developer ID, and a
# binary built on the user's own machine never acquires the quarantine
# attribute, so Gatekeeper never objects. The build is ad-hoc signed.
#
# Install: brew tap revan/tap && brew install conga
class Conga < Formula
  desc "Run a shell command on a four-finger horizontal trackpad swipe"
  homepage "https://github.com/revan/conga"
  url "https://github.com/revan/conga/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "929500e5a8b4fb144dd5e8511fb8113a22b586656e3a72a94259ae2cdbad037a"
  head "https://github.com/revan/conga.git", branch: "main"

  depends_on macos: :sonoma

  def install
    # SwiftPM's own sandbox conflicts with Homebrew's build sandbox.
    system "swift", "build", "--disable-sandbox", "-c", "release",
           "--product", "Conga"

    app = prefix/"Conga.app"
    (app/"Contents/MacOS").install ".build/release/Conga"
    (app/"Contents").install "Resources/Info.plist"
    system "/usr/libexec/PlistBuddy",
           "-c", "Set :CFBundleShortVersionString #{version}",
           app/"Contents/Info.plist"
    system "codesign", "--force", "--sign", "-", app
  end

  def caveats
    <<~EOS
      Launch with:
        open #{opt_prefix}/Conga.app

      Conga needs no permissions. Turn off the system's own four-finger
      horizontal swipe, or set it to three fingers, so both do not react:
      System Settings → Trackpad → More Gestures → "Swipe between
      full-screen applications".
    EOS
  end

  test do
    assert_path_exists prefix/"Conga.app/Contents/MacOS/Conga"
  end
end
