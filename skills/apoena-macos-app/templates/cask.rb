cask "{{TOKEN}}" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/jcalixte/{{TOKEN}}/releases/download/v#{version}/{{EXECUTABLE}}-#{version}.zip"
  name "{{NAME}}"
  desc "{{DESC}}"
  homepage "https://github.com/jcalixte/{{TOKEN}}"

  depends_on macos: :sonoma

  app "{{NAME}}.app"

  uninstall quit: "{{BUNDLE_ID}}"

  zap trash: [
    "~/Library/Caches/{{BUNDLE_ID}}",
    "~/Library/Preferences/{{BUNDLE_ID}}.plist",
  ]
end
