class McpToolLint < Formula
  include Language::Python::Virtualenv

  desc "Fast CLI and MCP server to lint MCP tool JSON schemas and token budgets"
  homepage "https://tidybytetools.com/tools/mcp-lint/"
  url "https://files.pythonhosted.org/packages/de/61/da0fd6811b85c82ad2572d5b273f31f8acf008a54b6794b78c0a17770448/mcp_tool_lint-1.1.0.tar.gz"
  sha256 "c0ce3fdecdaeb1ed1107703d9a2971c1f39e16133147e33032a0f944df576424"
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
