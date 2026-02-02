class Evidence < ApplicationRecord
  belongs_to :dispute

  validates :kind, presence: true
  serialize :metadata, JSON
end