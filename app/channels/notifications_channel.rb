# class NotificationsChannel < ApplicationCable::Channel
#   def subscribed
#     admin_id = params[:admin_id]
#     stream_from "notifications_#{admin_id}"
#     Rails.logger.info "✅ Subscribed to notifications_#{admin_id}"
#   end

#   def unsubscribed
#     # Any cleanup needed when channel is unsubscribed
#   end
# end

# app/channels/notifications_channel.rb
class NotificationsChannel < ApplicationCable::Channel
  def subscribed
    # Esperamos recibir params[:admin_id] al suscribir
    admin_id = params['admin_id']
    if admin_id.present?
      stream_from "notifications_#{admin_id}"
    else
      # opción: stream_from "notifications_public"
      reject
    end
  end

  def unsubscribed
    # limpiezas si hace falta
  end
end
