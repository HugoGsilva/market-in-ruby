namespace :db do
  desc "Limpa todas as tabelas e roda o seed novamente (sem dropar o banco)"
  task refresh: :environment do
    puts "🔄 Iniciando refresh do banco de dados..."
    
    # Lista de tabelas para ignorar
    ignore_tables = %w[schema_migrations ar_internal_metadata]
    
    # Pega todas as tabelas
    tables = ActiveRecord::Base.connection.tables - ignore_tables
    
    # Desabilita verificação de chave estrangeira para truncar em qualquer ordem
    ActiveRecord::Base.connection.execute("SET session_replication_role = 'replica';")
    
    tables.each do |table|
      puts "   🧹 Limpando tabela: #{table}"
      ActiveRecord::Base.connection.execute("TRUNCATE TABLE #{table} RESTART IDENTITY CASCADE;")
    end
    
    # Reabilita verificação de chave estrangeira
    ActiveRecord::Base.connection.execute("SET session_replication_role = 'origin';")
    
    puts "🌱 Rodando seeds..."
    Rake::Task["db:seed"].invoke
    
    puts "✅ Banco de dados renovado com sucesso!"
  end
end
