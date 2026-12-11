# typed: false
# frozen_string_literal: true

class Serv < Formula
  desc "Cross-platform Windows service / systemd / launchd process supervisor"
  homepage "https://github.com/TillmanBuildsTech/serv"
  license "MIT"
  version "0.4.0"

  on_macos do
    on_arm do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.4.0/serv-darwin-arm64.tar.gz"
      sha256 "6ec9b05a32ab4c789ff326c42ed41aa4bf50b680aeff6fb499e5f37574320a8c"
    end
    on_intel do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.4.0/serv-darwin-amd64.tar.gz"
      sha256 "6530f3daf2743664e6313e2edada8052072aad189ab5b12115314ae940c1f1f6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.4.0/serv-linux-arm64.tar.gz"
      sha256 "6e80785d7ce49204ff3c8c916d923db7f269bfcc9704a586682ad88f5e37165d"
    end
    on_intel do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.4.0/serv-linux-amd64.tar.gz"
      sha256 "801ee1ae28342b3ca4946b2ca76886192a3c412a913edf6f559e56deeb7d1495"
    end
  end

  def install
    bin.install "serv"
  end

  test do
    assert_match "serv version", shell_output("#{bin}/serv version")
  end
end
