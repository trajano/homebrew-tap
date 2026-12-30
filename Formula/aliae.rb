class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.7.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.7.0/aliae-darwin-arm64"
      sha256 "1733f2645eb44b6b57022a4762ff6ff0e7b5def347f6186d2d943a40821cefbe"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.7.0/aliae-darwin-amd64"
      sha256 "7da23eb18195a01a2faec3ecb561ac37df6e6a7812faf6b4eaec37412cc16c4e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.7.0/aliae-linux-arm64"
      sha256 "e99d075efee650d4a0c80ff139c50f26a4b26fa5bfa16e3b3403d3d7af8dd968"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.7.0/aliae-linux-amd64"
      sha256 "47ccf26cfc9f7bc0e6ec94a27c19cc2f3adedb0ea08d65cdc5458c8db8018ab3"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.7.0.tar.gz"
    sha256 "44736f2fb1e59b2d37ef0a58f21a5deef2c3cf8d0dc9554833c58eb5231b327f"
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
