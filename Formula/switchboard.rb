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

  def last_line(text)
    text.lines.map(&:strip).reject(&:empty?).last.to_s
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
      raise CurlDownloadStrategyError.new(url,
"release #{@tag} of #{@owner}/#{@repo}: #{last_line(out.stderr)}")
    end

    asset = JSON.parse(out.stdout).fetch("assets").find { |a| a["name"] == @asset }
    raise CurlDownloadStrategyError.new(url, "no asset #{@asset} in #{@owner}/#{@repo} #{@tag}") unless asset

    asset_url = "https://api.github.com/repos/#{@owner}/#{@repo}/releases/assets/#{asset.fetch("id")}"
    curl_download asset_url, to: temporary_path, timeout:,
                  header: auth_headers + ["Accept: application/octet-stream"], secrets: [token]
  end
end

class Switchboard < Formula
  desc "Core, CLI and plugins for a Mac"
  homepage "https://github.com/mrmm-labs/agents-switchboard"
  url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.4.0/switchboard-ctl-darwin-arm64",
      using: SbPrivateReleaseDownloadStrategy
  version "0.4.0"
  sha256 "ae7cd4a460ec26ccbc62ca36acd7c4b3939b3cb101a1e5be874577289d17b369"
  depends_on arch: :arm64
  depends_on :macos

  resource "switchboard-node" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.4.0/switchboard-node-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "1a3bec258a235aa18bd6acf15d352eabf989809530cdd253eb0bc00f38375849"
  end

  resource "switchboard" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.4.0/switchboard-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "8ed01f1f6ba2519aed99b610b342609a1608075b475388d78d3142c80a40733d"
  end

  resource "switchboard-bitwarden" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.4.0/switchboard-bitwarden-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "deda0ec874fc8947853d7488575112c78a25b69653291f4700686ddcc5d8a654"
  end

  resource "switchboard-github-app" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.4.0/switchboard-github-app-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "5b69b4059f59177209525e7d0e54896bdcbfacd8ef8ffba02ed6862497bd615b"
  end

  resource "plugins-bastion" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-bastion-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "48408b7a08a1f13269d184913b5de2d4249e09c07901bba0d3d97b1dd6eb6a99"
  end

  resource "plugins-chat-approval" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-chat-approval-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "272c4255b2c6ce02134521df3536f4abcbeb21af5ca6af436df0155dac401f97"
  end

  resource "plugins-chat-notify" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-chat-notify-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "02dc9a9da5e441fa2ce8092aa92613fed0b1af9c47df23a0617218385bf759d8"
  end

  resource "plugins-linear" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-linear-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "cedafa39e8f6019de6ac626b915cf557d6b863249d8e8379ae1da293d971d8b9"
  end

  resource "plugins-linear-tracker" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-linear-tracker-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "7b1f5417dbff8f450335c52af8dc85b5a745a7bd64425d5f5d456502ad8e4ce1"
  end

  resource "plugins-telegram" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-telegram-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "61307b77df6e839a7951f8348d3f834ec21760673de24aa26a82692f095cf05a"
  end

  resource "plugins-touchid" do
    url "https://github.com/mrmm-labs/switchboard-plugins/releases/download/v0.2.0/switchboard-touchid-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "06e7703394219d3116d37438429f23acfbe7a7a2addf5b69bcbbf7fddbd78113"
  end

  def install
    chmod 0755, "switchboard-ctl-darwin-arm64"
    libexec.install "switchboard-ctl-darwin-arm64" => "switchboard-ctl"
    resource("switchboard-node").stage { libexec.install "switchboard-node-darwin-arm64" => "switchboard-node" }
    chmod 0755, libexec/"switchboard-node"
    resource("switchboard").stage { libexec.install "switchboard-darwin-arm64" => "switchboard" }
    chmod 0755, libexec/"switchboard"
    resource("switchboard-bitwarden").stage do
      libexec.install "switchboard-bitwarden-darwin-arm64" => "switchboard-bitwarden"
    end
    chmod 0755, libexec/"switchboard-bitwarden"
    resource("switchboard-github-app").stage do
      libexec.install "switchboard-github-app-darwin-arm64" => "switchboard-github-app"
    end
    chmod 0755, libexec/"switchboard-github-app"
    resource("plugins-bastion").stage { (libexec/"plugins").install "switchboard-bastion-darwin-arm64" => "bastion" }
    chmod 0755, libexec/"plugins/bastion"
    resource("plugins-chat-approval").stage do
      (libexec/"plugins").install "switchboard-chat-approval-darwin-arm64" => "chat-approval"
    end
    chmod 0755, libexec/"plugins/chat-approval"
    resource("plugins-chat-notify").stage do
      (libexec/"plugins").install "switchboard-chat-notify-darwin-arm64" => "chat-notify"
    end
    chmod 0755, libexec/"plugins/chat-notify"
    resource("plugins-linear").stage { (libexec/"plugins").install "switchboard-linear-darwin-arm64" => "linear" }
    chmod 0755, libexec/"plugins/linear"
    resource("plugins-linear-tracker").stage do
      (libexec/"plugins").install "switchboard-linear-tracker-darwin-arm64" => "linear-tracker"
    end
    chmod 0755, libexec/"plugins/linear-tracker"
    resource("plugins-telegram").stage do
      (libexec/"plugins").install "switchboard-telegram-darwin-arm64" => "telegram"
    end
    chmod 0755, libexec/"plugins/telegram"
    resource("plugins-touchid").stage { (libexec/"plugins").install "switchboard-touchid-darwin-arm64" => "touchid" }
    chmod 0755, libexec/"plugins/touchid"
    (libexec/"SHA256SUMS").write <<~SUMS
      1a3bec258a235aa18bd6acf15d352eabf989809530cdd253eb0bc00f38375849  switchboard-node
      8ed01f1f6ba2519aed99b610b342609a1608075b475388d78d3142c80a40733d  switchboard
      deda0ec874fc8947853d7488575112c78a25b69653291f4700686ddcc5d8a654  switchboard-bitwarden
      5b69b4059f59177209525e7d0e54896bdcbfacd8ef8ffba02ed6862497bd615b  switchboard-github-app
      48408b7a08a1f13269d184913b5de2d4249e09c07901bba0d3d97b1dd6eb6a99  plugins/bastion
      272c4255b2c6ce02134521df3536f4abcbeb21af5ca6af436df0155dac401f97  plugins/chat-approval
      02dc9a9da5e441fa2ce8092aa92613fed0b1af9c47df23a0617218385bf759d8  plugins/chat-notify
      cedafa39e8f6019de6ac626b915cf557d6b863249d8e8379ae1da293d971d8b9  plugins/linear
      7b1f5417dbff8f450335c52af8dc85b5a745a7bd64425d5f5d456502ad8e4ce1  plugins/linear-tracker
      61307b77df6e839a7951f8348d3f834ec21760673de24aa26a82692f095cf05a  plugins/telegram
      06e7703394219d3116d37438429f23acfbe7a7a2addf5b69bcbbf7fddbd78113  plugins/touchid
      ae7cd4a460ec26ccbc62ca36acd7c4b3939b3cb101a1e5be874577289d17b369  switchboard-ctl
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
    assert_match "switchboard", shell_output("#{libexec}/switchboard-ctl --help 2>&1", 0..2)
  end
end
