class Enoch < Formula
  desc "Native programming language with mandatory contract verification"
  homepage "https://github.com/xraymemory/homebrew-enoch"
  url "https://github.com/xraymemory/homebrew-enoch/releases/download/v0.6.0/enoch-0.6.0-homebrew-darwin-arm64.tar.bz2"
  version "0.6.0"
  sha256 "d63b34bfe818aaa832e42f982df13c4d342e738880bdac8efc9ecd696677f808"
  license "MIT"

  depends_on :macos
  depends_on arch: :arm64
  depends_on "z3"

  def install
    libexec.install "libexec/enoch"
    tools = libexec/"enoch/bin"
    tools.install_symlink Formula["z3"].opt_bin/"z3" => "enoch-z3"
    %w[enochc enochscript enoch enoch-doc enoch-live enoch-live-web enoch-replay enoch-tokens].each do |command|
      exe = %w[enoch enochscript].include?(command) ? "enochc" : command
      bin.install_symlink tools/exe => command
    end
    %w[enoch-proof enoch-closed enoch-witness enoch-audit enoch-quest enoch-hub enoch-mcp enoch-lsp].each do |tool|
      bin.install_symlink tools/tool if (tools/tool).executable?
    end
    doc.install "docs", "README.md"
    pkgshare.install "examples"
  end

  test do
    (testpath/"answer.en").write <<~ENOCH
      Ђ "std/result"
      ►() § ●==0 ♪"answer"{
        x←success("answer")
        ✔ x.ok
        ★x.data
      }
      Ж check{✔ success("42").data=="42"}
    ENOCH
    system bin/"enoch", "--jobs", "2", "build", "answer.en", "-o", "answer"
    assert_equal "answer\n", shell_output("./answer")
    assert_equal "answer\n", shell_output("\"#{bin}/enochscript\" interpret answer.en")
    assert_equal "55\n", shell_output("\"#{bin}/enochscript\" -i '§●==0;♪55;★※☴²↑6'")
    (testpath/"refuse.en").write "►()§●==1{0}\n"
    assert_match "unproved", shell_output("\"#{bin}/enoch\" build refuse.en -o answer", 1)
    assert_equal "answer\n", shell_output("./answer")
  end
end
