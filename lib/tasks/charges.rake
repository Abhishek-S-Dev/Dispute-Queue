# frozen_string_literal: true

namespace :charges do
  desc "Create sample charges (required for webhook ingestion; run before posting dispute webhooks)"
  task seed: :environment do
    samples = [
      { external_id: "ch_001", amount_cents: 10_000, currency: "USD" },
      { external_id: "ch_002", amount_cents: 25_500, currency: "USD" },
      { external_id: "ch_003", amount_cents: 5_000, currency: "USD" }
    ]

    samples.each do |attrs|
      charge = Charge.find_or_initialize_by(external_id: attrs[:external_id])
      charge.assign_attributes(amount_cents: attrs[:amount_cents], currency: attrs[:currency])
      if charge.save
        puts "Created or updated charge: #{attrs[:external_id]}"
      else
        puts "Failed: #{attrs[:external_id]} - #{charge.errors.full_messages.join(', ')}"
      end
    end
  end
end
