class AddSubjectToNotifications < ActiveRecord::Migration[8.1]
  def change
    add_column :notifications, :subject, :string
  end
end
