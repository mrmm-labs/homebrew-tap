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

## Updates

[Renovate](https://docs.renovatebot.com) opens a pull request when upstream publishes a new release.
The `cask-sha` workflow then recomputes the `sha256` for that version, pushes it to the PR branch, and runs `brew style` and `brew audit --cask`.

## License

[MIT](LICENSE)
