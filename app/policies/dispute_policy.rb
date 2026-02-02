class DisputePolicy < ApplicationPolicy
  def show?
    user.present?
  end

  def index?
    user.present?
  end

  def transition?
    user.admin? || user.reviewer?
  end
end