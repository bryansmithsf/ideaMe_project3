module IdeasHelper
  # Share links for an idea. Replaces the unmaintained social-share-button gem
  # with plain links to each network's share URL (no external JavaScript).
  def share_links(idea)
    url = idea_url(idea)
    text = idea.idea.to_s.truncate(200)

    links = {
      "X" => [ "bi-twitter-x", "https://twitter.com/intent/tweet?#{{ url: url, text: text }.to_query}" ],
      "Facebook" => [ "bi-facebook", "https://www.facebook.com/sharer/sharer.php?#{{ u: url }.to_query}" ],
      "LinkedIn" => [ "bi-linkedin", "https://www.linkedin.com/sharing/share-offsite/?#{{ url: url }.to_query}" ]
    }

    tag.div(class: "share") do
      safe_join(links.map do |name, (icon, href)|
        link_to href, target: "_blank", rel: "noopener noreferrer", class: "share-link", title: "Share on #{name}",
                      aria: { label: "Share on #{name}" } do
          tag.i(class: "bi #{icon}")
        end
      end, " ")
    end
  end
end
