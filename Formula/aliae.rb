class Aliae < Formula
  desc "Cross shell and platform alias management"
  homepage "https://aliae.dev"
  license "MIT"
  version "3.4.1"
  head "https://github.com/trajano/aliae.git", branch: "master"
  depends_on "go" => :build

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.4.1/aliae-darwin-arm64"
      sha256 "8dc3efa038d5147adb10ddfb06d26e9256f2fe09e1a62f904629bbf3ef0eeb20"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.4.1/aliae-darwin-amd64"
      sha256 "87b04578ce27317921918980794427ddcb51335946dbf590f52724f906d968c2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/trajano/aliae/releases/download/v3.4.1/aliae-linux-arm64"
      sha256 "6492b2fb77b69c553a57e0ee1e46863c55448edaba51f983348970dd878f7b00"
    else
      url "https://github.com/trajano/aliae/releases/download/v3.4.1/aliae-linux-amd64"
      sha256 "a9c9cd5b8d0a1ced659dba23b166a0ff2902a23d474ea1f5bd5facbce601677b"
    end
  end

  resource "source" do
    url "https://github.com/trajano/aliae/archive/refs/tags/v3.4.1.tar.gz"
    sha256 "4565c90e61107f19c2bfcfc2efaaeb565334684f2a84c3505a9c3d09afd8fb02"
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
