class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.3.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.3.0/aliae-darwin-arm64"
      sha256 "c22ff2e16b11c2afe9c4ad5987c1a736253b43c75dd60ef18f92e0cdfa162f17"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.3.0/aliae-darwin-amd64"
      sha256 "5608931c39b20e54d3cbe0dce95ba4c6bf8b7cd9b9dfb64fdeac7a602f3a3978"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.3.0/aliae-linux-arm64"
      sha256 "8c9067964f1b26efbf654fd68b17f1459302ad05e3381b258613e8b0d30c289e"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.3.0/aliae-linux-amd64"
      sha256 "12420b596dfaa6a4b179a8fb16eeeb0148e4cfca9a33f7f85bd0f54d8f7d855e"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.3.0.tar.gz"
    sha256 "7889d976f454e3a72d017d9208831e7a4e090852c00d5e0a0936c2ea7fd83391"
  end

  def install
    arch = if OS.mac? && Hardware::CPU.arm?
      "darwin-arm64"
    elsif OS.mac?
      "darwin-amd64"
    elsif OS.linux? && Hardware::CPU.arm?
      "linux-arm64"
    elsif OS.linux?
      "linux-amd64"
    end

    odie "Unsupported platform" if arch.nil?

    artifact = "aliae-#{arch}"
    if build.bottle? && File.exist?(artifact)
      bin.install artifact => "aliae"
    else
      source_root = buildpath
      unless (source_root/"src").directory?
        source_root = buildpath/"_source"
        resource("source").stage source_root
      end
      cd source_root/"src" do
        system Formula["go"].opt_bin/"go", "build", *std_go_args(ldflags: "-s -w -X main.Version=#{version}")
      end
    end
  end

  test do
    system "#{bin}/aliae", "--help"
  end
end
