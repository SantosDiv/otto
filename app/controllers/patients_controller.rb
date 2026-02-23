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
    params.require(:patient).permit(:name, :email, :phone, :cpf, :session_price_cents, :notes, :consent_given)
  end
end
