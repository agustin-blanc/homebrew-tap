class Hushbud < Formula
  desc "Mute/unmute Google Meet on macOS by pressing your AirPods stem"
  homepage "https://github.com/agustin-blanc/hushbud"
  url "https://github.com/agustin-blanc/hushbud/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "a84111fe6830005db6fe388726c3bdbe6a5eb886c45d2ecf258dae5adb7b36ae"
  license "MIT"

  depends_on macos: :sonoma

  def install
    system "bash", "build.sh"
    prefix.install "build/Hushbud.app"
  end

  service do
    run opt_prefix/"Hushbud.app/Contents/MacOS/Hushbud"
    process_type :interactive
  end

  def caveats
    <<~EOS
      Start Hushbud now and at every login:
        brew services start hushbud

      Then grant its permissions in System Settings > Privacy & Security:
        Microphone, Accessibility and Automation (your browser + System Events).
      If Hushbud is not listed under Accessibility, click + and pick:
        #{opt_prefix}/Hushbud.app

      Live log:
        tail -f ~/Library/Logs/Hushbud.log

      After `brew upgrade hushbud`, macOS may forget the Accessibility permission:
      remove Hushbud from the list and add it again, then run
        brew services restart hushbud
    EOS
  end

  test do
    assert_path_exists prefix/"Hushbud.app/Contents/MacOS/Hushbud"
    system "codesign", "--verify", prefix/"Hushbud.app"
  end
end
