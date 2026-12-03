class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.0.2"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.0.2/aliae-darwin-arm64"
      sha256 "4ca77ae897ec494464d45e58293e3f2b3edf601b3bf014fa5d2e17914d1b9b4f"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.0.2/aliae-darwin-amd64"
      sha256 "d7a497a96c56dffb709b347207fe777b61319a0b2d4d4a00ed6c17e6255f3385"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.0.2/aliae-linux-arm64"
      sha256 "34cff5f7da16c2cb4d85d5514f0065c2007f2e182f0637acde3b01f8149d666f"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.0.2/aliae-linux-amd64"
      sha256 "b3d1bee9b939d05dd6189323aa42af58a76a3692f84520faa3e5517ac36210bc"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.0.2.tar.gz"
    sha256 "89590a7535fd06e58416685c062b966d7e4a0603f6cae36d5bec0d328db39356"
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
