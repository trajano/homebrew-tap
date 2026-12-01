class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.0.1"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.0.1/aliae-darwin-arm64"
      sha256 "b1594ec24b7bb4386b6e5be1b40ced975fc3718f6b7d35e39574bde10724c554"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.0.1/aliae-darwin-amd64"
      sha256 "93ef1ca1223fafaf2fb4fe16dbc3fb0525a4e24ecbf22ef9e1fbc000758bc64f"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.0.1/aliae-linux-arm64"
      sha256 "7b16327e78ccce98e6528d9d19220c92ca385d79544d077a8955e0836f14357d"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.0.1/aliae-linux-amd64"
      sha256 "b09eb058f004e184431e751e8f235bfd7810e05990febffdb9f85aafed1144e5"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.0.1.tar.gz"
    sha256 "e8e8eca2d526a60e642e921c1b73166ff3aeb3a838ef4b658ba90b97827d7198"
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
