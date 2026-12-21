class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.5.2"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.5.2/aliae-darwin-arm64"
      sha256 "3020b3b75bda5c05d53a155f3833273123fcdf881cad47b8d9d29aca015c7407"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.5.2/aliae-darwin-amd64"
      sha256 "ff68feb8bc759a792613f96f250cfc5ed00eccdb6ddc7804ed02b0cc34bfd33d"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.5.2/aliae-linux-arm64"
      sha256 "ab0e3825b1c94d8035e56ddc830c0f60fe2ef482b98c52ce8bb6825f6dbdc577"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.5.2/aliae-linux-amd64"
      sha256 "7a03985ab712a7aa0e19d2af9140e20520ad65cac1c9662d54a458f3e106e156"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.5.2.tar.gz"
    sha256 "26860c375349d73d58d5381a3cb3d5ea472419b7acd1df82d5bbff24061debf4"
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
