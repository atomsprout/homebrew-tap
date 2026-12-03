cask "diffgloss-desktop" do
  arch arm: "aarch64", intel: "x64"

  version "0.5.0"
  sha256 arm:   "a857039e8a6e52c76e4fbbca4fa8531c880e93f60c57775d45a3a8d68e211708",
         intel: "17842e38f933a5d0ea04f57384a925908c82c9c62c09c5f8450c4957f4294942"

  url "https://github.com/atomsprout/diffgloss/releases/download/v#{version}/Diffgloss_#{version}_#{arch}.dmg"
  name "Diffgloss"
  desc "Desktop workbench for explainability-first review of AI-written diffs"
  homepage "https://github.com/atomsprout/diffgloss"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "Diffgloss.app"

  uninstall quit: "com.atomsprout.diffgloss"

  zap trash: [
    "~/Library/Application Support/com.atomsprout.diffgloss",
    "~/Library/Caches/com.atomsprout.diffgloss",
    "~/Library/Saved Application State/com.atomsprout.diffgloss.savedState",
    "~/Library/WebKit/com.atomsprout.diffgloss",
  ]

  caveats <<~EOS
    Diffgloss is not yet signed with a Developer ID or notarized, so macOS blocks the
    first launch. Open it once from /Applications, then allow it in
    System Settings → Privacy & Security → "Open Anyway".

    Drop any Git repository folder (or a file inside it) on the window to review its
    working tree or latest commit.

    The command-line tool is a separate formula:
      brew install atomsprout/tap/diffgloss

    Documentation and feedback: https://github.com/atomsprout/diffgloss
  EOS
end
