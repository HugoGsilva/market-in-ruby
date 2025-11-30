# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# =============================================================================
# GENRES
# =============================================================================
puts "Creating genres..."

genres = {
  "RPG" => "Role-playing games with character development and story progression",
  "FPS" => "First-person shooter games with fast-paced action",
  "Platformer" => "Side-scrolling or 3D platforming adventure games",
  "Puzzle" => "Brain-teasing puzzle and logic games",
  "Adventure" => "Story-driven exploration and adventure games",
  "Roguelike" => "Procedurally generated dungeons with permadeath mechanics",
  "Simulation" => "Realistic simulation and management games",
  "Strategy" => "Turn-based or real-time strategy games"
}

created_genres = {}
genres.each do |name, description|
  genre = Genre.find_or_create_by!(name: name) do |g|
    g.description = description
  end
  created_genres[name] = genre
  puts "  ✓ Genre: #{name}"
end

# =============================================================================
# USERS
# =============================================================================
puts "\nCreating users..."

# Admin user
admin = User.find_or_create_by!(email: "admin@indiegamestore.com") do |u|
  u.name = "Admin User"
  u.password = "password123"
  u.role = :admin
end
puts "  ✓ Admin: #{admin.email} (password: password123)"

# Developer users
developer1 = User.find_or_create_by!(email: "dev@indiegamestore.com") do |u|
  u.name = "Indie Dev Studio"
  u.password = "password123"
  u.role = :developer
end
puts "  ✓ Developer: #{developer1.email} (password: password123)"

developer2 = User.find_or_create_by!(email: "pixelmaster@indiegamestore.com") do |u|
  u.name = "PixelMaster Games"
  u.password = "password123"
  u.role = :developer
end
puts "  ✓ Developer: #{developer2.email} (password: password123)"

developer3 = User.find_or_create_by!(email: "retrostudio@indiegamestore.com") do |u|
  u.name = "Retro Studio"
  u.password = "password123"
  u.role = :developer
end
puts "  ✓ Developer: #{developer3.email} (password: password123)"

# Gamer users
gamer1 = User.find_or_create_by!(email: "gamer@indiegamestore.com") do |u|
  u.name = "Pro Gamer"
  u.password = "password123"
  u.role = :gamer
end
puts "  ✓ Gamer: #{gamer1.email} (password: password123)"

gamer2 = User.find_or_create_by!(email: "casual@indiegamestore.com") do |u|
  u.name = "Casual Player"
  u.password = "password123"
  u.role = :gamer
end
puts "  ✓ Gamer: #{gamer2.email} (password: password123)"

gamer3 = User.find_or_create_by!(email: "retrolover@indiegamestore.com") do |u|
  u.name = "Retro Lover"
  u.password = "password123"
  u.role = :gamer
end
puts "  ✓ Gamer: #{gamer3.email} (password: password123)"

# =============================================================================
# GAMES
# =============================================================================
puts "\nCreating games..."

games_data = [
  # Developer 1 games (3 published, 1 unpublished)
  {
    developer: developer1,
    title: "Dungeon Quest",
    description: "An epic roguelike adventure through procedurally generated dungeons. Face challenging enemies, discover rare loot, and uncover the secrets of the ancient dungeon.",
    price_cents: 1499,
    currency: "USD",
    genre: "Roguelike",
    download_url: "https://downloads.indiegamestore.com/dungeon-quest-v1.2.3.zip",
    published: true
  },
  {
    developer: developer1,
    title: "Space Explorer",
    description: "Navigate through the cosmos in this relaxing space exploration game. Discover new planets, collect resources, and build your own space station.",
    price_cents: 999,
    currency: "USD",
    genre: "Adventure",
    download_url: "https://downloads.indiegamestore.com/space-explorer-v2.0.1.zip",
    published: true
  },
  {
    developer: developer1,
    title: "Puzzle Kingdom",
    description: "A charming puzzle game with over 200 hand-crafted levels. Match, swap, and solve your way through a magical kingdom.",
    price_cents: 499,
    currency: "USD",
    genre: "Puzzle",
    download_url: "https://downloads.indiegamestore.com/puzzle-kingdom-v1.5.0.zip",
    published: true
  },
  {
    developer: developer1,
    title: "Secret Project X",
    description: "An upcoming title from Indie Dev Studio. Stay tuned for more information!",
    price_cents: 2499,
    currency: "USD",
    genre: "RPG",
    download_url: "https://downloads.indiegamestore.com/secret-project-x-alpha.zip",
    published: false
  },

  # Developer 2 games (PixelMaster)
  {
    developer: developer2,
    title: "Pixel Runner",
    description: "A fast-paced endless runner with gorgeous pixel art. Dodge obstacles, collect coins, and unlock new characters in this addictive game.",
    price_cents: 299,
    currency: "USD",
    genre: "Platformer",
    download_url: "https://downloads.indiegamestore.com/pixel-runner-v3.1.0.zip",
    published: true
  },
  {
    developer: developer2,
    title: "Neon Blaster",
    description: "An intense top-down shooter with retro neon aesthetics. Blast through waves of enemies in this arcade-style action game.",
    price_cents: 799,
    currency: "USD",
    genre: "FPS",
    download_url: "https://downloads.indiegamestore.com/neon-blaster-v1.8.2.zip",
    published: true
  },
  {
    developer: developer2,
    title: "Farm Tycoon",
    description: "Build your dream farm from scratch! Plant crops, raise animals, and expand your agricultural empire in this relaxing simulation game.",
    price_cents: 1299,
    currency: "USD",
    genre: "Simulation",
    download_url: "https://downloads.indiegamestore.com/farm-tycoon-v2.3.1.zip",
    published: true
  },

  # Developer 3 games (Retro Studio) - with different currencies
  {
    developer: developer3,
    title: "Castle Defense",
    description: "Protect your kingdom from invading hordes in this strategic tower defense game. Build towers, upgrade defenses, and command your troops.",
    price_cents: 1099,
    currency: "EUR",
    genre: "Strategy",
    download_url: "https://downloads.indiegamestore.com/castle-defense-v1.4.0.zip",
    published: true
  },
  {
    developer: developer3,
    title: "Legends of Aria",
    description: "An epic RPG adventure set in a fantasy world. Create your hero, embark on quests, and save the realm from darkness.",
    price_cents: 2499,
    currency: "EUR",
    genre: "RPG",
    download_url: "https://downloads.indiegamestore.com/legends-of-aria-v1.0.5.zip",
    published: true
  },
  {
    developer: developer3,
    title: "Super Jump Bros",
    description: "A love letter to classic platformers. Run, jump, and bounce through colorful worlds filled with secrets and challenges.",
    price_cents: 1999,
    currency: "BRL",
    genre: "Platformer",
    download_url: "https://downloads.indiegamestore.com/super-jump-bros-v1.2.0.zip",
    published: true
  }
]

created_games = {}
games_data.each do |game_data|
  game = Game.find_or_create_by!(title: game_data[:title]) do |g|
    g.developer = game_data[:developer]
    g.description = game_data[:description]
    g.price = Money.new(game_data[:price_cents], game_data[:currency])
    g.genre = created_genres[game_data[:genre]]
    g.download_url = game_data[:download_url]
    g.published = game_data[:published]
  end
  created_games[game_data[:title]] = game
  status = game.published ? "published" : "unpublished"
  puts "  ✓ Game: #{game.title} (#{game.price.format}) - #{status}"
end

# =============================================================================
# LIBRARY ENTRIES (Purchases)
# =============================================================================
puts "\nCreating library entries (purchases)..."

purchases = [
  # Gamer 1 purchases
  { user: gamer1, game: "Dungeon Quest" },
  { user: gamer1, game: "Space Explorer" },
  { user: gamer1, game: "Neon Blaster" },
  { user: gamer1, game: "Legends of Aria" },

  # Gamer 2 purchases
  { user: gamer2, game: "Puzzle Kingdom" },
  { user: gamer2, game: "Pixel Runner" },
  { user: gamer2, game: "Farm Tycoon" },

  # Gamer 3 purchases
  { user: gamer3, game: "Super Jump Bros" },
  { user: gamer3, game: "Castle Defense" },
  { user: gamer3, game: "Dungeon Quest" },
  { user: gamer3, game: "Pixel Runner" }
]

purchases.each do |purchase|
  game = created_games[purchase[:game]]
  entry = LibraryEntry.find_or_create_by!(user: purchase[:user], game: game) do |le|
    le.price_paid = game.price
    le.purchased_at = rand(1..90).days.ago
  end
  puts "  ✓ #{purchase[:user].name} purchased #{game.title}"
end

# =============================================================================
# REVIEWS
# =============================================================================
puts "\nCreating reviews..."

reviews_data = [
  # Gamer 1 reviews
  {
    user: gamer1,
    game: "Dungeon Quest",
    rating: 5,
    content: "Absolutely fantastic roguelike! The procedural generation keeps every run fresh and exciting. I've put over 100 hours into this game and still discovering new things."
  },
  {
    user: gamer1,
    game: "Space Explorer",
    rating: 4,
    content: "Very relaxing game with beautiful visuals. Great for unwinding after work. Only giving 4 stars because I wish there was more late-game content."
  },
  {
    user: gamer1,
    game: "Neon Blaster",
    rating: 5,
    content: "Pure arcade goodness! The neon aesthetic is gorgeous and the gameplay is incredibly tight. Perfect for quick gaming sessions."
  },

  # Gamer 2 reviews
  {
    user: gamer2,
    game: "Puzzle Kingdom",
    rating: 5,
    content: "Such a charming puzzle game! The difficulty curve is perfect and the art style is adorable. Highly recommended for puzzle fans."
  },
  {
    user: gamer2,
    game: "Pixel Runner",
    rating: 4,
    content: "Fun and addictive! Great pixel art and smooth controls. Would love to see more character skins added."
  },
  {
    user: gamer2,
    game: "Farm Tycoon",
    rating: 3,
    content: "Decent farming sim but nothing revolutionary. It's fun for a while but lacks depth compared to other games in the genre."
  },

  # Gamer 3 reviews
  {
    user: gamer3,
    game: "Super Jump Bros",
    rating: 5,
    content: "This brings back so many memories! A perfect homage to classic platformers with modern polish. Every level is expertly designed."
  },
  {
    user: gamer3,
    game: "Castle Defense",
    rating: 4,
    content: "Solid tower defense game with good variety of towers and enemies. The strategic depth keeps it interesting."
  },
  {
    user: gamer3,
    game: "Dungeon Quest",
    rating: 5,
    content: "One of the best roguelikes I've played! The risk-reward system is perfectly balanced. Can't stop playing!"
  }
]

reviews_data.each do |review_data|
  game = created_games[review_data[:game]]
  review = Review.find_or_create_by!(user: review_data[:user], game: game) do |r|
    r.rating = review_data[:rating]
    r.content = review_data[:content]
  end
  puts "  ✓ #{review_data[:user].name} reviewed #{game.title} (#{review.rating}/5 stars)"
end

# =============================================================================
# SUMMARY
# =============================================================================
puts "\n" + "=" * 60
puts "🎮 SEED DATA SUMMARY"
puts "=" * 60
puts "Genres:         #{Genre.count}"
puts "Users:          #{User.count} (#{User.where(role: :admin).count} admin, #{User.where(role: :developer).count} developers, #{User.where(role: :gamer).count} gamers)"
puts "Games:          #{Game.count} (#{Game.published.count} published, #{Game.unpublished.count} unpublished)"
puts "Library Entries: #{LibraryEntry.count}"
puts "Reviews:        #{Review.count}"
puts "=" * 60
puts "\n📧 Login credentials:"
puts "  Admin:     admin@indiegamestore.com / password123"
puts "  Developer: dev@indiegamestore.com / password123"
puts "  Gamer:     gamer@indiegamestore.com / password123"
puts "\n✅ Database seeded successfully!"
