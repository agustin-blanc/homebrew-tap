class Hushbud < Formula
  desc "Mute/unmute Google Meet in Chrome by pressing your AirPods stem"
  homepage "https://github.com/agustin-blanc/hushbud"
  url "https://github.com/agustin-blanc/hushbud/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "c944a41d06546cdf70e4d1c357dd97b7409830d340f7e88cac9eb0f02211d7f8"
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
      Hushbud has two parts: this app and a Chrome extension.

      1. Start the app (it registers itself with Chrome):
           brew services start hushbud
      2. Load the extension in Chrome: open chrome://extensions, turn on
         Developer mode, click "Load unpacked" and pick:
           #{opt_prefix}/extension
         Then reload any open Google Meet tab.

      Reading AirPods presses needs an administrator account on this Mac.
      Live log:
        tail -f ~/Library/Logs/Hushbud.log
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
