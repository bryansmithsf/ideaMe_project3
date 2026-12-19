class Idea < ApplicationRecord
  belongs_to :user
  acts_as_votable
  acts_as_commentable
  validates :idea, presence: true, length: { minimum: 15, maximum: 2000 }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
end
