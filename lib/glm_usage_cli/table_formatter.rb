# frozen_string_literal: true

module GlmUsageCli
  module TableFormatter
    # Format an array of hashes as a Markdown table
    def self.format(data)
      return '' if data.nil? || data.empty?

      # Handle nested structure for quota data
      rows = normalize_data(data)

      return '' if rows.empty?

      # Get unified keys across all rows
      keys = unified_keys(rows)

      # Extract and transform headers
      headers = keys.map { |k| humanize_header(k) }

      # Calculate column widths
      widths = calculate_widths(keys, headers, rows)

      # Build the table
      build_table(keys, headers, rows, widths)
    end

    private

    def self.normalize_data(data)
      case data
      when Hash
        # If it's a hash with 'limits' key, extract limits array
        if data['limits']
          # Normalize quota limits to consistent columns
          data['limits'].map { |item| normalize_quota_item(item) }
        else
          [data]
        end
      when Array
        data
      else
        [data]
      end
    end

    def self.normalize_quota_item(item)
      # Transform quota items to have consistent columns: Type, Usage, Total, Percentage
      {
        'type' => item['type'] || item['Type'] || 'Unknown',
        'currentUsage' => item['currentUsage'] || item['currentValue'] || 0,
        'total' => item['total'] || item['usage'] || 0,
        'percentage' => item['percentage'] || 0
      }
    end

    def self.unified_keys(rows)
      # Collect all unique keys preserving order from first row
      keys = rows.first.keys.dup
      rows.each do |row|
        row.keys.each do |key|
          keys << key unless keys.include?(key)
        end
      end
      keys
    end

    def self.humanize_header(key)
      # Transform camelCase and snake_case to Title Case with spaces
      # e.g., 'networkSearch' -> 'Network Search', 'web_read' -> 'Web Read'
      key.to_s
         .gsub(/([A-Z])/, ' \1')
         .gsub(/_/, ' ')
         .split
         .map(&:capitalize)
         .join(' ')
    end

    def self.calculate_widths(keys, headers, rows)
      widths = headers.map(&:length)

      rows.each_with_index do |row, row_idx|
        keys.each_with_index do |key, key_idx|
          value = row[key]
          formatted = format_value(value)
          widths[key_idx] = [widths[key_idx], formatted.length].max
        end
      end

      widths
    end

    def self.format_value(value)
      case value
      when Hash
        # For nested structures like usageDetails, show summary
        value.inspect
      when Array
        value.inspect
      when Float
        # Format percentages nicely
        value % 1 == 0 ? value.to_i.to_s : sprintf('%.2f', value)
      when nil
        '0'
      else
        value.to_s
      end
    end

    def self.build_table(keys, headers, rows, widths)
      lines = []

      # Header row
      lines << build_row(headers, widths)

      # Separator row
      lines << build_separator(widths)

      # Data rows
      rows.each do |row|
        values = keys.map { |k| format_value(row[k]) }
        lines << build_row(values, widths)
      end

      lines.join("\n")
    end

    def self.build_row(values, widths)
      cells = values.zip(widths).map do |value, width|
        " #{value.to_s.ljust(width || 0)} "
      end
      "|#{cells.join('|')}|"
    end

    def self.build_separator(widths)
      cells = widths.map do |width|
        '-' * ((width || 0) + 2)
      end
      "|#{cells.join('|')}|"
    end
  end
end
