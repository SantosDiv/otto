class GoogleCalendarsController < ApplicationController
  before_action :authenticate_psychologist!

  def show
  end

  def connect
    state = SecureRandom.hex(16)
    session[:google_oauth_state] = state
    authorization_url = oauth_client.authorization_url(state:)
    authorization_uri = URI.parse(authorization_url)

    unless authorization_uri.host == "accounts.google.com"
      return redirect_to appointments_path, alert: "Falha ao gerar URL de autenticação do Google Calendar."
    end

    redirect_to authorization_url, allow_other_host: true
  rescue URI::InvalidURIError
    redirect_to appointments_path, alert: "Falha ao gerar URL de autenticação do Google Calendar."
  end

  def callback
    if params[:state].blank? || session.delete(:google_oauth_state) != params[:state]
      return redirect_to appointments_path, alert: "Falha de validação do OAuth Google Calendar."
    end

    token_payload = oauth_client.exchange_code(code: params[:code])

    current_psychologist.update!(
      google_calendar_connected: true,
      google_calendar_access_token: token_payload["access_token"],
      google_calendar_refresh_token: token_payload["refresh_token"].presence || current_psychologist.google_calendar_refresh_token,
      google_calendar_token_expires_at: Time.current + token_payload.fetch("expires_in", 3600).to_i.seconds,
      google_calendar_id: current_psychologist.google_calendar_id.presence || "primary"
    )

    redirect_to appointments_path, notice: "Google Calendar conectado com sucesso."
  rescue StandardError => e
    redirect_to appointments_path, alert: "Falha ao conectar Google Calendar: #{e.message}"
  end

  def sync
    result = GoogleCalendar::SyncService.call(psychologist: current_psychologist)

    if result.success?
      redirect_to appointments_path, notice: "Sincronização concluída (importados: #{result.imported_count}, exportados: #{result.exported_count})."
    else
      redirect_to appointments_path, alert: result.errors.join(", ")
    end
  end

  def disconnect
    current_psychologist.update!(
      google_calendar_connected: false,
      google_calendar_access_token: nil,
      google_calendar_refresh_token: nil,
      google_calendar_token_expires_at: nil,
      google_calendar_id: nil
    )

    redirect_to appointments_path, notice: "Google Calendar desconectado."
  end

  private

  def oauth_client
    @oauth_client ||= GoogleCalendar::OauthClient.new
  end
end
