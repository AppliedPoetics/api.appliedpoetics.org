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

  test "transcription documentation uses the dedicated service and Vosk-compatible input" do
    get "/api-docs/v1/swagger.yaml"

    assert_response :ok
    document = YAML.safe_load(response.body)
    path = document.fetch("paths").fetch("/v1/transcriptions")
    operation = path.fetch("post")
    audio = operation.dig(
      "requestBody", "content", "multipart/form-data", "schema",
      "properties", "audio"
    )

    assert_equal "https://vosk.appliedpoetics.org", path.dig("servers", 0, "url")
    assert_equal [ "audio" ], operation.dig(
      "requestBody", "content", "multipart/form-data", "schema", "required"
    )
    assert_equal "binary", audio.fetch("format")
    assert_includes operation.fetch("description"), "/v1/transcriptions/stream"
    assert_includes operation.fetch("description"), "asyncapi.json"
    assert_equal "Transcriptions", operation.fetch("tags").first
  end
end
