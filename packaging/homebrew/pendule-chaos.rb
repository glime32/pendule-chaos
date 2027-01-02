class PenduleChaos < Formula
  desc "Chaos maps of the double pendulum, one pendulum per pixel"
  homepage "https://github.com/glime32/pendule-chaos"
  url "https://github.com/glime32/pendule-chaos/releases/download/v1.1.0/pendule-chaos-1.1.0.tar.gz"
  sha256 "0"
  license "MIT"

  def install
    system "make", "CFLAGS=-O3 -std=c11"
    system "make", "PREFIX=#{prefix}", "install"
  end

  test do
    assert_match "pendule #{version}", shell_output("#{bin}/pendule --version")
  end
end
