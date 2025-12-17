class ReleaseNoteExample < ApplicationRecord
  KINDS = %w[dev customer].freeze

  validates :title, :content, :kind, presence: true
  validates :kind, inclusion: { in: KINDS }
end
