class Agentg < Formula
  include Language::Python::Virtualenv

  desc "Telegram user client for AI agents that test Telegram bots"
  homepage "https://github.com/ayuvlasenko/agentg"
  url "https://github.com/ayuvlasenko/agentg/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "b3a225d08cf335047cb2a578d9a38cce9db9884f1e0ad7d5311ee9c3617886f7"
  license "MIT"

  depends_on "python@3.15"

  pypi_packages package_name: "agentg"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "pyaes" do
    url "https://files.pythonhosted.org/packages/44/66/2c17bae31c906613795711fc78045c285048168919ace2220daa372c7d72/pyaes-1.6.1.tar.gz"
    sha256 "02c1b1405c38d3c370b085fb952dd8bea3fadcee6411ad99f312cc129c536d8f"
  end

  resource "pyasn1" do
    url "https://files.pythonhosted.org/packages/88/7e/3c0da41061a2021cac7cd524fd57092adbe5b515e8bf9005702e366802e2/pyasn1-0.6.5.tar.gz"
    sha256 "6b11616a6bcf3a40e635f082bb232fa57b5e0dd7f517bd7ddd69ec3794508a47"
  end

  resource "qrcode" do
    url "https://files.pythonhosted.org/packages/8f/b2/7fc2931bfae0af02d5f53b174e9cf701adbb35f39d69c2af63d4a39f81a9/qrcode-8.2.tar.gz"
    sha256 "35c3f2a4172b33136ab9f6b3ef1c00260dd2f66f858f24d88418a015f446506c"
  end

  resource "rsa" do
    url "https://files.pythonhosted.org/packages/da/8a/22b7beea3ee0d44b1916c0c1cb0ee3af23b700b6da9f04991899d0c555d4/rsa-4.9.1.tar.gz"
    sha256 "e7bdbfdb5497da4c07dfd35530e1a902659db6ff241e39d9953cad06ebd0ae75"
  end

  resource "telethon" do
    url "https://files.pythonhosted.org/packages/e4/e9/b0a7b4af3ad1302845cce64e62cfd9040d6ae2d8b49c391a51dddc347eea/telethon-1.46.0.tar.gz"
    sha256 "8357f5719376a9c1ddf0999136a44594a5b21b453647f1e146c169483b6a67df"
  end

  def install
    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install resources.reject { |r| r.name == "telethon" }
    resource("telethon").stage do
      inreplace "pyproject.toml", "[tool.hatch.build.hooks.custom]\n", "" unless File.exist?("hatch_build.py")
      venv.pip_install Pathname.pwd
    end
    venv.pip_install_and_link buildpath
    pkgshare.install "src/agentg/skill"
  end

  def caveats
    <<~EOS
      To give Claude Code the agentg skill, run:
        agentg skill install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agentg --version")

    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    system bin/"agentg", "app", "add", "main", "--api-id", "123", "--api-hash", "abc"
    assert_equal "main", JSON.parse(shell_output("#{bin}/agentg app list"))["apps"].first["name"]
  end
end
