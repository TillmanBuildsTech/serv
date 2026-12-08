# typed: false
# frozen_string_literal: true

class Serv < Formula
  desc "Cross-platform Windows service / systemd / launchd process supervisor"
  homepage "https://github.com/TillmanBuildsTech/serv"
  license "MIT"
  version "0.3.1"

  on_macos do
    on_arm do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.3.1/serv-darwin-arm64.tar.gz"
      sha256 "333855c1c9ce55ebfc5474c6616c4882d9ba3ca402fae73ba421ee2af379211f"
    end
    on_intel do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.3.1/serv-darwin-amd64.tar.gz"
      sha256 "7f7697d357677b6fc2421ebb075f7b212c1c25feaf2367dd95c0e522a6c47db3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.3.1/serv-linux-arm64.tar.gz"
      sha256 "b3097fc5870e4f0c04bad4ea994314fe38b606e9a6029e0dda255f086bda2764"
    end
    on_intel do
      url "https://github.com/TillmanBuildsTech/serv/releases/download/v0.3.1/serv-linux-amd64.tar.gz"
      sha256 "34078f93571d7e55dc412afaa510a8d6abdfc524b82d65caef7abb24eb93826b"
    end
  end

  def install
    bin.install "serv"
  end

  test do
    assert_match "serv version", shell_output("#{bin}/serv version")
  end
end
