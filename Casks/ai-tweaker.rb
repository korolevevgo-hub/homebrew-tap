cask "ai-tweaker" do
  arch arm: "arm64", intel: "x86_64"

  version "1.1.0"
  sha256 arm:   "0c5e74e4244de43dd058dea5ff931dfbae5ce8ac8acffcc0f4340b5946e68d58",
         intel: "621828ebacec61da1d8f8af77079a3f23a3dc139bd095e017430695fcd911a68"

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
