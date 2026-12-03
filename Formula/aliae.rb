class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.1.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.1.0/aliae-darwin-arm64"
      sha256 "9bbaeaa7fd836176b92fd5be07795c04c8ba812ef85979fd168660f7e5fb7939"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.1.0/aliae-darwin-amd64"
      sha256 "ea766bce8b5d6d4c8a31a1e05aafb4f8b181e346534a7376fb0ae11e0f7bfce9"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.1.0/aliae-linux-arm64"
      sha256 "67efdcd4ef051a82be056c4a80a4a8080ac551b29887870183a8df6408b8e456"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.1.0/aliae-linux-amd64"
      sha256 "9ab07ac54c22640f523e99f4822bb4aad90dea8bb3cd711ba6842d44ecfd5adb"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.1.0.tar.gz"
    sha256 "e7d6f92f41b12d2f5f08467c7808baffa82b875c3d1d5054cb18f5fb98e11065"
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
