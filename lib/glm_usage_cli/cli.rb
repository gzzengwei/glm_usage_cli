require 'optparse'
require 'json'

module GlmUsageCli
  class CLI
    COMMANDS = %w[model-usage tool-usage quota].freeze

    def initialize(args)
      @args = args
      @options = {
        platform: 'zhipu',
        pretty: true,
        format: 'json'
      }
    end

    def run
      parse_options!
      
      command = @args.shift
      
      unless COMMANDS.include?(command)
        show_usage
        exit 1
      end

      api_key = ENV['BIGMODEL_API_KEY'] || ENV['ANTHROPIC_AUTH_TOKEN']
      unless api_key
        $stderr.puts "Error: API key not found"
        $stderr.puts "Set BIGMODEL_API_KEY or ANTHROPIC_AUTH_TOKEN environment variable"
        exit 1
      end

      client = Client.new(api_key: api_key, platform: @options[:platform])
      
      result = case command
      when 'model-usage'
        client.model_usage(
          start_time: @options[:start_time],
          end_time: @options[:end_time]
        )
      when 'tool-usage'
        client.tool_usage(
          start_time: @options[:start_time],
          end_time: @options[:end_time]
        )
      when 'quota'
        client.quota_limit
      end

      output_result(result)
    rescue Error => e
      $stderr.puts "Error: #{e.message}"
      exit 1
    rescue => e
      $stderr.puts "Unexpected error: #{e.message}"
      $stderr.puts e.backtrace if @options[:debug]
      exit 1
    end

    private

    def parse_options!
      OptionParser.new do |opts|
        opts.banner = "Usage: glm-usage [options] <command>"
        opts.separator ""
        opts.separator "Commands:"
        opts.separator "  model-usage    Get model usage statistics"
        opts.separator "  tool-usage     Get tool (MCP) usage statistics"
        opts.separator "  quota          Get quota limits"
        opts.separator ""
        opts.separator "Options:"

        opts.on('-p', '--platform PLATFORM', 
                'Platform: zai, zhipu (default), zhipu-dev') do |platform|
          @options[:platform] = platform
        end

        opts.on('-s', '--start-time TIME', 
                'Start time (format: YYYY-MM-DD HH:MM:SS)') do |time|
          @options[:start_time] = time
        end

        opts.on('-e', '--end-time TIME', 
                'End time (format: YYYY-MM-DD HH:MM:SS)') do |time|
          @options[:end_time] = time
        end

        opts.on('-f', '--format FORMAT',
                'Output format: json (default), table') do |format|
          @options[:format] = format
        end

        opts.on('--no-pretty',
                'Disable pretty JSON formatting') do
          @options[:pretty] = false
        end

        opts.on('--debug',
                'Show debug information') do
          @options[:debug] = true
        end

        opts.on('-h', '--help', 'Show this help message') do
          puts opts
          exit
        end

        opts.on('-v', '--version', 'Show version') do
          puts "glm-usage version #{VERSION}"
          exit
        end
      end.parse!(@args)
    end

    def show_usage
      $stderr.puts "Usage: glm-usage [options] <command>"
      $stderr.puts ""
      $stderr.puts "Commands: #{COMMANDS.join(', ')}"
      $stderr.puts ""
      $stderr.puts "Run 'glm-usage --help' for more information"
    end

    def output_result(result)
      if @options[:format] == 'table'
        # For quota, pass the limits array; for others, pass the whole result
        table_data = result.is_a?(Hash) && result['limits'] ? result['limits'] : result
        puts TableFormatter.format(table_data)
      elsif @options[:pretty]
        puts JSON.pretty_generate(result)
      else
        puts JSON.generate(result)
      end
    end
  end
end
