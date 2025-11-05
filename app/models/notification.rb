class Notification < ApplicationRecord
  belongs_to :sender, class_name: "User"
  belongs_to :receiver, class_name: "User"

  validates :subject, presence: true, length: { maximum: 255 }, on: :create
  validates :message, presence: true
  validates :receiver_id, presence: true
end
