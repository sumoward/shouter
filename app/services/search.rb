class Search
  attr_reader :q

  def initialize(query = nil, hashtag: false)
    @q = query.to_s.strip
    @hashtag = hashtag
  end

  def shouts
    return Shout.none if q.blank? || q.length > TextShout::MAX_LENGTH

    pattern = ActiveRecord::Base.sanitize_sql_like(q)
    texts = TextShout.where("body LIKE ? ESCAPE '\\'", "%#{pattern}%")
    ids = if @hashtag
      texts.filter_map do |text|
        text.id if text.body.scan(TextShout::HASHTAG_PATTERN).any? { |tag| tag.casecmp?(q) }
      end
    else
      texts.select(:id)
    end
    Shout.where(content_type: "TextShout", content_id: ids).includes(:user, :content)
  end
end
