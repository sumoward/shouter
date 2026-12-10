module ShoutsHelper
  def shouterize(text)
    parts = text.to_s.split(/(#{TextShout::HASHTAG_PATTERN})/)
    safe_join(parts.map do |part|
      if TextShout::HASHTAG_PATTERN.match?(part)
        link_to(part, hashtag_path(part.delete_prefix("#")))
      else
        part
      end
    end)
  end
end
