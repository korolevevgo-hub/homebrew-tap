cask "ai-tweaker" do
  arch arm: "arm64", intel: "x86_64"

  version "1.0.1"
  sha256 arm:   "aae0cd60a698a910557a96013f9312e70ccb2a83978f9e07879d177e89d4d1cd",
         intel: "69fc515d0edf71e077b5965c6c5679006b725e5300f8f4e94b9a191da3c436a9"

  url "https://github.com/korolevevgo-hub/AI-Tweaker/releases/download/v#{version}/ai-tweaker-macos-#{arch}.dmg",
      verified: "github.com/korolevevgo-hub/AI-Tweaker/"
  name "AI Tweaker"
  desc "Review local coding agent permissions, MCP settings and storage"
  homepage "https://korolevevgo-hub.github.io/AI-Tweaker/"

  app "AI Tweaker.app"

  caveats <<~EOS
    Apple has not notarized this build. macOS may warn on first launch.
    Review the first-launch guide at https://korolevevgo-hub.github.io/AI-Tweaker/#launch-macos
  EOS
end
