class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.0.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.0.0/aliae-darwin-arm64"
      sha256 "134bf5a400e75b0220e01365f0e6c4279adf364723240e18740a39a1eccce603"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.0.0/aliae-darwin-amd64"
      sha256 "8a92645cb18a4ff8bfc881969b353c1ba1baf0376525596758aae122c2c41bc5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.0.0/aliae-linux-arm64"
      sha256 "c597c7d05b8a3bbf497f9e52e688a4aa6d491d1f11d4fc55f130e91014eb2ff2"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.0.0/aliae-linux-amd64"
      sha256 "7a20b36dec08bd865c451e438b778aea1e82c6c276be70260f7f402b399ba7fc"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.0.0.tar.gz"
    sha256 "fffbd8e2fdff8b3e00dae9c085819dc98e9c2e5656bc106744f80689f8b697fa"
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
