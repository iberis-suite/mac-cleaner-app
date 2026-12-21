cask "mac-cleaner-app" do
  version "0.2.4"
  sha256 "e8e69c9cf5152dfd51e01c4145c79146456b91bd3b70a227fa88df32da8fe559"

  url "https://github.com/iberis-suite/mac-cleaner-app/releases/download/v#{version}/MacCleaner-#{version}.zip"
  name "Mac Cleaner"
  desc "Menu bar app to monitor and clean your Mac"
  homepage "https://github.com/iberis-suite/mac-cleaner-app"

  depends_on macos: :ventura

  app "Mac Cleaner.app"

  uninstall quit: "com.iberis-suite.mac-cleaner"

  zap trash: [
    "~/Library/Preferences/com.iberis-suite.mac-cleaner.plist",
    "~/Library/LaunchAgents/com.iberis-suite.mac-cleaner.weekly.plist",
    "~/Library/Logs/mac-cleaner-weekly.log",
  ]
end
