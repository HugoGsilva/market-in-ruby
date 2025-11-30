import { Gamepad2, Github, Heart } from 'lucide-react'
import { Link } from 'react-router-dom'

function Footer() {
  return (
    <footer className="bg-dark-900/80 backdrop-blur-lg border-t border-primary-500/10 mt-auto">
      <div className="container-custom py-8">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-8">
          {/* Brand */}
          <div className="col-span-1 md:col-span-2">
            <Link to="/" className="flex items-center space-x-2 mb-4">
              <Gamepad2 className="h-8 w-8 text-primary-400" />
              <span className="font-display font-bold text-xl bg-gradient-to-r from-primary-400 to-accent-400 bg-clip-text text-transparent">
                IndieGameStore
              </span>
            </Link>
            <p className="text-dark-400 text-sm">
              A melhor plataforma para descobrir e comprar jogos independentes. 
              Apoie desenvolvedores indie e encontre sua próxima aventura.
            </p>
          </div>

          {/* Quick Links */}
          <div>
            <h3 className="font-semibold text-white mb-4">Links Rápidos</h3>
            <ul className="space-y-2">
              <li>
                <Link to="/" className="text-dark-400 hover:text-primary-400 transition-colors text-sm">
                  Todos os Jogos
                </Link>
              </li>
              <li>
                <Link to="/library" className="text-dark-400 hover:text-primary-400 transition-colors text-sm">
                  Minha Biblioteca
                </Link>
              </li>
              <li>
                <Link to="/register" className="text-dark-400 hover:text-primary-400 transition-colors text-sm">
                  Criar Conta
                </Link>
              </li>
            </ul>
          </div>

          {/* For Developers */}
          <div>
            <h3 className="font-semibold text-white mb-4">Para Desenvolvedores</h3>
            <ul className="space-y-2">
              <li>
                <Link to="/developer" className="text-dark-400 hover:text-primary-400 transition-colors text-sm">
                  Painel do Desenvolvedor
                </Link>
              </li>
              <li>
                <Link to="/register" className="text-dark-400 hover:text-primary-400 transition-colors text-sm">
                  Publicar seu Jogo
                </Link>
              </li>
            </ul>
          </div>
        </div>

        {/* Bottom */}
        <div className="border-t border-primary-500/10 mt-8 pt-8 flex flex-col md:flex-row items-center justify-between">
          <p className="text-dark-500 text-sm flex items-center">
            Feito com <Heart className="h-4 w-4 text-primary-500 mx-1 animate-pulse" /> para WEBIII - TADS24 - IFPR
          </p>
          <div className="flex items-center space-x-4 mt-4 md:mt-0">
            <a 
              href="https://github.com/HugoGsilva" 
              target="_blank" 
              rel="noopener noreferrer"
              className="text-dark-400 hover:text-primary-400 transition-colors"
            >
              <Github className="h-5 w-5" />
            </a>
          </div>
        </div>
      </div>
    </footer>
  )
}

export default Footer
