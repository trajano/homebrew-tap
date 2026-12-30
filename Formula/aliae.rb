class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.7.1"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.7.1/aliae-darwin-arm64"
      sha256 "a65371c52c832c9ac86d77e2915789592203ffb2bdcfbdbdc84c3865983be49a"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.7.1/aliae-darwin-amd64"
      sha256 "41344a62e7f1b2c1da97013170df04a91b74d26344f6717011b36f5a82326392"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.7.1/aliae-linux-arm64"
      sha256 "fd93569cf956d42ea881318de00f9e5ea62acc5befbf491c899f6e6942c340bb"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.7.1/aliae-linux-amd64"
      sha256 "42785b7567cf435179a4f9686c714f57a632c9e9e71261904b214c3ea8c91d6c"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.7.1.tar.gz"
    sha256 "ad8d549d454dbc2013d666a404192fab3c522ebfbe225c98e1099967afdb4778"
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
