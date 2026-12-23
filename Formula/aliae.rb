class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.6.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.6.0/aliae-darwin-arm64"
      sha256 "630b9fa18abe9f7b697b7593690725908319f6c49712296a9634a10a9a26d063"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.6.0/aliae-darwin-amd64"
      sha256 "4ded84e18227d94c9c63ef56ca4c0436a0bc7ccd24cdc475070ed6cd63830310"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.6.0/aliae-linux-arm64"
      sha256 "7601213fe614adcea7ba698103eb2e519bfcebd36bc5e1feec6684041296cce5"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.6.0/aliae-linux-amd64"
      sha256 "c8ac99f8436a538100ac18ebdd581fa3e41ca95521158099e8ee8e44a5785e31"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.6.0.tar.gz"
    sha256 "8caf069b7c1be79d9c264119d9e1c449ddfcd540b499293af851678b39f0493f"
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
