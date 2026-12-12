class Hushbud < Formula
  desc "Mute/unmute Google Meet in Chrome by pressing your AirPods stem"
  homepage "https://github.com/agustin-blanc/hushbud"
  # Built and signed by the project's GitHub Actions (its own certificate, so macOS
  # keeps Hushbud's permissions across updates). HEAD builds from source instead.
  url "https://github.com/agustin-blanc/hushbud/releases/download/v0.3.3/Hushbud-0.3.3.zip"
  sha256 "f93d9b8025370f20e7fc8491796eda3027d83b36f5edda203012a1ab0c64f025"
  license "MIT"
  head "https://github.com/agustin-blanc/hushbud.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on macos: :sonoma

  def install
    if build.head?
      system "bash", "build.sh"
      prefix.install "build/Hushbud.app"
    else
      prefix.install "Hushbud.app"
    end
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
    unless head?
      assert_match "certificate root = H\"4ba1304c68ae0079f8276390bdf5951bdf0fabae\"",
                   shell_output("codesign --display --requirements - #{prefix}/Hushbud.app 2>&1")
    end
    system prefix/"Hushbud.app/Contents/MacOS/Hushbud", "--selftest"
  end
end
