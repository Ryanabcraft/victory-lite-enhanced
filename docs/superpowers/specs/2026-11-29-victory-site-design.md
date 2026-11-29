# Site do victory-lite-enhanced — design curto

## Intenção
Site do projeto que **não fica velho**: ao abrir, busca os dados reais do repositório no GitHub e os mostra. Quem chega entende o que é, sabe instalar, encontra a documentação e vê quem contribui — em páginas separadas, com a estética de pôr do sol Vice City das referências enviadas.

## Objetivos
- Quatro páginas: `index.html` (início), `instalar.html`, `documentacao.html`, `contribuidores.html`.
- Dados ao vivo da API pública do GitHub: estrelas, último push, commits recentes, README (seções de instalação), lista de `docs/`, contribuidores.
- Atualização ao carregar e a cada 10 minutos; horário da última sincronização visível.
- Visual fiel às referências: gradientes roxo/rosa/laranja, silhuetas de palmeiras e skyline em SVG, monograma VI, tipografia condensada, cartões escuros com acento rosa neon.
- PT-BR, sem caminhos da máquina, sem citar outros repos ou pessoas, sem arquivos do jogo.

## Não-objetivos
- Copiar arte do GTA VI (copyright): o visual é recriado com CSS/SVG originais.
- Botão de download falso: o repo não tem releases; linkar para o GitHub e para o passo a passo do README.
- Backend, banco de dados, login, instalador ou auto-update.

## Abordagens consideradas
1. **Página única** — descartada: o usuário pediu janelas/páginas separadas e achou uma só feia.
2. **Página de download** — descartada: sem releases no GitHub, o botão apontaria para nada.
3. **Quatro páginas estáticas + API do GitHub no navegador** — escolhida: separa os assuntos e mantém os dados vivos sem servidor.
4. **App React/TanStack na Cloudflare** — descartada: exige conta/CLI e dependências para um site informativo simples.

## Decisões de implementação
- Arquivos em `docs/` do repo (GitHub Pages serve `/docs` da branch `main`, sem workflow).
- `index.html` + 3 páginas, CSS e JS compartilhados em `docs/assets/`.
- JavaScript puro, sem dependências; `fetch` direto em `api.github.com` (repo público, CORS liberado).
- Renderizador mínimo de Markdown para as seções do README e arquivos de `docs/` (títulos, listas, código, links, negrito).
- Se a API falhar: aviso explícito de falha, nunca dado antigo escondido como se fosse atual.

## Pendente para o builder
- Ajustar o layout fino das páginas e a responsividade.
- Habilitar GitHub Pages em Settings → Pages → Source: `/docs` da `main` (fora do repo).
