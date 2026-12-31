cask "ai-tweaker" do
  arch arm: "arm64", intel: "x86_64"

  version "1.2.0"
  sha256 arm:   "9d3fc161ccd9060aecd7bf194c87db1d6f3674b18dbd88b795b551c492947077",
         intel: "dd9d0207890b2fe3c66dfe2ce249ac039e8b345e5cd9cab9f70fbbfdc5302028"

  url "https://github.com/korolevevgo-hub/AI-Tweaker/releases/download/v#{version}/ai-tweaker-macos-#{arch}.dmg"
  name "AI Tweaker"
  desc "Review local coding agent permissions, MCP settings and storage"
  homepage "https://korolevevgo-hub.github.io/AI-Tweaker/"

  app "AI Tweaker.app"

  caveats <<~EOS
    Apple has not notarized this build. macOS may warn on first launch.
    Review the first-launch guide at https://korolevevgo-hub.github.io/AI-Tweaker/#launch-macos
  EOS
end
