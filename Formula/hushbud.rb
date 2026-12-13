class Hushbud < Formula
  desc "Mute/unmute Google Meet in Chrome by pressing your AirPods stem"
  homepage "https://agustin-blanc.github.io/hushbud/"
  # Built and signed by the project's GitHub Actions (its own certificate, so macOS
  # keeps Hushbud's permissions across updates). HEAD builds from source instead.
  url "https://github.com/agustin-blanc/hushbud/releases/download/v0.4.1/Hushbud-0.4.1.zip"
  sha256 "80d19e25a43726f1b63b71616ef3046474aba57aa0574bdb4f40d6300b29545b"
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
      # The zip holds only Hushbud.app, so Homebrew unpacks straight into it.
      (prefix/"Hushbud.app").install "Contents"
    end
  end

  def caveats
    <<~EOS
      IMPORTANT: Hushbud needs its Chrome extension. The app alone does nothing.

      1. Open the app (it lives in the menu bar and registers itself with Chrome):
           open "#{opt_prefix}/Hushbud.app"
         When it asks, choose "Open at Login".

      2. Add the Chrome extension from the Chrome Web Store:
           https://chromewebstore.google.com/detail/cigjdpdhaegbgcglpafncacgooejapjg
         Click "Add to Chrome", then reload any open Google Meet tab.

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
