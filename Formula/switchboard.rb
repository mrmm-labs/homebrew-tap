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
               raise(CurlDownloadStrategyError.new(url, "HOMEBREW_GITHUB_API_TOKEN is not set (read-only token for #{@owner}/#{@repo})"))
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

  def asset_api_url(timeout)
    api = "https://api.github.com/repos/#{@owner}/#{@repo}/releases/tags/#{@tag}"
    out = curl_output("--fail", api, header: auth_headers + ["Accept: application/vnd.github+json"],
                      secrets: [token], timeout:)
    raise CurlDownloadStrategyError.new(url, "release #{@tag} of #{@owner}/#{@repo}: #{last_line(out.stderr)}") unless out.success?

    asset = JSON.parse(out.stdout).fetch("assets").find { |a| a["name"] == @asset }
    raise CurlDownloadStrategyError.new(url, "no asset #{@asset} in #{@owner}/#{@repo} #{@tag}") unless asset

    "https://api.github.com/repos/#{@owner}/#{@repo}/releases/assets/#{asset.fetch("id")}"
  end

  def _fetch(url:, resolved_url:, timeout:)
    ohai "Downloading #{@asset} from #{@owner}/#{@repo} #{@tag}"
    curl_download asset_api_url(timeout), to: temporary_path, timeout:,
                  header: auth_headers + ["Accept: application/octet-stream"], secrets: [token]
  end
end

class Switchboard < Formula
  desc "Switchboard core, CLI and plugins for a Mac"
  homepage "https://github.com/mrmm-labs/agents-switchboard"
  version "0.2.0"
  depends_on arch: :arm64
  depends_on :macos

  url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.2.0/switchboard-ctl-darwin-arm64",
      using: SbPrivateReleaseDownloadStrategy
  sha256 "14fb3acb04d8a29e2ddc4d32646e5c168411969a0b6f6043daaee32dd4430102"

  resource "switchboard-node" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.2.0/switchboard-node-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "63f5a63970cd5d8c4c34258a54b732ccf56bd41146610e32b0661b6e81cfed8a"
  end

  resource "switchboard" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.2.0/switchboard-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "8aaa6220860b8148285a218e79866c173b32d447ab71ed9afe13f695feaa3c7d"
  end

  resource "switchboard-bitwarden" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.2.0/switchboard-bitwarden-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "1a965de6a89dd074e374b8b881d5855d173ac807fbd921a879a169949040a978"
  end

  resource "switchboard-github-app" do
    url "https://github.com/mrmm-labs/agents-switchboard/releases/download/v0.2.0/switchboard-github-app-darwin-arm64",
        using: SbPrivateReleaseDownloadStrategy
    sha256 "cdb399425abe1c0340637adc9e1517872b59ede8c85c53b0da5611de305b47a8"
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
    resource("switchboard-bitwarden").stage { libexec.install "switchboard-bitwarden-darwin-arm64" => "switchboard-bitwarden" }
    chmod 0755, libexec/"switchboard-bitwarden"
    resource("switchboard-github-app").stage { libexec.install "switchboard-github-app-darwin-arm64" => "switchboard-github-app" }
    chmod 0755, libexec/"switchboard-github-app"
    resource("plugins-bastion").stage { (libexec/"plugins").install "switchboard-bastion-darwin-arm64" => "bastion" }
    chmod 0755, libexec/"plugins/bastion"
    resource("plugins-chat-approval").stage { (libexec/"plugins").install "switchboard-chat-approval-darwin-arm64" => "chat-approval" }
    chmod 0755, libexec/"plugins/chat-approval"
    resource("plugins-chat-notify").stage { (libexec/"plugins").install "switchboard-chat-notify-darwin-arm64" => "chat-notify" }
    chmod 0755, libexec/"plugins/chat-notify"
    resource("plugins-linear").stage { (libexec/"plugins").install "switchboard-linear-darwin-arm64" => "linear" }
    chmod 0755, libexec/"plugins/linear"
    resource("plugins-linear-tracker").stage { (libexec/"plugins").install "switchboard-linear-tracker-darwin-arm64" => "linear-tracker" }
    chmod 0755, libexec/"plugins/linear-tracker"
    resource("plugins-telegram").stage { (libexec/"plugins").install "switchboard-telegram-darwin-arm64" => "telegram" }
    chmod 0755, libexec/"plugins/telegram"
    resource("plugins-touchid").stage { (libexec/"plugins").install "switchboard-touchid-darwin-arm64" => "touchid" }
    chmod 0755, libexec/"plugins/touchid"
    (libexec/"SHA256SUMS").write <<~SUMS
      63f5a63970cd5d8c4c34258a54b732ccf56bd41146610e32b0661b6e81cfed8a  switchboard-node
      8aaa6220860b8148285a218e79866c173b32d447ab71ed9afe13f695feaa3c7d  switchboard
      1a965de6a89dd074e374b8b881d5855d173ac807fbd921a879a169949040a978  switchboard-bitwarden
      cdb399425abe1c0340637adc9e1517872b59ede8c85c53b0da5611de305b47a8  switchboard-github-app
      48408b7a08a1f13269d184913b5de2d4249e09c07901bba0d3d97b1dd6eb6a99  plugins/bastion
      272c4255b2c6ce02134521df3536f4abcbeb21af5ca6af436df0155dac401f97  plugins/chat-approval
      02dc9a9da5e441fa2ce8092aa92613fed0b1af9c47df23a0617218385bf759d8  plugins/chat-notify
      cedafa39e8f6019de6ac626b915cf557d6b863249d8e8379ae1da293d971d8b9  plugins/linear
      7b1f5417dbff8f450335c52af8dc85b5a745a7bd64425d5f5d456502ad8e4ce1  plugins/linear-tracker
      61307b77df6e839a7951f8348d3f834ec21760673de24aa26a82692f095cf05a  plugins/telegram
      06e7703394219d3116d37438429f23acfbe7a7a2addf5b69bcbbf7fddbd78113  plugins/touchid
      14fb3acb04d8a29e2ddc4d32646e5c168411969a0b6f6043daaee32dd4430102  switchboard-ctl
    SUMS
    bin.install_symlink libexec/"switchboard", libexec/"switchboard-ctl"
  end

  def caveats
    <<~EOS
      Next: switchboard-ctl install -id <name> -edge-url <url>
      The binaries are staged under #{opt_libexec}; nothing runs from there.
    EOS
  end

  test do
    assert_match "switchboard", shell_output("#{libexec}/switchboard-ctl --help 2>&1", 0..2)
  end
end
