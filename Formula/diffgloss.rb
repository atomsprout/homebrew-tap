class Diffgloss < Formula
  desc "Explainability-first code review ledger for AI-written diffs"
  homepage "https://github.com/atomsprout/diffgloss"
  url "https://github.com/atomsprout/diffgloss/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "710fff45e7ae60bf7c3dc2c7004c870288af5c1747a6a5fff0e8428b4f617721"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "node"

  def install
    # TypeScript is a build-time dev dependency; the built CLI has zero runtime dependencies.
    system "npm", "install", *std_npm_args(prefix: false), "--include=dev"
    system "npm", "run", "build"

    libexec.install "dist", "schemas", "skills", "evals", "examples", "package.json"
    (bin/"diffgloss").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/dist/cli.js" "$@"
    SH
    doc.install "README.md", "README.zh-CN.md"
  end

  def caveats
    <<~EOS
      Open the interactive review workbench for the current repository:
        diffgloss ui
      The deterministic pass needs no API key:
        diffgloss inspect HEAD~1..HEAD
      LLM explanations use a provider key (ANTHROPIC_API_KEY, OPENAI_API_KEY, ...) or
      the model settings in the browser UI.

      The desktop app is a separate cask:
        brew install --cask atomsprout/tap/diffgloss-desktop

      Documentation and feedback: https://github.com/atomsprout/diffgloss
    EOS
  end

  test do
    # Offline golden eval with the deterministic mock provider
    assert_match "12/12 passed", shell_output("#{bin}/diffgloss eval")

    (testpath/"change.diff").write <<~DIFF
      diff --git a/app.ts b/app.ts
      --- a/app.ts
      +++ b/app.ts
      @@ -1,2 +1,3 @@
       export function run() {
      +  return 42;
       }
    DIFF
    system bin/"diffgloss", "inspect", "--diff", "change.diff", "--json-out", "ledger.json",
           "--out", "ledger.html"
    assert_match "\"total\":1", (testpath/"ledger.json").read.gsub(/\s/, "")
  end
end
