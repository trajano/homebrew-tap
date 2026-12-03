class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.2.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.2.0/aliae-darwin-arm64"
      sha256 "14bfc054ba78513c063e8e3074ac5974ad30c3f371df70c18436c600cb6da70a"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.2.0/aliae-darwin-amd64"
      sha256 "0de812e6f38f547e51af60f1b164e6d6b3d3db32403ac5e5f7c95dbc36f9bde2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.2.0/aliae-linux-arm64"
      sha256 "ead0ff091506f862f3273e197a180f70e8f743f9b65d4fb5d99aabcb00fc0d73"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.2.0/aliae-linux-amd64"
      sha256 "35a3f863f08626eeaa0d9bd2a15b8d6353d9358e8c03bbd1ea6e697e0e9616a9"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.2.0.tar.gz"
    sha256 "56d2588f45ff2db5da165c68f75fe3dd3ba92121d961133079e1291103a0e06c"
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
