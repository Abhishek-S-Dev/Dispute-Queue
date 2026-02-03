# frozen_string_literal: true

class EvidencePolicy < ApplicationPolicy
  def create?
    return false if user.read_only?
    user.admin? || user.reviewer?
  end

  def destroy?
    create?
  end
end
