# Homebrew formula for ThumbTach — the primary distribution channel. Copy
# into a tap (e.g. github.com/revan/homebrew-tap as Formula/thumbtach.rb)
# and bump url + sha256 per release; the Release workflow prints the
# source-tarball sha256 in its job summary.
#
# A formula (source build), not a cask: there is no Developer ID, and a
# binary built on the user's own machine never acquires the quarantine
# attribute, so Gatekeeper never objects. The build is ad-hoc signed, which
# means every upgrade re-hashes the signature and macOS drops the
# Accessibility grant — post_install and caveats deal with that.
#
# Install: brew tap revan/tap && brew install thumbtach
class Thumbtach < Formula
  desc "Rest a thumb on the trackpad's top-left corner to hold Control"
  homepage "https://github.com/revan/ThumbTach"
  url "https://github.com/revan/ThumbTach/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "4af5e64d8afd466d530194642a54fa18851dbc12792bde4108c369f7a6ddcf6c"
  head "https://github.com/revan/ThumbTach.git", branch: "main"

  depends_on macos: :ventura

  def install
    # SwiftPM's own sandbox conflicts with Homebrew's build sandbox.
    system "swift", "build", "--disable-sandbox", "-c", "release",
           "--product", "ThumbTach"

    app = prefix/"ThumbTach.app"
    (app/"Contents/MacOS").install ".build/release/ThumbTach"
    (app/"Contents").install "Support/Info.plist"
    system "/usr/libexec/PlistBuddy",
           "-c", "Set :CFBundleShortVersionString #{version}",
           app/"Contents/Info.plist"
    system "codesign", "--force", "--sign", "-", app
  end

  def post_install
    # An upgrade re-hashes the ad-hoc signature, which invalidates the TCC
    # Accessibility grant while System Settings still shows it enabled —
    # and a plain revoke/re-grant does not recover it. Resetting drops the
    # stale entry so the app's onboarding lands in the clean first-grant
    # path. On a fresh install this is a no-op.
    system "tccutil", "reset", "Accessibility", "io.revan.thumbtach"
  rescue
    nil
  end

  def caveats
    <<~EOS
      Launch with:
        open #{opt_prefix}/ThumbTach.app

      ThumbTach needs the Accessibility permission; the app walks you
      through granting it on first launch. Because the build is ad-hoc
      signed, you must re-grant it after every upgrade.

      Use the app's own "Launch at Login" menu item to start it at login
      (re-enable it after upgrades, too).
    EOS
  end

  test do
    assert_path_exists prefix/"ThumbTach.app/Contents/MacOS/ThumbTach"
  end
end
