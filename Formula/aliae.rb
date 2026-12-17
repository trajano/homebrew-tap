class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.4.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.4.0/aliae-darwin-arm64"
      sha256 "83b9372bf910fc30533e3e6201b3789d5a7b363608e20d2f4a4be3e5a3b5300d"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.4.0/aliae-darwin-amd64"
      sha256 "3a63352d20bbc7a9c66dd2613d867a9bb96db6b5c287c27bca625a972bebe4d0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.4.0/aliae-linux-arm64"
      sha256 "08352783ee4dbe96d6573ee9eebc1fa42a3ef81fff9ae2f6b8af84f1ac13a3a5"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.4.0/aliae-linux-amd64"
      sha256 "26f43a63d21c8a8be1bc243f78e019551ec509c04230f1f9504be2292a1ac12f"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.4.0.tar.gz"
    sha256 "af77c7fb3faaec1d6c763878f78123b442e2ec22f158f5a7dd596cb048f0edde"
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
