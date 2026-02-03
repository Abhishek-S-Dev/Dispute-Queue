class DisputePolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present?
  end

  def transition?
    return false if user.read_only?

    user.admin? || user.reviewer?
  end

  def can_transition_to?(new_status)
    transition? && record.can_transition_to?(new_status)
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end

