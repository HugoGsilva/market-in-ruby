# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# =============================================================================
# GENRES
# =============================================================================
puts "Creating genres..."

genres = {
  "RPG" => "Jogos de interpretação de papéis com desenvolvimento de personagem e progressão de história",
  "FPS" => "Jogos de tiro em primeira pessoa com ação rápida",
  "Platformer" => "Jogos de aventura em plataforma 2D ou 3D",
  "Puzzle" => "Jogos de quebra-cabeça e lógica para desafiar a mente",
  "Adventure" => "Jogos de exploração e aventura focados na história",
  "Roguelike" => "Masmorras geradas proceduralmente com mecânicas de morte permanente",
  "Simulation" => "Jogos de simulação e gerenciamento realistas",
  "Strategy" => "Jogos de estratégia em tempo real ou por turnos"
}

created_genres = {}
genres.each do |name, description|
  genre = Genre.find_or_create_by!(name: name) do |g|
    g.description = description
  end
  created_genres[name] = genre
  puts "  ✓ Gênero: #{name}"
end

# =============================================================================
# USERS
# =============================================================================
puts "\nCriando usuários..."

# Admin user
admin = User.find_or_create_by!(email: "admin@indiegamestore.com") do |u|
  u.name = "Administrador"
  u.password = "password123"
  u.role = :admin
end
puts "  ✓ Admin: #{admin.email} (senha: password123)"

# Developer users
developer1 = User.find_or_create_by!(email: "dev@indiegamestore.com") do |u|
  u.name = "Estúdio Capivara"
  u.password = "password123"
  u.role = :developer
end
puts "  ✓ Desenvolvedor: #{developer1.email} (senha: password123)"

developer2 = User.find_or_create_by!(email: "pixelmaster@indiegamestore.com") do |u|
  u.name = "PixelMaster Games"
  u.password = "password123"
  u.role = :developer
end
puts "  ✓ Desenvolvedor: #{developer2.email} (senha: password123)"

developer3 = User.find_or_create_by!(email: "retrostudio@indiegamestore.com") do |u|
  u.name = "Retro Studio Brasil"
  u.password = "password123"
  u.role = :developer
end
puts "  ✓ Desenvolvedor: #{developer3.email} (senha: password123)"

# Gamer users
gamer1 = User.find_or_create_by!(email: "gamer@indiegamestore.com") do |u|
  u.name = "Pro Gamer BR"
  u.password = "password123"
  u.role = :gamer
end
puts "  ✓ Gamer: #{gamer1.email} (senha: password123)"

gamer2 = User.find_or_create_by!(email: "casual@indiegamestore.com") do |u|
  u.name = "Jogador Casual"
  u.password = "password123"
  u.role = :gamer
end
puts "  ✓ Gamer: #{gamer2.email} (senha: password123)"

gamer3 = User.find_or_create_by!(email: "retrolover@indiegamestore.com") do |u|
  u.name = "Amante Retrô"
  u.password = "password123"
  u.role = :gamer
end
puts "  ✓ Gamer: #{gamer3.email} (senha: password123)"

# =============================================================================
# GAMES
# =============================================================================
puts "\nCriando jogos..."

games_data = [
  # Developer 1 games (3 published, 1 unpublished)
  {
    developer: developer1,
    title: "Cangaceiro Quest",
    description: "Uma aventura roguelike épica pelo sertão nordestino. Enfrente inimigos desafiadores do folclore brasileiro, descubra tesouros raros e desvende os segredos do cangaço.",
    price_cents: 1499,
    currency: "BRL",
    genre: "Roguelike",
    download_url: "https://downloads.indiegamestore.com/cangaceiro-quest-v1.2.3.zip",
    published: true
  },
  {
    developer: developer1,
    title: "Explorador Espacial Tupiniquim",
    description: "Navegue pelo cosmos nesta relaxante exploração espacial. Descubra novos planetas, colete recursos e construa sua própria estação espacial com tecnologia nacional.",
    price_cents: 999,
    currency: "BRL",
    genre: "Adventure",
    download_url: "https://downloads.indiegamestore.com/space-explorer-v2.0.1.zip",
    published: true
  },
  {
    developer: developer1,
    title: "Reino dos Enigmas",
    description: "Um jogo de quebra-cabeça encantador com mais de 200 níveis feitos à mão. Combine, troque e resolva seu caminho através de um reino mágico inspirado na Amazônia.",
    price_cents: 499,
    currency: "BRL",
    genre: "Puzzle",
    download_url: "https://downloads.indiegamestore.com/puzzle-kingdom-v1.5.0.zip",
    published: true
  },
  {
    developer: developer1,
    title: "Projeto Secreto X",
    description: "Um título futuro do Estúdio Capivara. Fique ligado para mais informações!",
    price_cents: 2499,
    currency: "BRL",
    genre: "RPG",
    download_url: "https://downloads.indiegamestore.com/secret-project-x-alpha.zip",
    published: false
  },

  # Developer 2 games (PixelMaster)
  {
    developer: developer2,
    title: "Corredor de Pixel",
    description: "Um corredor infinito acelerado com linda pixel art. Desvie de obstáculos, colete moedas e desbloqueie novos personagens neste jogo viciante.",
    price_cents: 299,
    currency: "USD",
    genre: "Platformer",
    download_url: "https://downloads.indiegamestore.com/pixel-runner-v3.1.0.zip",
    published: true
  },
  {
    developer: developer2,
    title: "Detonador Neon",
    description: "Um jogo de tiro intenso com estética neon retrô. Exploda ondas de inimigos neste jogo de ação estilo arcade.",
    price_cents: 799,
    currency: "USD",
    genre: "FPS",
    download_url: "https://downloads.indiegamestore.com/neon-blaster-v1.8.2.zip",
    published: true
  },
  {
    developer: developer2,
    title: "Fazenda Tycoon",
    description: "Construa a fazenda dos seus sonhos do zero! Plante colheitas, crie animais e expanda seu império agrícola neste relaxante jogo de simulação.",
    price_cents: 1299,
    currency: "USD",
    genre: "Simulation",
    download_url: "https://downloads.indiegamestore.com/farm-tycoon-v2.3.1.zip",
    published: true
  },

  # Developer 3 games (Retro Studio) - with different currencies
  {
    developer: developer3,
    title: "Defesa do Castelo",
    description: "Proteja seu reino de hordas invasoras neste jogo estratégico de defesa de torre. Construa torres, melhore defesas e comande suas tropas.",
    price_cents: 1099,
    currency: "EUR",
    genre: "Strategy",
    download_url: "https://downloads.indiegamestore.com/castle-defense-v1.4.0.zip",
    published: true
  },
  {
    developer: developer3,
    title: "Lendas de Aria",
    description: "Uma aventura épica de RPG ambientada em um mundo de fantasia. Crie seu herói, embarque em missões e salve o reino da escuridão.",
    price_cents: 2499,
    currency: "EUR",
    genre: "RPG",
    download_url: "https://downloads.indiegamestore.com/legends-of-aria-v1.0.5.zip",
    published: true
  },
  {
    developer: developer3,
    title: "Super Pulo Bros",
    description: "Uma carta de amor aos jogos de plataforma clássicos. Corra, pule e quique através de mundos coloridos cheios de segredos e desafios.",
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
  status = game.published ? "publicado" : "não publicado"
  puts "  ✓ Jogo: #{game.title} (#{game.price.format}) - #{status}"
end

# =============================================================================
# LIBRARY ENTRIES (Purchases)
# =============================================================================
puts "\nCriando entradas na biblioteca (compras)..."

purchases = [
  # Gamer 1 purchases
  { user: gamer1, game: "Cangaceiro Quest" },
  { user: gamer1, game: "Explorador Espacial Tupiniquim" },
  { user: gamer1, game: "Detonador Neon" },
  { user: gamer1, game: "Lendas de Aria" },

  # Gamer 2 purchases
  { user: gamer2, game: "Reino dos Enigmas" },
  { user: gamer2, game: "Corredor de Pixel" },
  { user: gamer2, game: "Fazenda Tycoon" },

  # Gamer 3 purchases
  { user: gamer3, game: "Super Pulo Bros" },
  { user: gamer3, game: "Defesa do Castelo" },
  { user: gamer3, game: "Cangaceiro Quest" },
  { user: gamer3, game: "Corredor de Pixel" }
]

purchases.each do |purchase|
  game = created_games[purchase[:game]]
  entry = LibraryEntry.find_or_create_by!(user: purchase[:user], game: game) do |le|
    le.price_paid = game.price
    le.purchased_at = rand(1..90).days.ago
  end
  puts "  ✓ #{purchase[:user].name} comprou #{game.title}"
end

# =============================================================================
# REVIEWS
# =============================================================================
puts "\nCriando avaliações..."

reviews_data = [
  # Gamer 1 reviews
  {
    user: gamer1,
    game: "Cangaceiro Quest",
    rating: 5,
    content: "Roguelike absolutamente fantástico! A geração procedural mantém cada partida nova e emocionante. Já joguei mais de 100 horas e ainda estou descobrindo coisas novas sobre o cangaço."
  },
  {
    user: gamer1,
    game: "Explorador Espacial Tupiniquim",
    rating: 4,
    content: "Jogo muito relaxante com visuais lindos. Ótimo para descontrair depois do trabalho. Só dou 4 estrelas porque queria mais conteúdo no final do jogo."
  },
  {
    user: gamer1,
    game: "Detonador Neon",
    rating: 5,
    content: "Pura diversão arcade! A estética neon é linda e a jogabilidade é incrivelmente precisa. Perfeito para sessões rápidas de jogo."
  },

  # Gamer 2 reviews
  {
    user: gamer2,
    game: "Reino dos Enigmas",
    rating: 5,
    content: "Um jogo de quebra-cabeça tão encantador! A curva de dificuldade é perfeita e o estilo artístico é adorável. Altamente recomendado para fãs de quebra-cabeças."
  },
  {
    user: gamer2,
    game: "Corredor de Pixel",
    rating: 4,
    content: "Divertido e viciante! Ótima pixel art e controles suaves. Adoraria ver mais skins de personagens adicionadas."
  },
  {
    user: gamer2,
    game: "Fazenda Tycoon",
    rating: 3,
    content: "Simulador de fazenda decente, mas nada revolucionário. É divertido por um tempo, mas falta profundidade em comparação com outros jogos do gênero."
  },

  # Gamer 3 reviews
  {
    user: gamer3,
    game: "Super Pulo Bros",
    rating: 5,
    content: "Isso traz tantas memórias! Uma homenagem perfeita aos jogos de plataforma clássicos com polimento moderno. Cada nível é habilmente projetado."
  },
  {
    user: gamer3,
    game: "Defesa do Castelo",
    rating: 4,
    content: "Jogo de defesa de torre sólido com boa variedade de torres e inimigos. A profundidade estratégica mantém o interesse."
  },
  {
    user: gamer3,
    game: "Cangaceiro Quest",
    rating: 5,
    content: "Um dos melhores roguelikes que já joguei! O sistema de risco e recompensa é perfeitamente equilibrado. Não consigo parar de jogar!"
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
