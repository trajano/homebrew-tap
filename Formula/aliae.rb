class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.5.0"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.5.0/aliae-darwin-arm64"
      sha256 "9af3bff032d35166027bd4faefefce871eb7ea7163db3ba614719b41face7f0f"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.5.0/aliae-darwin-amd64"
      sha256 "a2a9cd7c2dd32a02318b7bc3910938462aa79c71d7f3150e4ac0b41cc2243b4a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.5.0/aliae-linux-arm64"
      sha256 "fe58c30c42e0598c729bb28bd4e094317ee93da2757e1adbe69fd3e53c8506ac"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.5.0/aliae-linux-amd64"
      sha256 "b513b75c94bb30a10e5daf52bd3aad73fb50fa4d8f0ba55738a73d155d7208ba"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.5.0.tar.gz"
    sha256 "60aec5f858115f7269938fc3bdc35727d1d7d7a043de806b525b5f7fa8f11d08"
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
