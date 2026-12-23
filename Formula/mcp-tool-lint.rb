class McpToolLint < Formula
  include Language::Python::Virtualenv

  desc "Fast CLI and MCP server to lint MCP tool JSON schemas and token budgets"
  homepage "https://tidybytetools.com/tools/mcp-lint/"
  url "https://files.pythonhosted.org/packages/84/ab/7576355d730bc46d94fd514f0af86ecfe080998a7adbf74a24a619ed2971/mcp_tool_lint-1.0.0.tar.gz"
  sha256 "ace411139d45c5c28d2ef589a6e76e2b2250b15df8499286984c77936c477fa4"
  license "MIT"

  depends_on "python@3.12"

  # mcp-tool-lint has no runtime dependencies (standard library only).
  # pip still builds the sdist in an isolated environment, which needs setuptools from PyPI.
  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcp-tool-lint --version")

    # A clean tools/list reply: no findings, score 100, exit code 0.
    (testpath/"good-tools.json").write <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 2,
        "result": {
          "tools": [
            {
              "name": "get_weather",
              "description": "Get the current weather for a city, including temperature and conditions.",
              "inputSchema": {
                "type": "object",
                "properties": {
                  "city": {
                    "type": "string",
                    "description": "City name, for example 'Austin'."
                  }
                },
                "required": ["city"],
                "additionalProperties": false
              },
              "annotations": {
                "readOnlyHint": true,
                "destructiveHint": false,
                "idempotentHint": true,
                "openWorldHint": true
              }
            }
          ]
        }
      }
    JSON
    output = shell_output("#{bin}/mcp-tool-lint #{testpath}/good-tools.json")
    assert_match "No problems found.", output
    assert_match "Score: 100/100", output

    json = shell_output("#{bin}/mcp-tool-lint #{testpath}/good-tools.json --format json")
    assert_match '"score": 100', json

    # A broken tool: a name with a space (MTL002) and no inputSchema (MTL007); exit code 1.
    (testpath/"bad-tools.json").write <<~JSON
      {
        "tools": [
          {
            "name": "delete user",
            "description": "Delete a user account from the system by its numeric ID."
          }
        ]
      }
    JSON
    output = shell_output("#{bin}/mcp-tool-lint #{testpath}/bad-tools.json", 1)
    assert_match "MTL002", output
    assert_match "MTL007", output

    # Invalid JSON is an input error: exit code 2.
    (testpath/"broken.json").write "{not json"
    shell_output("#{bin}/mcp-tool-lint #{testpath}/broken.json 2>&1", 2)
  end
end
