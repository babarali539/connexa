class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :username, with: ->(u) { u.strip.downcase }

  validates :email_address,
    presence: true,
    uniqueness: { case_sensitive: false },
    format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email address" }
  validates :username,
    presence: true,
    uniqueness: { case_sensitive: false },
    length: { minimum: 3, maximum: 30 },
    format: {
      with: /\A[a-zA-Z][a-zA-Z0-9_]*\z/,
      message: "must start with a letter and can only contain letters, numbers, and underscores"
    }
  validates :display_name, length: { maximum: 50 }, allow_blank: true
  validates :bio, length: { maximum: 500 }, allow_blank: true
  validates :location, length: { maximum: 100 }, allow_blank: true
  validates :birthday, comparison: { less_than: -> { Date.current }, message: "must be in the past" }, allow_blank: true
  # Password validation (handled by has_secure_password, but we can add length)
  validates :password, length: { minimum: 8, maximum: 72 }, allow_nil: true # Allow nil for updates without password change

  def to_param
    username
  end

  def display_or_username
    display_name.presence || username
  end
end
