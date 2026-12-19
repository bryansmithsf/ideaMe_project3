class User < ApplicationRecord
  DEFAULT_AVATAR = "placeholder.jpg".freeze
  # Older records stored the Sprockets-era path to the default avatar.
  LEGACY_DEFAULT_AVATARS = [ "/assets/placeholder.jpg" ].freeze

  has_secure_password
  has_many :ideas, dependent: :destroy
  validates :email, presence: true, uniqueness: true, length: { minimum: 6 }
  validates_format_of :email, with: /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i
  validates :first_name, :last_name, presence: true
  validates :password, presence: true, on: :create
  validates :password, length: { minimum: 6 }, allow_nil: true

  def self.confirm(params)
    user = User.find_by(email: params[:email])
    user.try(:authenticate, params[:password])
  end

  # The image to show for this user: their avatar URL if they gave one,
  # otherwise the bundled placeholder image.
  def avatar_image
    return DEFAULT_AVATAR if avatar.blank? || LEGACY_DEFAULT_AVATARS.include?(avatar)

    avatar
  end
end
