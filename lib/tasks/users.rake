namespace :users do
  desc "Create local users for admin, reviewer, and read_only roles"
  task seed: :environment do
    users = [
      { email: "admin@example.com", role: :admin },
      { email: "reviewer@example.com", role: :reviewer },
      { email: "readonly@example.com", role: :read_only }
    ]

    users.each do |attrs|
      user = User.find_or_initialize_by(email: attrs[:email])
     user.assign_attributes(
        password: "password123",
        role: attrs[:role],
        password_confirmation: "password123",
        time_zone: "Asia/Kolkata"
      )

      if user.save
        puts "Created or updated #{attrs[:role]} user: #{attrs[:email]}"
      else
        puts "Failed to save #{attrs[:role]} user: #{attrs[:email]}"
        puts user.errors.full_messages
      end
    end
  end
end
