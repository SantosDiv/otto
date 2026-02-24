class PatientsController < ApplicationController
  before_action :authenticate_psychologist!
  before_action :set_patient, only: %i[ show edit update destroy erase_personal_data ]

  def index
    @patients = current_psychologist.patients.includes(:psychologist).strict_loading.order(created_at: :desc)
  end

  def show
  end

  def new
    @patient = current_psychologist.patients.new
  end

  def edit
  end

  def create
    @patient = current_psychologist.patients.new(patient_params)

    if @patient.save
      redirect_to @patient, notice: "Paciente criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @patient.update(patient_params)
      redirect_to @patient, notice: "Paciente atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @patient.destroy
    redirect_to patients_path, notice: "Paciente removido com sucesso."
  end

  def erase_personal_data
    result = Patients::EraseDataService.call(patient: @patient)

    if result.success?
      redirect_to @patient, notice: "Dados pessoais removidos conforme solicitação LGPD."
    else
      redirect_to @patient, alert: result.errors.join(", ")
    end
  end

  private

  def set_patient
    @patient = current_psychologist.patients.find(params[:id])
  end

  def patient_params
    permitted = params.require(:patient).permit(:name, :email, :phone, :cpf, :session_price, :session_price_cents, :notes, :consent_given)

    if permitted[:session_price].present?
      permitted[:session_price_cents] = parse_brl_to_cents(permitted[:session_price])
    elsif permitted[:session_price_cents].present?
      permitted[:session_price_cents] = permitted[:session_price_cents].to_i
    end

    permitted.except(:session_price)
  end

  def parse_brl_to_cents(value)
    normalized = value.to_s.strip.gsub(/[^\d,\.]/, "")
    return nil if normalized.blank?

    if normalized.include?(",") && normalized.include?(".")
      normalized = if normalized.rindex(",") > normalized.rindex(".")
        normalized.gsub(".", "").tr(",", ".")
      else
        normalized.delete(",")
      end
    elsif normalized.include?(",")
      normalized = normalized.tr(",", ".")
    end

    (BigDecimal(normalized) * 100).round(0).to_i
  rescue ArgumentError
    nil
  end
end
