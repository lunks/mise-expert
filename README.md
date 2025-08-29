# mise plugin: expert (Elixir LSP)

Install and use the Expert language server via mise. Supports the frequently updating `nightly` builds.

## Quick Install

```
mise plugin install expert https://github.com/lunks/mise-expert
mise install expert@nightly
```

Refer to the [expert docs](https://github.com/elixir-lang/expert/blob/main/pages/installation.md) for usage instructions.

Update to the latest nightly (should work but untested):

```
mise upgrade expert@nightly
```

## Development

Link locally and test:

```
mise plugin link expert /path/to/this/directory
./test/test.sh
```

## Links

- Expert: https://github.com/elixir-lang/expert
- Nightly releases: https://github.com/elixir-lang/expert/releases/tag/nightly
