# Site do victory-lite-enhanced Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publicar, em `docs/` do repo, um site de quatro páginas em PT-BR com visual de pôr do sol Vice City e dados ao vivo da API pública do GitHub.

**Architecture:** Páginas HTML estáticas servidas pelo GitHub Pages (`/docs` da `main`) compartilham um CSS e dois módulos JS: `core.mjs` (funções puras, testáveis em Node) e `app.mjs` (fetch + DOM). Cada página busca o que precisa em `api.github.com`, atualiza ao abrir e a cada 10 minutos, e mostra o horário da última sincronização. Nenhum backend, dependência ou arte do jogo.

**Tech Stack:** HTML, CSS, JavaScript ES modules, Node 24 (`node --test`), GitHub REST API v3, GitHub Pages.

**Spec:** `docs/superpowers/specs/2026-11-29-victory-site-design.md`

## Global Constraints

- Idioma: PT-BR em toda interface.
- Repo: `Ryanabcraft/victory-lite-enhanced`, branch `main`, API `https://api.github.com/repos/Ryanabcraft/victory-lite-enhanced`.
- Sem caminhos da máquina, sem citar outros repos ou pessoas, sem arquivos do jogo, sem copiar arte do GTA VI (visual recriado em CSS/SVG).
- Sem dependências de terceiros, sem backend, sem login, sem instalador, sem auto-update.
- Quatro páginas separadas: `index.html`, `instalar.html`, `documentacao.html`, `contribuidores.html`.
- Se a API falhar, mostrar aviso explícito — nunca apresentar dado antigo como se fosse atual.
- Atualização: ao carregar e a cada 600000 ms.

## Review Focus

- README do repo com HTML/scripts: o renderizador precisa escapar `<`, `>`, `&`, `"` antes de produzir HTML (teste: `markdownToHtml('<img src=x onerror=alert(1)>')` não contém `<img`).
- API fora do ar ou limitada: a página mostra aviso e mantém a navegação utilizável (teste: `repoStatus(error)` devolve uma mensagem PT-BR; verificação manual com a API bloqueada).
- README sem a seção esperada: `extractSection` devolve string vazia e a página mostra "seção não encontrada" (teste com texto sem o cabeçalho).
- Contribuidores vazios ou avatares quebrados: lista mostra mensagem e nunca `undefined` (teste: `mapContributors([])` devolve mensagem PT-BR).
- Datas: `relativeDate` com datas inválidas/futuras não mostra `NaN` (teste com `null` e com data futura).

---

### Task 1: Funções puras e testes

**Files:**
- Create: `docs/assets/core.mjs`
- Test: `docs/assets/core.test.mjs`

**Interfaces:**
- Produces: `markdownToHtml(text)`, `extractSection(readme, heading)`, `mapRepo(data)`, `mapCommits(items)`, `mapContributors(items)`, `relativeDate(iso)`, `statusMessage(error)`.

- [ ] **Step 1: Escrever os testes que falham**

`docs/assets/core.test.mjs`, usando `node:test` + `node:assert/strict`, importando de `./core.mjs`. Casos obrigatórios:
- `markdownToHtml` escapa HTML e converte `# título`, `- item`, `` `code` ``, `**negrito**`, `[texto](url)`.
- `extractSection` acha `## 2. Instalar (faça nessa ordem)` e para no próximo `## `.
- `extractSection` devolve `''` quando o cabeçalho não existe.
- `mapRepo` devolve `{ stars, pushed, language }` a partir de um objeto com `stargazers_count`, `pushed_at`, `language`.
- `mapCommits` limita a 5 e devolve `[{ sha, message, date }]`.
- `mapContributors([])` devolve a mensagem PT-BR "Nenhum contribuidor encontrado."
- `relativeDate(null)` e `relativeDate(data futura)` não contêm `NaN`.
- `statusMessage(new Error('x'))` contém "Não foi possível atualizar".

- [ ] **Step 2: Rodar e confirmar que falha**

Run: `node --test docs/assets/core.test.mjs`
Expected: FAIL (módulo `core.mjs` não existe).

- [ ] **Step 3: Implementar `core.mjs`**

Exportar as sete funções acima. `markdownToHtml`: escapar primeiro, depois aplicar regex para títulos, listas, código, negrito e links; link só com `http://` ou `https://`. `relativeDate`: `Intl.RelativeTimeFormat('pt-BR')`, datas futuras → "agora mesmo". Sem dependências.

- [ ] **Step 4: Rodar e confirmar que passa**

Run: `node --test docs/assets/core.test.mjs`
Expected: PASS (8 testes).

- [ ] **Step 5: Commit**

```bash
git add docs/assets/core.mjs docs/assets/core.test.mjs
git commit -m "Add live-data helpers for the site"
```

### Task 2: Sistema visual e assets originais

**Files:**
- Create: `docs/assets/style.css`
- Create: `docs/assets/hero.svg`
- Create: `docs/assets/vi.svg`

**Interfaces:**
- Consumes: nada.
- Produces: classes `.site-nav`, `.hero`, `.hero-title`, `.btn`, `.btn-ghost`, `.grid`, `.card`, `.live`, `.status`, `.section`, `.footer`, `.doc-list`, `.doc-body`, `.person`.

- [ ] **Step 1: Escrever o CSS**

Tokens: fundo `#0d0716`/`#1b102b`, rosa `#ff4d94`, pêssego `#ffb37c`, creme `#f6e9d8`, violeta `#b06bd6`. Hero com gradiente de pôr do sol em camadas; `hero.svg` com skyline e palmeiras em silhueta; `vi.svg` com monograma VI em traço branco. Títulos em `'Arial Narrow', Impact, sans-serif` com letter-spacing. Cards translúcidos com `backdrop-filter: blur(10px)`, borda em gradiente, hover com leve elevação. Nav fixa no topo com fundo translúcido. Responsivo em `@media (max-width: 700px)`.

- [ ] **Step 2: Verificar que os assets existem e o CSS é válido**

Run: `node -e "for (const f of ['style.css','hero.svg','vi.svg']) { if (!require('fs').existsSync('docs/assets/'+f)) process.exit(1) } console.log('assets ok')"`
Expected: `assets ok`.

- [ ] **Step 3: Commit**

```bash
git add docs/assets/style.css docs/assets/hero.svg docs/assets/vi.svg
git commit -m "Add the Vice City style system for the site"
```

### Task 3: Página inicial com dados ao vivo

**Files:**
- Create: `docs/index.html`
- Create: `docs/assets/app.mjs`

**Interfaces:**
- Consumes: `core.mjs` (`mapRepo`, `mapCommits`, `relativeDate`, `statusMessage`), classes da Task 2.
- Produces: `window.VictorySite.refresh()` chamado por todas as páginas; atributo `data-live` nos elementos preenchidos.

- [ ] **Step 1: Escrever o HTML**

Hero com monograma VI, título "victory-lite-enhanced", subtítulo PT-BR, navegação para as quatro páginas e `.live` com estrelas/último push/linguagem. Seções "O QUE É", "REQUISITOS" e "ÚLTIMAS MUDANÇAS" com cartões. Rodapé com `<time data-live="updated">`. Incluir `<script type="module" src="assets/app.mjs"></script>`.

- [ ] **Step 2: Escrever `app.mjs`**

Exportar `refresh()`; detectar `document.body.dataset.page`; na página `home` buscar `/repos/Ryanabcraft/victory-lite-enhanced` e `/commits?per_page=5`, preencher os elementos `data-live` com as funções de `core.mjs`, atualizar `<time>` com `new Date().toLocaleString('pt-BR')`, e chamar `setInterval(refresh, 600000)`. Em erro, preencher `.status` com `statusMessage(error)` e manter a página navegável.

- [ ] **Step 3: Verificar no navegador**

Servir `docs/` com `node -e "require('http').createServer((q,s)=>{const f=require('path').join(process.cwd(),decodeURIComponent(q.url.split('?')[0]));require('fs').readFile(f==='/'||f.endsWith('\\')?f+'index.html':f,(e,d)=>{s.writeHead(e?404:200);s.end(e?'not found':d)})}).listen(8123)"` dentro de `docs/`; abrir `http://localhost:8123/` e conferir que estrelas/commits aparecem e que o rodapé mostra o horário.

- [ ] **Step 4: Commit**

```bash
git add docs/index.html docs/assets/app.mjs
git commit -m "Add the live home page"
```

### Task 4: Página Como instalar

**Files:**
- Create: `docs/instalar.html`
- Modify: `docs/assets/app.mjs` (ramo `body.dataset.page === 'instalar'`)

**Interfaces:**
- Consumes: `extractSection`, `markdownToHtml`, `statusMessage` de `core.mjs`; `refresh` da Task 3.
- Produces: nada além do conteúdo renderizado em `.doc-body`.

- [ ] **Step 1: Escrever o HTML**

Mesma nav e hero menor; `<article class="doc-body" data-live="readme-install">Carregando do README…</article>`.

- [ ] **Step 2: Extender `app.mjs`**

Buscar `/readme` com header `Accept: application/vnd.github.raw`, extrair a seção `## 2. Instalar (faça nessa ordem)` e renderizar com `markdownToHtml`. Se vazia, mostrar "Seção de instalação não encontrada no README.".

- [ ] **Step 3: Verificar no navegador**

Abrir `http://localhost:8123/instalar.html`; conferir que aparecem os passos de Rust e compilador da Microsoft vindos do README, sem HTML cru.

- [ ] **Step 4: Commit**

```bash
git add docs/instalar.html docs/assets/app.mjs
git commit -m "Add the live install page"
```

### Task 5: Página Documentação

**Files:**
- Create: `docs/documentacao.html`
- Modify: `docs/assets/app.mjs` (ramo `documentacao`)

**Interfaces:**
- Consumes: `markdownToHtml`, `statusMessage`; `refresh`.
- Produces: nada além da lista e do conteúdo renderizado.

- [ ] **Step 1: Escrever o HTML**

Nav, hero menor, `<div class="doc-list" data-live="docs-list">` e `<article class="doc-body" data-live="doc-body">`.

- [ ] **Step 2: Extender `app.mjs`**

Buscar `/contents/docs`, filtrar `.md`, renderizar botões com nome e link `html_url`; ao clicar, buscar o raw do arquivo (via `download_url`) e renderizar com `markdownToHtml`; primeiro arquivo carregado por padrão. Nenhum arquivo → mensagem PT-BR.

- [ ] **Step 3: Verificar no navegador**

Abrir `http://localhost:8123/documentacao.html`; conferir lista com `dlss.md` e `architecture.md`, e que clicar troca o conteúdo.

- [ ] **Step 4: Commit**

```bash
git add docs/documentacao.html docs/assets/app.mjs
git commit -m "Add the live documentation page"
```

### Task 6: Página Contribuidores

**Files:**
- Create: `docs/contribuidores.html`
- Modify: `docs/assets/app.mjs` (ramo `contribuidores`)

**Interfaces:**
- Consumes: `mapContributors`, `statusMessage`; `refresh`.
- Produces: nada além da lista renderizada.

- [ ] **Step 1: Escrever o HTML**

Nav, hero menor, `<div class="grid" data-live="contributors">` com cartões `.person` (foto, nome, link, número de contribuições).

- [ ] **Step 2: Extender `app.mjs`**

Buscar `/contributors?per_page=30`, usar `mapContributors` para gerar os cartões; avatar com `loading="lazy"` e link para `html_url`.

- [ ] **Step 3: Verificar no navegador**

Abrir `http://localhost:8123/contribuidores.html`; conferir que aparece `Ryanabcraft` com avatar e que não há `undefined` na página.

- [ ] **Step 4: Commit**

```bash
git add docs/contribuidores.html docs/assets/app.mjs
git commit -m "Add the live contributors page"
```

### Task 7: Verificação final

**Files:** nenhum (somente leitura).

- [ ] **Step 1: Testes e checagens**

Run: `node --test docs/assets/core.test.mjs`, `git diff --check`, `git status --short`.
Expected: testes PASS; diff limpo; apenas os arquivos do site como não rastreados/modificados.

- [ ] **Step 2: Conferir as quatro páginas no navegador**

Abrir as quatro URLs no servidor local; conferir nav funcionando, dados aparecendo, sem erros no console, layout em largura estreita (700 px).

- [ ] **Step 3: Registrar o passo fora do repo**

Dizer ao usuário para habilitar GitHub Pages em Settings → Pages → Source: `/docs` da branch `main`. Não mexer em config do GitHub sem pedido.
