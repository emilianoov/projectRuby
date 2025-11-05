class User < ApplicationRecord
  has_many :sent_notifications, class_name: "Notification", foreign_key: "sender_id"
  has_many :received_notifications, class_name: "Notification", foreign_key: "receiver_id"

  validates :name, presence: true
  validates :role, inclusion: { in: %w[user admin] }
end
