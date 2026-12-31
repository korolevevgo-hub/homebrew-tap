class AiTweakerMcp < Formula
  desc "Inspect local coding agent settings and storage through read-only MCP tools"
  homepage "https://github.com/korolevevgo-hub/AI-Tweaker"
  url "https://github.com/korolevevgo-hub/AI-Tweaker/archive/e5033aaf4ed99a277335834feb2daf07ed383b33.tar.gz"
  version "0.4.0"
  sha256 "b5fe71cfe137a2e38b47b70bab2f79303c2edf8b874879042840d60d59f2549c"
  license "MIT"
  revision 1

  depends_on "cryptography"
  depends_on :macos
  depends_on "python@3.14"

  # Begin locked wheels
  # Runtime: mcp==2.4.1 tomlkit==0.15.3

  on_arm do
    resource "pydantic-core" do
      url "https://files.pythonhosted.org/packages/5b/a6/5bc38ad74a5705bcfdf1fd4e2009a62638a45dc246e3b0fc8a86e8c9ff4b/pydantic_core-2.50.5-cp314-cp314-macosx_11_0_arm64.whl"
      sha256 "e8fe516a4b3b06e4ff83b9adee4a786d28a617e5fb5fe90bda49fb6f52a5ac19"
    end

    resource "rpds-py" do
      url "https://files.pythonhosted.org/packages/31/1d/a10cd0ffd8232096052d2d1f4ae69e44a0ea373db4a8a380031428303a78/rpds_py-2026.12.2-cp314-cp314-macosx_11_0_arm64.whl"
      sha256 "4cead6bd60b7fb0914ff0ed1277ad76d3e11f4db7a02dd1de7d63a90abe63d86"
    end
  end

  on_intel do
    resource "pydantic-core" do
      url "https://files.pythonhosted.org/packages/91/86/570c4fedb8eeab9062032bc45875490090477fddce932328a20b9cb834ff/pydantic_core-2.50.5-cp314-cp314-macosx_10_12_x86_64.whl"
      sha256 "00598ae680c6e4a17cda01910e49c0da8ce15610505e6c57cec3f15d83daef88"
    end

    resource "rpds-py" do
      url "https://files.pythonhosted.org/packages/e7/66/d41fe77a0e60189a33f948722d950d6c8383e1502dab1edfd57f97067317/rpds_py-2026.12.2-cp314-cp314-macosx_10_12_x86_64.whl"
      sha256 "dd347b9e3371ddc7a4730e5f34f5c3242dc72fa2f23bccbd539e865574cfec28"
    end
  end

  resource "annotated-types" do
    url "https://files.pythonhosted.org/packages/55/0d/2169574afa94e34f477ceba1e739ae508ddc920b8a54c9e8fa6427054fda/annotated_types-0.9.0-py3-none-any.whl"
    sha256 "aaec44242fa1ca64010f6ee8b9f5c19108ad9d0ffed1bdf51a6676c639261ed0"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/7f/91/e3093099b1b5fc519da2d0a3c08068408f0e9693481ae7bce5ccfd444280/anyio-4.17.0-py3-none-any.whl"
    sha256 "211f4001d0faeb9c51acbb0555f063aa074a1b19f93ae577af258c1a4b6db765"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/64/b4/17d4b0b2a2dc85a6df63d1157e028ed19f90d4cd97c36717afef2bc2f395/attrs-26.1.0-py3-none-any.whl"
    sha256 "c647aa4a12dfbad9333ca4e71fe62ddc36f4e63b2d260a37a8b83d2f043ac309"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/31/7d/164b7ffc8624fe9efb4221bf9af485d5c1e41b9ae118045d2b6dc5457d8b/click-8.5.1-py3-none-any.whl"
    sha256 "8bb5376d2006950386f8c6427613334a2acadc5f559cb80e638d00b4df957e37"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/04/4b/29cac41a4d98d144bf5f6d33995617b185d14b22401f75ca86f384e87ff1/h11-0.16.0-py3-none-any.whl"
    sha256 "63cf8bbe7522de3bf65932fda1d9c2772064ffb3dae62d55932da54b31cb6c86"
  end

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/86/b8/0cc4999437049af13d0e41c74d4ba1e5aa43bae7ae8f3cc0897b9bdd21fa/httpcore2-2.18.4-py3-none-any.whl"
    sha256 "e9f94085143ae194800c2bc0278a4be9e313cab3924ee456471f3fd05145cc4e"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/10/41/186d361f3384ed64a0c7c915e0568ecfbe98e63d6494f62a912b4038f572/httpx2-2.18.4-py3-none-any.whl"
    sha256 "4927c24567c854a0dc8b36fdfad0c112145d201b6471da55e033bb12a1a7f689"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/30/a7/caf58945e4b58d65a2e1600a58874c054186ed409c4ea39de423a0862dcb/idna-3.22-py3-none-any.whl"
    sha256 "31a31af1332d71003834bba75d6ace36b5c68932a27e803d745d3fb0e78988e4"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/69/90/f63fb5873511e014207a475e2bb4e8b2e570d655b00ac19a9a0ca0a385ee/jsonschema-4.26.0-py3-none-any.whl"
    sha256 "d489f15263b8d200f8387e64b4c3a75f06629559fb73deb8fdfb525f2dab50ce"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/41/45/1a4ed80516f02155c51f51e8cedb3c1902296743db0bbc66608a0db2814f/jsonschema_specifications-2025.9.1-py3-none-any.whl"
    sha256 "98802fee3a11ee76ecaca44429fda8a41bff98b00a0f2838151b113f210cc6fe"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/d5/76/065b985741857b145f8b3bec92548f39ae1781d52f58e21c583c5a34ca46/mcp-2.4.1-py3-none-any.whl"
    sha256 "172d0b4eca9ec477363d66482792d4f94fffed40d63983403bf4ed9d179f0681"
  end

  resource "mcp-types" do
    url "https://files.pythonhosted.org/packages/ed/d4/f2a4bf200fc0511a73e198e621ff197f4a851df90f4b9bc1d4afa5beb6ae/mcp_types-2.4.1-py3-none-any.whl"
    sha256 "7de6ba58ee5448a5609e7b78781c84bea90d6dbf624eaee0f62ff1adc8be8f3a"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/df/7a/5fb1f2575720f2eede57a24fa0b30a44b12e38d3ca1ca1268a4df2b6475b/opentelemetry_api-1.46.2-py3-none-any.whl"
    sha256 "fabde235081afc2c5a5203d5df75e15297720295c423a6258ac729b60d6ac15e"
  end

  resource "pydantic" do
    url "https://files.pythonhosted.org/packages/8a/8c/824a686c4ba815ddb0722f9e66272088bccd4e1ae1d2f7015375e4a4fc7f/pydantic-2.14.4-py3-none-any.whl"
    sha256 "653a2ad9f6d8858529c77c72717d0ea991d6c6837fe683246b2f4b2bbfc3fadc"
  end

  resource "pyjwt" do
    url "https://files.pythonhosted.org/packages/50/ca/44de4e75f8aadc457f0634be3b542815078ded46dca30efb960edeecad6e/pyjwt-2.15.1-py3-none-any.whl"
    sha256 "42d59d631f7768a1028a64c7ff581a9bf7519804daf91fc5b6c56e30eec5e193"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/ba/0c/7cac656d268ae5b1c7626759d5481e1235656c6dfd21db32d0c8cdd9f066/python_multipart-0.0.37-py3-none-any.whl"
    sha256 "d5b93904aa435d764f9fe8136daf870671aeaba51655be8c1112131bfe8369cd"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/2c/58/ca301544e1fa93ed4f80d724bf5b194f6e4b945841c5bfd555878eea9fcb/referencing-0.37.0-py3-none-any.whl"
    sha256 "381329a9f99628c9069361716891d34ad94af76e461dcb0335825aecc7692231"
  end

  resource "sse-starlette" do
    url "https://files.pythonhosted.org/packages/a4/e8/b412574d156627f6f5af0a42a2c4018a0559b6986f80157c6cca1e0299e7/sse_starlette-5.0.1-py3-none-any.whl"
    sha256 "1304e33a72c74c4f226f8dd14a4954906689d0e634c56d9a047f53b0096e3dd3"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/4f/c5/fe416a5a1e7666ad242bfe3fc875a3e0bc41636d0dbe55392ea6cabdda36/starlette-1.11.2-py3-none-any.whl"
    sha256 "90b90d0111f9dee1411d613b4a57efb31e6cd8c3f506efddd5f7b15dd32e1aa1"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c3/49/6b0a22e69c844c0b18cb66c206bdd791693d0cf845badc5f84e6448f2192/tomlkit-0.15.3-py3-none-any.whl"
    sha256 "a83ce6de3b648e68dd9b50aabadad749ba823eb58b1d026f3c0a283c4767a9c1"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/51/e9/3a7820be2bb0fe53b6bc9c3be26d3d1158004e4c3ab953aa6840b955b1e9/truststore-0.10.5-py3-none-any.whl"
    sha256 "9aaaedaefaf06d8b206278cf8b5012bc897f485a874503501e12d776df78951c"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/49/d3/b8441a820a491ddfc024b0b0cf0393375b75ea13866d9c66727e54c2fc80/typing_extensions-4.16.0-py3-none-any.whl"
    sha256 "481caa481374e813c1b176ada14e97f1f67a4539ce9cfeb3f350d78d6370c2e8"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/de/0c/ea2544850a7c135e15033a5c7a8e7211136184b7ae63e2239d557c2b3019/typing_inspection-0.4.5-py3-none-any.whl"
    sha256 "bc210535442b39e1bf2805e0c7a17dfd6a4ace760c84c7f7d16245d23a6b1c39"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/0c/91/6f86d2781c752382f77f9b7f1dbbbaafd5172e9cc7b36a9804f99a0d9007/uvicorn-0.58.0-py3-none-any.whl"
    sha256 "438461e63406d4d7688c70cfe5b83ac9bbb3dae0554e653fe4d154c64665603e"
  end
  # End locked wheels

  def install
    python = formula_opt_bin("python@3.14")/"python3.14"
    # Restore the original wheel filenames, without Homebrew's cache prefixes.
    wheels = resources.map do |r|
      path = buildpath/File.basename(r.url)
      cp r.cached_download, path
      path
    end
    system python, "-I", "-m", "pip", "--isolated", "--disable-pip-version-check", "install",
           "--no-index", "--no-deps", "--no-compile", "--ignore-installed",
           "--target=#{libexec}/vendor", *wheels

    # Generated client JSON must survive a Homebrew upgrade and use this launcher.
    server = "extensions/ai_tweaker_mcp.py"
    inreplace server do |s|
      s.gsub! "command = sys.executable", "command = \"#{opt_bin}/ai-tweaker-mcp\""
      s.gsub!(/^    args = \[\] if getattr\(sys, "frozen".*$/, "    args = []")
    end
    libexec.install "src/ai_agent_cleaner", server
    (bin/"ai-tweaker-mcp").write <<~PYTHON
      #!#{python} -I
      import sys
      sys.path[:0] = ["#{opt_libexec}", "#{opt_libexec}/vendor"]
      from ai_tweaker_mcp import main
      main()
    PYTHON
  end

  test do
    binary = bin/"ai-tweaker-mcp"
    config = JSON.parse(shell_output("#{binary} --config mcp"))
    assert_equal({ "command" => (opt_bin/"ai-tweaker-mcp").to_s, "args" => [] },
                 config.fetch("mcpServers").fetch("ai-tweaker"))
    assert_equal [], JSON.parse(shell_output("#{binary} --report agents")).fetch("detected")
  end
end
