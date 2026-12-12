class Hushbud < Formula
  desc "Mute/unmute Google Meet in Chrome by pressing your AirPods stem"
  homepage "https://github.com/agustin-blanc/hushbud"
  url "https://github.com/agustin-blanc/hushbud/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "4f0d6efb75b2c010b0e0029b3eb8f6998160fa650d45ce1949bb3e8e11c74c41"
  license "MIT"
  head "https://github.com/agustin-blanc/hushbud.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on macos: :sonoma

  def install
    system "bash", "build.sh"
    prefix.install "build/Hushbud.app"
    prefix.install "extension"
  end

  def caveats
    <<~EOS
      IMPORTANT: Hushbud needs its Chrome extension. The app alone does nothing.

      1. Open the app (it lives in the menu bar and registers itself with Chrome):
           open "#{opt_prefix}/Hushbud.app"
         When it asks, choose "Open at Login".

      2. Add the Chrome extension:
         a. Copy its folder path:
              echo -n "#{opt_prefix}/extension" | pbcopy
         b. In Chrome, open chrome://extensions and turn on Developer mode.
         c. Click "Load unpacked", press Cmd+Shift+G, paste and click Open.
         d. Reload any open Google Meet tab.

      3. Check: join a Meet call and press your AirPods stem.

      After an upgrade, restart the app:
        pkill -x Hushbud; open "#{opt_prefix}/Hushbud.app"

      Needs an administrator account on this Mac.
      Help: https://github.com/agustin-blanc/hushbud#troubleshooting
    EOS
  end

  service do
    run opt_prefix/"Hushbud.app/Contents/MacOS/Hushbud"
    process_type :interactive
  end

  test do
    assert_path_exists prefix/"Hushbud.app/Contents/MacOS/Hushbud"
    system "codesign", "--verify", prefix/"Hushbud.app"
    system prefix/"Hushbud.app/Contents/MacOS/Hushbud", "--selftest"
  end
end
