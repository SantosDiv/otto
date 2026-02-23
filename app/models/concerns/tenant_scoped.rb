module TenantScoped
  extend ActiveSupport::Concern

  included do
    belongs_to :psychologist, strict_loading: true

    default_scope do
      if Current.psychologist
        where(psychologist_id: Current.psychologist.id)
      else
        none
      end
    end

    before_validation :assign_current_psychologist, on: :create
    validates :psychologist, presence: true
  end

  private

  def assign_current_psychologist
    self.psychologist ||= Current.psychologist
  end
end
