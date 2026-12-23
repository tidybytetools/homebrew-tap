# tidybytetools/homebrew-tap

Homebrew tap for tools by [Tidy Byte Tools](https://tidybytetools.com).

## mcp-tool-lint

`mcp-tool-lint` is a small, free linter for MCP (Model Context Protocol) tools. It reads the tool list an MCP server gives out and reports broken JSON schemas, wasted tokens, missing safety annotations and prompt-injection text. It has no runtime dependencies.

### Install

```bash
brew install tidybytetools/tap/mcp-tool-lint
```

Or tap first, then install by name:

```bash
brew tap tidybytetools/tap
brew install mcp-tool-lint
```

Works with Homebrew on macOS and Linux (Linuxbrew).

### Use

```bash
mcp-tool-lint --version
mcp-tool-lint tools.json            # lint a saved tools/list JSON file
mcp-tool-lint tools.json --format json
mcp-tool-lint --cmd "python my_server.py"   # start a local stdio MCP server and lint its tools
```

Exit codes: `0` clean, `1` errors found, `2` bad input.

### Upgrade and uninstall

```bash
brew upgrade mcp-tool-lint
brew uninstall mcp-tool-lint
```

### Links

- Online tool and docs: https://tidybytetools.com/tools/mcp-lint/
- PyPI: https://pypi.org/project/mcp-tool-lint/
- Source: https://github.com/tidybytetools/mcp-tool-lint
- GitHub Action (Marketplace): https://github.com/marketplace/actions/mcp-tool-lint
- Agent skill: https://www.skills.sh/tidybytetools/agent-skills

## License

MIT. See [LICENSE](LICENSE).
