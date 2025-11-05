class NotificationsController < ApplicationController
  # protect_from_forgery with: :null_session

  # 📤 Crear una nueva notificación
  def create
    sender = User.find_by(id: params[:sender_id])
    receiver = User.find_by(id: params[:receiver_id])

    if sender.nil? || receiver.nil?
      render json: { error: "Usuario o administrador no encontrado" }, status: :not_found
      return
    end

    notification = Notification.create!(
      sender: sender,
      receiver: receiver,
      subject: params[:subject],
      message: params[:message],
      read: false,
      status: nil
    )

    ActionCable.server.broadcast("notifications_#{receiver.id}", {
      id: notification.id,
      subject: notification.subject,
      message: notification.message,
      sender: sender.name,
      sent_at: notification.created_at.strftime("%Y-%m-%d %H:%M:%S"),
      created_at: notification.created_at, # ← Agregar esto
      read: notification.read,
      status: notification.status
    })

    render json: { status: "ok", notification: notification.as_json(only: [:id, :subject, :message, :read, :status, :created_at]) }
  end

  # 📥 Listar notificaciones de un usuario/admin
  def index
    receiver = User.find_by(id: params[:receiver_id])
    if receiver.nil?
      render json: { error: "Administrador no encontrado" }, status: :not_found
      return
    end

    notifications = receiver.received_notifications
                          .joins(:sender)  # ← INNER JOIN con la tabla users
                          .select('notifications.*, users.name as sender_name')  # ← Incluir nombre del sender
                          .order(created_at: :desc)
    
    render json: notifications.as_json(
      only: [:id, :sender_id, :receiver_id, :subject, :message, :read, :status, :created_at, :updated_at, :sender_name],
      methods: [:sender_name]  # ← Incluir el campo calculado
    )
  end

  # ✅ Marcar como leída (mantener para compatibilidad)
  def mark_as_read
    byebug
    notification = Notification.find_by(id: params[:id])

    if notification.nil?
      render json: { error: "Notificación no encontrada" }, status: :not_found
      return
    end

    notification.update(read: true)
    render json: { status: "ok", notification: notification }
  end

  # 🟢 Nuevo método para aceptar notificación
  def accept
    notification = Notification.find_by(id: params[:id])

    if notification.nil?
      render json: { error: "Notificación no encontrada" }, status: :not_found
      return
    end

    notification.update(
      read: true,
      status: true  # true = aceptada
    )
    
    render json: { status: "ok", notification: notification }
  end

  # 🔴 Nuevo método para rechazar notificación
  def reject
    notification = Notification.find_by(id: params[:id])

    if notification.nil?
      render json: { error: "Notificación no encontrada" }, status: :not_found
      return
    end

    notification.update(
      read: true,
      status: false  # false = rechazada
    )
    
    render json: { status: "ok", notification: notification }
  end

  def unread
    receiver = User.find_by(id: params[:receiver_id])
    if receiver.nil?
      render json: { error: "Administrador no encontrado" }, status: :not_found
      return
    end

    count = receiver.received_notifications.where(read: false).count
    render json: { unread_count: count }
  end
end