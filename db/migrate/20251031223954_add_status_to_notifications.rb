class AddStatusToNotifications < ActiveRecord::Migration[8.1]
  def change
    add_column :notifications, :status, :boolean
  end
end
