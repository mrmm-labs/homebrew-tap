# homebrew-tap

Homebrew tap for [mrmm-labs](https://github.com/mrmm-labs).

```sh
brew install --cask mrmm-labs/tap/xmnative
```

## Casks

| Cask | Description | Upstream |
| --- | --- | --- |
| `xmnative` | Menu bar app to control Sony and Bose headphones settings from the Mac | [arno4000/xmnative](https://github.com/arno4000/xmnative) |

XMNative is ad-hoc signed and not notarized. See `brew info --cask mrmm-labs/tap/xmnative` for first-launch steps.

## Formulae

| Formula | Description |
| --- | --- |
| `switchboard` | The Switchboard core, CLI and plugins for a Mac (private releases) |
| `yabai-mrmm` | [yabai](https://github.com/mrmm-labs/yabai) with the macOS 27 window-move patch |

The `switchboard` releases are in private repositories, so `brew install` needs a token in `HOMEBREW_GITHUB_API_TOKEN` that can read them. Keep it in the login Keychain (service `brew-switchboard-releases`), not in a file, and pass it to the one command. The token source is one function, so it can change later without touching the formula:

```sh
sb-brew-token() { security find-generic-password -a "$USER" -s brew-switchboard-releases -w; }
brew-sb() { HOMEBREW_GITHUB_API_TOKEN="$(sb-brew-token)" brew "$@"; }
brew-sb install mrmm-labs/tap/switchboard   # the full name also trusts this one formula (Homebrew 6 and later)
```
The formula only stages the binaries under `libexec`. `switchboard-ctl` puts them in place.

### Formula updates

Every `switchboard` release opens a pull request here that regenerates `Formula/switchboard.rb` from the release's `SHA256SUMS` (a job in the release workflow of `agents-switchboard`, using the release GitHub App). By hand: in a checkout of `agents-switchboard`, `scripts/brew-formula.sh vX.Y.Z > Formula/switchboard.rb`, commit it here on a branch and open a pull request.
### What gates a formula pull request

The `main` ruleset requires the `lint` check of the `formula` workflow (`brew style` and `brew audit --strict` on every formula, in Homebrew's image) on every pull request, so the formula pull request of the release workflow can use GitHub auto-merge and merges only when `lint` is green. That workflow's own pull request is an exception to the rule that agents never use `--auto`: no agent merges it and the required check is what gates it. `brew test` needs the private release, so it runs only in the `install` job (after merge, weekly and on dispatch), not before the merge; a failure there is a follow-up fix.

## Updates

[Renovate](https://docs.renovatebot.com) opens a pull request when upstream publishes a new release.
The `cask-sha` workflow then recomputes the `sha256` for that version, pushes it to the PR branch, and runs `brew style` and `brew audit --cask`.

## License

[MIT](LICENSE)
