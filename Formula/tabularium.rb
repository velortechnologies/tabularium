class Tabularium < Formula
  desc "AI-oriented markdown document store with CLI and HTTP server"
  homepage "https://github.com/velortechnologies/tabularium"
  license "Apache-2.0"
  version "0.3.0"

  on_macos do
    url "https://github.com/velortechnologies/tabularium/releases/download/v0.3.0/tb-v0.3.0-aarch64-apple-darwin.tar.gz"
    sha256 "04962f2ccb68faf3695c3eed200d5cb01fb650fa360b73b773f87380d21f06e8"

    resource "tabularium-server-bin" do
      url "https://github.com/velortechnologies/tabularium/releases/download/v0.3.0/tabularium-server-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "5e579fb7151f5478f7b107d49130d9b89288d650525c0b13b10f73dfed561801"
    end
  end

  on_linux do
    url "https://github.com/velortechnologies/tabularium/releases/download/v0.3.0/tb-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "df9d1da487fb84ec4fc98e0b37b70f3d79a3def4e83d1d890ddcaef51c28dc69"

    resource "tabularium-server-bin" do
      url "https://github.com/velortechnologies/tabularium/releases/download/v0.3.0/tabularium-server-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a6e442bf1f278a9ab5a2602fea1d32e46b62ac536b09fb444b67c82bba9ec500"
    end
  end

  resource "default-config" do
    url "https://raw.githubusercontent.com/velortechnologies/tabularium/v0.3.0/config.toml.example"
    sha256 "80f9a69158962b7423015fd956f2036dcb82de36ac4f3272f6c11063488631a4"
  end

  def install
    bin.install "tb"
    resource("tabularium-server-bin").stage do
      bin.install "tabularium-server"
    end
    (etc/"tabularium").mkpath
    unless (etc/"tabularium/config.toml").exist?
      resource("default-config").stage do
        cp "config.toml.example", etc/"tabularium/config.toml"
      end
      inreplace etc/"tabularium/config.toml" do |s|
        s.gsub!("./data/tabularium.db", "#{var}/tabularium/tabularium.db")
        s.gsub!("./data/tabularium.index", "#{var}/tabularium/tabularium.index")
      end
    end
  end

  def post_install
    (var/"tabularium").mkpath
  end

  service do
    run [opt_bin/"tabularium-server", "--config", etc/"tabularium/config.toml"]
    keep_alive true
    working_dir var/"tabularium"
    log_path var/"log/tabularium.log"
    error_log_path var/"log/tabularium.error.log"
  end

  test do
    assert_predicate bin/"tb", :exist?
    assert_predicate bin/"tabularium-server", :exist?
  end
end
