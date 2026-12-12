class Hushbud < Formula
  desc "Mute/unmute Google Meet by pressing your AirPods stem"
  homepage "https://github.com/agustin-blanc/hushbud"
  url "https://github.com/agustin-blanc/hushbud/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "a84111fe6830005db6fe388726c3bdbe6a5eb886c45d2ecf258dae5adb7b36ae"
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
  end

  def caveats
    <<~EOS
      Grant Hushbud its permissions in System Settings > Privacy & Security:
        Microphone, Accessibility and Automation (your browser + System Events).
      If Hushbud is not listed under Accessibility, click +, press Cmd+Shift+G and paste:
        #{opt_prefix}/Hushbud.app

      Live log:
        tail -f ~/Library/Logs/Hushbud.log

      After an upgrade, macOS may forget the Accessibility permission:
      remove Hushbud from the list, add it again and run:
        brew services restart hushbud
    EOS
  end

  service do
    run opt_prefix/"Hushbud.app/Contents/MacOS/Hushbud"
    process_type :interactive
  end

  test do
    assert_path_exists prefix/"Hushbud.app/Contents/MacOS/Hushbud"
    system "codesign", "--verify", prefix/"Hushbud.app"
  end
end
