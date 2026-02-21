# GLM Usage CLI

A Ruby command-line tool for querying GLM Coding Plan usage statistics from Z.ai and ZHIPU platforms.

## Features

- Query model usage statistics
- Query tool (MCP) usage statistics
- Query quota limits
- Support multiple platforms (Z.ai, ZHIPU production, ZHIPU development)
- **JSON output in array-of-objects format** (easy to parse and filter)
- **Markdown table output** (human-readable terminal output)
- Pretty JSON output formatting
- Custom time range queries
- Uses only Ruby standard library (no external dependencies)

## Installation

### From Source

```bash
cd glm_usage_cli
gem build glm_usage_cli.gemspec
gem install glm_usage_cli-0.1.0.gem
```

### Direct Execution

```bash
cd glm_usage_cli
ruby bin/glm-usage [options] <command>
```

## Configuration

Set your API key as an environment variable:

```bash
export BIGMODEL_API_KEY="your-api-key-here"
```

Or use the existing Claude Code token:

```bash
export ANTHROPIC_AUTH_TOKEN="your-token-here"
```

## Usage

### Commands

#### Get Quota Limits

```bash
ruby bin/glm-usage quota
```

#### Get Model Usage

```bash
ruby bin/glm-usage model-usage
```

#### Get Tool Usage

```bash
ruby bin/glm-usage tool-usage
```

### Options

#### Output Format

By default, output is JSON. Use `--format table` for human-readable Markdown tables:

```bash
# JSON format (default)
ruby bin/glm-usage model-usage

# Table format
ruby bin/glm-usage model-usage --format table
ruby bin/glm-usage tool-usage -f table
ruby bin/glm-usage quota --format table
```

#### Platform Selection

```bash
ruby bin/glm-usage quota --platform zhipu          # ZHIPU production (default)
ruby bin/glm-usage quota --platform zhipu-dev      # ZHIPU development
ruby bin/glm-usage quota --platform zai            # Z.ai platform
```

#### Custom Time Range

By default, the tool queries from yesterday at the current hour to today at the current hour.

```bash
ruby bin/glm-usage model-usage \
  --start-time "2025-12-28 00:00:00" \
  --end-time "2025-12-29 23:59:59"
```

#### Disable Pretty JSON

```bash
ruby bin/glm-usage quota --no-pretty
```

#### Help and Version

```bash
ruby bin/glm-usage --help
ruby bin/glm-usage --version
```

## Examples

### Example 1: Check Current Quota (JSON)

```bash
$ ruby bin/glm-usage quota
{
  "limits": [
    {
      "type": "MCP usage(1 Month)",
      "percentage": 0,
      "currentUsage": 0,
      "total": 1000,
      "usageDetails": [
        {
          "modelCode": "search-prime",
          "usage": 0
        }
      ]
    },
    {
      "type": "Token usage(5 Hour)",
      "percentage": 0
    }
  ]
}
```

### Example 2: Get Model Usage (JSON)

```bash
$ ruby bin/glm-usage model-usage --start-time "2026-02-12 00:00:00" --end-time "2026-02-12 05:00:00"
[
  {"time": "2026-02-12 00:00", "calls": 0, "tokens": 0},
  {"time": "2026-02-12 01:00", "calls": 0, "tokens": 0},
  {"time": "2026-02-12 02:00", "calls": 5, "tokens": 62414},
  {"time": "2026-02-12 03:00", "calls": 0, "tokens": 0},
  {"time": "2026-02-12 04:00", "calls": 0, "tokens": 0},
  {"time": "TOTAL", "calls": 5, "tokens": 62414}
]
```

### Example 3: Get Model Usage (Table)

```bash
$ ruby bin/glm-usage model-usage --format table --start-time "2026-02-12 00:00:00" --end-time "2026-02-12 05:00:00"
| Time            | Calls | Tokens |
|-----------------|-------|--------|
| 2026-02-12 00:00|     0 |      0 |
| 2026-02-12 01:00|     0 |      0 |
| 2026-02-12 02:00|     5 |  62414 |
| 2026-02-12 03:00|     0 |      0 |
| 2026-02-12 04:00|     0 |      0 |
| TOTAL           |     5 |  62414 |
```

### Example 4: Get Tool Usage (Table)

```bash
$ ruby bin/glm-usage tool-usage --format table
| Time            | Network Search | Web Read |
|-----------------|----------------|----------|
| 2026-02-12 00:00|              0 |        0 |
| 2026-02-12 01:00|              0 |        0 |
| TOTAL           |              0 |        0 |
```

### Example 5: Get Quota (Table)

```bash
$ ruby bin/glm-usage quota --format table
| Type               | Current Usage | Total | Percentage |
|--------------------|---------------|-------|------------|
| MCP usage(1 Month) |             0 |  1000 |          0 |
| Token usage(5 Hour)|             0 |     - |          0 |
```

## API Endpoints

The CLI interacts with the following endpoints:

| Endpoint | Description | Parameters |
|----------|-------------|------------|
| `/api/monitor/usage/model-usage` | Model usage statistics | startTime, endTime |
| `/api/monitor/usage/tool-usage` | Tool (MCP) usage statistics | startTime, endTime |
| `/api/monitor/usage/quota/limit` | Quota limits | None |

## Platform URLs

- **Z.ai**: `https://api.z.ai`
- **ZHIPU (Production)**: `https://open.bigmodel.cn`
- **ZHIPU (Development)**: `https://dev.bigmodel.cn`

## Requirements

- Ruby 2.6 or higher
- No external gem dependencies (uses only Ruby stdlib)

## Development

### Project Structure

```
glm_usage_cli/
├── bin/
│   └── glm-usage              # Executable CLI entry point
├── lib/
│   ├── glm_usage_cli.rb       # Main module
│   └── glm_usage_cli/
│       ├── version.rb         # Version constant
│       ├── client.rb          # API client with JSON transformation
│       ├── cli.rb             # CLI interface with format routing
│       └── table_formatter.rb # Markdown table formatter
├── glm_usage_cli.gemspec      # Gem specification
└── README.md                  # This file
```

### Running Tests

```bash
ruby bin/glm-usage quota --debug
```

## Error Handling

The CLI provides clear error messages for common issues:

- Missing API key
- Invalid platform selection
- Invalid time format
- Invalid format selection
- API errors (401, 400, etc.)

## License

MIT License
