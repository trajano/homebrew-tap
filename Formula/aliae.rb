class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.5.1"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.5.1/aliae-darwin-arm64"
      sha256 "584dcfe28456a3a55a6b1d87a22860004fb66b84b32e426160f3b1facc2e292d"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.5.1/aliae-darwin-amd64"
      sha256 "5bb61cd807b89ef42fda9a44fb1535c61f16b670eab28f998c2abc96ea8cc7c2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.5.1/aliae-linux-arm64"
      sha256 "69a048feab709eeac995a9e3f6045ed4cce242b75d41959c3d34a4cc070abfc9"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.5.1/aliae-linux-amd64"
      sha256 "3d36958e6a0578afcea2948fefef3267014b32849187165f4ab8bf0f4c74a4af"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.5.1.tar.gz"
    sha256 "ca4f1b0ed2c1dc51969b44d6f9b906ed8946ee3b42115ea11ab130ad63e7bccc"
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
