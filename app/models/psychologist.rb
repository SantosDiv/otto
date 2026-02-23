class Psychologist < ApplicationRecord
  has_many :patients, dependent: :destroy
  has_many :therapy_sessions, dependent: :destroy

  encrypts :google_calendar_access_token
  encrypts :google_calendar_refresh_token

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
