require "json"

# Downloads a release asset of a private GitHub repository with HOMEBREW_GITHUB_API_TOKEN and nothing else: not a `gh`
# login and not a stored login (Homebrew's own chain falls back to those; this strategy does not). The asset is
# fetched by its API id, because the browser URL answers 404 to a token on a private repository.
class SbPrivateReleaseDownloadStrategy < CurlDownloadStrategy
  RELEASE_URL = %r{\Ahttps://github\.com/([\w.-]+)/([\w.-]+)/releases/download/([^/]+)/([^/]+)\z}

  def initialize(url, name, version, **meta)
    super
    match = RELEASE_URL.match(url)
    raise CurlDownloadStrategyError.new(url, "not a GitHub release asset URL") unless match

    @owner, @repo, @tag, @asset = match.captures
  end

  private

  def token
    @token ||= Homebrew::EnvConfig.github_api_token.presence ||
               raise(CurlDownloadStrategyError.new(url,
"HOMEBREW_GITHUB_API_TOKEN is not set (read-only token for #{@owner}/#{@repo})"))
  end

  def auth_headers
    ["Authorization: Bearer #{token}", "X-GitHub-Api-Version: 2022-11-28"]
  end

  def resolve_url_basename_time_file_size(url, timeout: nil)
    [url, @asset, nil, nil, nil, false]
  end

  def _fetch(url:, resolved_url:, timeout:)
    ohai "Downloading #{@asset} from #{@owner}/#{@repo} #{@tag}"
    api = "https://api.github.com/repos/#{@owner}/#{@repo}/releases/tags/#{@tag}"
    out = curl_output("--fail", api, header: auth_headers + ["Accept: application/vnd.github+json"],
                      secrets: [token], timeout:)
    unless out.success?
      reason = out.stderr.lines.map(&:strip).reject(&:empty?).last
      raise CurlDownloadStrategyError.new(url, "release #{@tag} of #{@owner}/#{@repo}: #{reason}")
    end

    asset = JSON.parse(out.stdout).fetch("assets").find { |a| a["name"] == @asset }
    raise CurlDownloadStrategyError.new(url, "no asset #{@asset} in #{@owner}/#{@repo} #{@tag}") unless asset

    asset_id = asset.fetch("id")
    asset_url = "https://api.github.com/repos/#{@owner}/#{@repo}/releases/assets/#{asset_id}"
    curl_download asset_url, to: temporary_path, timeout:,
                  header: auth_headers + ["Accept: application/octet-stream"], secrets: [token]
  end
end

class Switchboard < Formula
  desc "Core, CLI and plugins for a Mac"
  homepage "https://github.com/mrmm-labs/agents-switchboard"
  url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-ctl-darwin-arm64",
      using: SbPrivateReleaseDownloadStrategy
  sha256 "fd413a41f4c9a8f0b7ee8cab5088434314859189d78bf69ad129c64ff690259b"
  depends_on arch: :arm64
  depends_on :macos

  resource "switchboard-node" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-node-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "bb5f3086f4e6cacf6fd4c26753361bc2492d5057e00178fc010eb3030e7d6bc6"
  end

  resource "switchboard-core" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "7ea5645ecf3739203ba961cc50007b8b4fbb9f1826e4758af5ed3557784d2cfb"
  end

  resource "switchboard-bitwarden" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-bitwarden-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "7b82a61bcf5bf8b39768d51e5df52e2c4cc6dd2336f8bb9fab2e67040fe5dc3f"
  end

  resource "switchboard-github-app" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-github-app-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "afbfacd358a0852fc38781336734e82989bf2f7eb2a4f84ca7fc2266c0bd5ce6"
  end

  resource "plugins-bastion-switchboard-bastion" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-bastion-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "926d18bc3a0793c3100816ee77a62848bfd8b7a0e354645b6126a8a48e31f98c"
  end

  resource "plugins-bastion-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-bastion.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "abe1f54d5b22c757097fb6cf557f309fa9130597579a1a763be741acfd4314ca"
  end

  resource "plugins-chat-approval-switchboard-chat-approval" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-chat-approval-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "2f975ed79763bd9e928d0258420747d2b39165825fa8b9260f714ba221b2a1d9"
  end

  resource "plugins-chat-approval-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-chat-approval.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "03d7656f5e1e7615acc44e4e8548752839296f0c566b8d6b373391e73f7acb79"
  end

  resource "plugins-chat-notify-switchboard-chat-notify" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-chat-notify-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "63b30be072576fe9f02e8b21ca0817e6214b6a367731f9a0af03bed62b8c9263"
  end

  resource "plugins-chat-notify-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-chat-notify.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "73afdfedcec54318c7536cd7fe2712894eb558ff6278fcd9dd9f8de7ae23d929"
  end

  resource "plugins-linear-switchboard-linear" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-linear-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "ccbf1bea98299a39e4fd163d6904f165c30b9e6f975113ae07c51985f49e88d3"
  end

  resource "plugins-linear-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-linear.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "bc659474f279d069e52ad1c28e4230811b44da5a1b3b1d0ff817e2969b7ccabe"
  end

  resource "plugins-linear-tracker-switchboard-linear-tracker" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-linear-tracker-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "c1ee5d6568d7f9e2aa8eca2e6209b754538f071e69cd028422b42d50a9ec7651"
  end

  resource "plugins-linear-tracker-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-linear-tracker.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "33caee98bb8bc288dcaf8146710092c3bd9ad41f4e4eefcb6506f4e7bd2e6f73"
  end

  resource "plugins-telegram-switchboard-telegram" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-telegram-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "1bc22d019ca65a39df78647f220354f9f8b3aefa5a62caee8bebf9ae5ac71429"
  end

  resource "plugins-telegram-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-telegram.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "a988d9d8064b28a373dedfc16ce392e87e0bcb6113345837714ab35a3d8d3fef"
  end

  resource "plugins-touchid-switchboard-touchid" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-touchid-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "fcc30bfde53aaefff2657442e5c263f66a0e0f1c63550cfa9cd246f392703fa9"
  end

  resource "plugins-touchid-plugin-json" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.6.0/switchboard-touchid.plugin.json",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "c4a77db0a240af37762e2ad8447ab78f5951a339fea5e2c62eea101a9a32e1d5"
  end

  def install
    chmod 0755, "switchboard-ctl-darwin-arm64"
    libexec.install "switchboard-ctl-darwin-arm64" => "switchboard-ctl"
    resource("switchboard-node").stage { libexec.install "switchboard-node-darwin-arm64" => "switchboard-node" }
    chmod 0755, libexec/"switchboard-node"
    resource("switchboard-core").stage { libexec.install "switchboard-darwin-arm64" => "switchboard" }
    chmod 0755, libexec/"switchboard"
    resource("switchboard-bitwarden").stage do
      libexec.install "switchboard-bitwarden-darwin-arm64" => "switchboard-bitwarden"
    end
    chmod 0755, libexec/"switchboard-bitwarden"
    resource("switchboard-github-app").stage do
      libexec.install "switchboard-github-app-darwin-arm64" => "switchboard-github-app"
    end
    chmod 0755, libexec/"switchboard-github-app"
    resource("plugins-bastion-switchboard-bastion").stage do
      (libexec/"plugins/bastion").install "switchboard-bastion-darwin-arm64" => "switchboard-bastion"
    end
    chmod 0755, libexec/"plugins/bastion/switchboard-bastion"
    resource("plugins-bastion-plugin-json").stage do
      (libexec/"plugins/bastion").install "switchboard-bastion.plugin.json" => "plugin.json"
    end
    resource("plugins-chat-approval-switchboard-chat-approval").stage do
      dir = libexec/"plugins/chat-approval"
      dir.install "switchboard-chat-approval-darwin-arm64" => "switchboard-chat-approval"
    end
    chmod 0755, libexec/"plugins/chat-approval/switchboard-chat-approval"
    resource("plugins-chat-approval-plugin-json").stage do
      (libexec/"plugins/chat-approval").install "switchboard-chat-approval.plugin.json" => "plugin.json"
    end
    resource("plugins-chat-notify-switchboard-chat-notify").stage do
      (libexec/"plugins/chat-notify").install "switchboard-chat-notify-darwin-arm64" => "switchboard-chat-notify"
    end
    chmod 0755, libexec/"plugins/chat-notify/switchboard-chat-notify"
    resource("plugins-chat-notify-plugin-json").stage do
      (libexec/"plugins/chat-notify").install "switchboard-chat-notify.plugin.json" => "plugin.json"
    end
    resource("plugins-linear-switchboard-linear").stage do
      (libexec/"plugins/linear").install "switchboard-linear-darwin-arm64" => "switchboard-linear"
    end
    chmod 0755, libexec/"plugins/linear/switchboard-linear"
    resource("plugins-linear-plugin-json").stage do
      (libexec/"plugins/linear").install "switchboard-linear.plugin.json" => "plugin.json"
    end
    resource("plugins-linear-tracker-switchboard-linear-tracker").stage do
      dir = libexec/"plugins/linear-tracker"
      dir.install "switchboard-linear-tracker-darwin-arm64" => "switchboard-linear-tracker"
    end
    chmod 0755, libexec/"plugins/linear-tracker/switchboard-linear-tracker"
    resource("plugins-linear-tracker-plugin-json").stage do
      (libexec/"plugins/linear-tracker").install "switchboard-linear-tracker.plugin.json" => "plugin.json"
    end
    resource("plugins-telegram-switchboard-telegram").stage do
      (libexec/"plugins/telegram").install "switchboard-telegram-darwin-arm64" => "switchboard-telegram"
    end
    chmod 0755, libexec/"plugins/telegram/switchboard-telegram"
    resource("plugins-telegram-plugin-json").stage do
      (libexec/"plugins/telegram").install "switchboard-telegram.plugin.json" => "plugin.json"
    end
    resource("plugins-touchid-switchboard-touchid").stage do
      (libexec/"plugins/touchid").install "switchboard-touchid-darwin-arm64" => "switchboard-touchid"
    end
    chmod 0755, libexec/"plugins/touchid/switchboard-touchid"
    resource("plugins-touchid-plugin-json").stage do
      (libexec/"plugins/touchid").install "switchboard-touchid.plugin.json" => "plugin.json"
    end
    (libexec/"SHA256SUMS").write <<~SUMS
      bb5f3086f4e6cacf6fd4c26753361bc2492d5057e00178fc010eb3030e7d6bc6  switchboard-node
      7ea5645ecf3739203ba961cc50007b8b4fbb9f1826e4758af5ed3557784d2cfb  switchboard
      7b82a61bcf5bf8b39768d51e5df52e2c4cc6dd2336f8bb9fab2e67040fe5dc3f  switchboard-bitwarden
      afbfacd358a0852fc38781336734e82989bf2f7eb2a4f84ca7fc2266c0bd5ce6  switchboard-github-app
      926d18bc3a0793c3100816ee77a62848bfd8b7a0e354645b6126a8a48e31f98c  plugins/bastion/switchboard-bastion
      abe1f54d5b22c757097fb6cf557f309fa9130597579a1a763be741acfd4314ca  plugins/bastion/plugin.json
      2f975ed79763bd9e928d0258420747d2b39165825fa8b9260f714ba221b2a1d9  plugins/chat-approval/switchboard-chat-approval
      03d7656f5e1e7615acc44e4e8548752839296f0c566b8d6b373391e73f7acb79  plugins/chat-approval/plugin.json
      63b30be072576fe9f02e8b21ca0817e6214b6a367731f9a0af03bed62b8c9263  plugins/chat-notify/switchboard-chat-notify
      73afdfedcec54318c7536cd7fe2712894eb558ff6278fcd9dd9f8de7ae23d929  plugins/chat-notify/plugin.json
      ccbf1bea98299a39e4fd163d6904f165c30b9e6f975113ae07c51985f49e88d3  plugins/linear/switchboard-linear
      bc659474f279d069e52ad1c28e4230811b44da5a1b3b1d0ff817e2969b7ccabe  plugins/linear/plugin.json
      c1ee5d6568d7f9e2aa8eca2e6209b754538f071e69cd028422b42d50a9ec7651  plugins/linear-tracker/switchboard-linear-tracker
      33caee98bb8bc288dcaf8146710092c3bd9ad41f4e4eefcb6506f4e7bd2e6f73  plugins/linear-tracker/plugin.json
      1bc22d019ca65a39df78647f220354f9f8b3aefa5a62caee8bebf9ae5ac71429  plugins/telegram/switchboard-telegram
      a988d9d8064b28a373dedfc16ce392e87e0bcb6113345837714ab35a3d8d3fef  plugins/telegram/plugin.json
      fcc30bfde53aaefff2657442e5c263f66a0e0f1c63550cfa9cd246f392703fa9  plugins/touchid/switchboard-touchid
      c4a77db0a240af37762e2ad8447ab78f5951a339fea5e2c62eea101a9a32e1d5  plugins/touchid/plugin.json
      fd413a41f4c9a8f0b7ee8cab5088434314859189d78bf69ad129c64ff690259b  switchboard-ctl
    SUMS
    bin.install_symlink libexec/"switchboard", libexec/"switchboard-ctl"
  end

  def caveats
    <<~EOS
      The binaries are staged under #{opt_libexec}; nothing runs from there.
      To install or update the running core from this release:
        switchboard-ctl update -release-dir "$(brew --prefix switchboard)/libexec"
    EOS
  end

  test do
    assert_match "switchboard", shell_output("#{libexec}/switchboard-ctl --help 2>&1")
  end
end
