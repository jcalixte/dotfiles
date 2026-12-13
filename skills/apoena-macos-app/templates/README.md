# {{NAME}}

{{DESC}}.

## Install

```sh
brew install --cask jcalixte/tap/{{TOKEN}}
```

Or find it in the [Apoena Store](https://github.com/jcalixte/apoena-store). It is signed with a
Developer ID and notarized, so it opens without a warning.

## Develop

Needs macOS 14, Xcode 16 (Swift 6 toolchain) and [`just`](https://github.com/casey/just).

```sh
just test      # format lint + unit tests
just run       # build/{{NAME}}.app, signed, opened
just publish patch   # notarize, tag, GitHub release, bump the cask in jcalixte/homebrew-tap
```
