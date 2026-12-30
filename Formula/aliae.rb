class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.7.2"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.7.2/aliae-darwin-arm64"
      sha256 "9bed58d44f8d723761cace21d6d0e8febac98a7b291dbf24c73fce814b4180ab"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.7.2/aliae-darwin-amd64"
      sha256 "7f0d4772bc1a0afaf0598fb96e405af9ca11595c6ccfeb0791c1d339b57cadab"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.7.2/aliae-linux-arm64"
      sha256 "0d47df5d7cbf15d7c3cb6773239f3b73894234eac798231cf83ab10b49300898"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.7.2/aliae-linux-amd64"
      sha256 "2292c38fabd3c3b5c87b96bb3044f5c55627f1fa6d0f58d3220f22bef57f4a9a"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.7.2.tar.gz"
    sha256 "0210e81b3029164d28ed027d4b55c2e20773179d57a9d52cd55ac77d6a1c6942"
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
