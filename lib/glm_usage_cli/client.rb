require 'net/http'
require 'uri'
require 'json'
require 'time'

module GlmUsageCli
  class Client
    PLATFORMS = {
      'zai' => 'https://api.z.ai',
      'zhipu' => 'https://open.bigmodel.cn',
      'zhipu-dev' => 'https://dev.bigmodel.cn'
    }.freeze

    def initialize(api_key:, platform: 'zhipu')
      @api_key = api_key
      @base_url = PLATFORMS[platform]
      
      raise Error, "Invalid platform: #{platform}. Valid options: #{PLATFORMS.keys.join(', ')}" unless @base_url
      raise Error, "API key is required" unless @api_key && !@api_key.empty?
    end

    def model_usage(start_time: nil, end_time: nil)
      times = calculate_time_range(start_time, end_time)
      result = get_usage('/api/monitor/usage/model-usage', times)
      transform_model_usage(result)
    end

    def tool_usage(start_time: nil, end_time: nil)
      times = calculate_time_range(start_time, end_time)
      result = get_usage('/api/monitor/usage/tool-usage', times)
      transform_tool_usage(result)
    end

    def quota_limit
      get_usage('/api/monitor/usage/quota/limit', {}, process_quota: true)
    end

    private

    def calculate_time_range(start_time, end_time)
      if start_time && end_time
        { startTime: start_time, endTime: end_time }
      else
        now = Time.now
        start_date = Time.new(now.year, now.month, now.day - 1, now.hour, 0, 0)
        end_date = Time.new(now.year, now.month, now.day, now.hour, 59, 59)
        
        {
          startTime: start_date.strftime('%Y-%m-%d %H:%M:%S'),
          endTime: end_date.strftime('%Y-%m-%d %H:%M:%S')
        }
      end
    end

    def get_usage(path, params = {}, process_quota: false)
      uri = URI("#{@base_url}#{path}")
      uri.query = URI.encode_www_form(params) unless params.empty?

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE

      request = Net::HTTP::Get.new(uri)
      request['Authorization'] = @api_key
      request['Accept-Language'] = 'en-US,en'
      request['Content-Type'] = 'application/json'

      response = http.request(request)

      case response.code.to_i
      when 200
        data = JSON.parse(response.body)
        result = data['data'] || data
        
        if process_quota && result['limits']
          result = process_quota_limits(result)
        end
        
        result
      when 401
        raise Error, "Unauthorized: Invalid API key"
      when 400
        raise Error, "Bad Request: #{response.body}"
      else
        raise Error, "HTTP #{response.code}: #{response.body}"
      end
    end

    def process_quota_limits(data)
      data['limits'] = data['limits'].map do |item|
        case item['type']
        when 'TOKENS_LIMIT'
          {
            'type' => 'Token usage(5 Hour)',
            'percentage' => item['percentage']
          }
        when 'TIME_LIMIT'
          {
            'type' => 'MCP usage(1 Month)',
            'percentage' => item['percentage'],
            'currentUsage' => item['currentValue'],
            'total' => item['usage'],
            'usageDetails' => item['usageDetails']
          }
        else
          item
        end
      end
      data
    end

    def transform_model_usage(data)
      x_time = data['x_time'] || []
      model_call_count = data['modelCallCount'] || []
      tokens_usage = data['tokensUsage'] || []
      total_usage = data['totalUsage'] || {}

      result = x_time.zip(model_call_count, tokens_usage).map do |time, calls, tokens|
        {
          'time' => time,
          'calls' => calls || 0,
          'tokens' => tokens || 0
        }
      end

      # Append totals row
      result << {
        'time' => 'TOTAL',
        'calls' => total_usage['totalModelCallCount'] || 0,
        'tokens' => total_usage['totalTokensUsage'] || 0
      }

      result
    end

    def transform_tool_usage(data)
      x_time = data['x_time'] || []
      network_search_count = data['networkSearchCount'] || []
      web_read_mcp_count = data['webReadMcpCount'] || []
      total_usage = data['totalUsage'] || {}

      result = x_time.zip(network_search_count, web_read_mcp_count).map do |time, search, web_read|
        {
          'time' => time,
          'networkSearch' => search || 0,
          'webRead' => web_read || 0
        }
      end

      # Append totals row
      result << {
        'time' => 'TOTAL',
        'networkSearch' => total_usage['totalNetworkSearchCount'] || 0,
        'webRead' => total_usage['totalWebReadMcpCount'] || 0
      }

      result
    end
  end
end
