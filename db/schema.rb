# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_23_033000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "patients", force: :cascade do |t|
    t.boolean "consent_given", default: false, null: false
    t.datetime "consent_given_at"
    t.datetime "consent_revoked_at"
    t.string "cpf"
    t.datetime "created_at", null: false
    t.datetime "data_erased_at"
    t.string "email"
    t.string "name"
    t.text "notes"
    t.string "phone"
    t.bigint "psychologist_id", null: false
    t.integer "session_price_cents"
    t.datetime "updated_at", null: false
    t.index ["data_erased_at"], name: "index_patients_on_data_erased_at"
    t.index ["psychologist_id", "created_at"], name: "index_patients_on_psychologist_id_and_created_at"
    t.index ["psychologist_id"], name: "index_patients_on_psychologist_id"
  end

  create_table "psychologists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.text "google_calendar_access_token"
    t.boolean "google_calendar_connected", default: false, null: false
    t.string "google_calendar_id"
    t.text "google_calendar_refresh_token"
    t.datetime "google_calendar_token_expires_at"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_psychologists_on_email", unique: true
    t.index ["reset_password_token"], name: "index_psychologists_on_reset_password_token", unique: true
  end

  create_table "therapy_sessions", force: :cascade do |t|
    t.datetime "cancelled_at"
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.string "google_event_id"
    t.datetime "google_synced_at"
    t.text "notes"
    t.bigint "patient_id", null: false
    t.bigint "psychologist_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "updated_at", null: false
    t.index ["patient_id"], name: "index_therapy_sessions_on_patient_id"
    t.index ["psychologist_id", "google_event_id"], name: "index_therapy_sessions_on_psychologist_id_and_google_event_id", unique: true
    t.index ["psychologist_id", "starts_at"], name: "index_therapy_sessions_on_psychologist_id_and_starts_at"
    t.index ["psychologist_id"], name: "index_therapy_sessions_on_psychologist_id"
  end

  add_foreign_key "patients", "psychologists"
  add_foreign_key "therapy_sessions", "patients"
  add_foreign_key "therapy_sessions", "psychologists"
end
