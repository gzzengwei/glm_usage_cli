# frozen_string_literal: true

require_relative "lib/glm_usage_cli/version"

Gem::Specification.new do |spec|
  spec.name = "glm_usage_cli"
  spec.version = GlmUsageCli::VERSION
  spec.authors = ["GLM Coding Plan"]
  spec.email = ["chao.gong@z.ai"]

  spec.summary = "CLI tool for querying GLM Coding Plan usage statistics"
  spec.description = "A command-line interface for querying model usage, tool usage, and quota limits from GLM Coding Plan API (Z.ai and ZHIPU platforms)"
  spec.homepage = "https://github.com/zai-org/zai-coding-plugins"
  spec.license = "Apache-2.0"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/zai-org/zai-coding-plugins"

  spec.files = Dir.glob("{bin,lib}/**/*") + %w[README.md]
  spec.bindir = "bin"
  spec.executables = ["glm-usage"]
  spec.require_paths = ["lib"]

  # No external dependencies - using only Ruby stdlib
end
