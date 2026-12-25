require "test_helper"

class DocsTest < ActionDispatch::IntegrationTest
  test "OpenAPI document loads with scalar values represented by their schema types" do
    get "/api-docs/v1/swagger.yaml"

    assert_response :ok
    document = YAML.safe_load(response.body)
    protocol_version = document.dig(
      "paths", "/v1/mcp", "post", "responses", "200", "content",
      "application/json", "examples", "InitializeSuccess", "value",
      "result", "protocolVersion"
    )

    assert_equal "2024-11-05", protocol_version
  end
end
