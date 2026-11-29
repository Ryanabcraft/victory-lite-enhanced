import { mapRepo, mapCommits, mapContributors, extractSection, markdownToHtml, relativeDate, statusMessage } from './core.mjs';

const API = 'https://api.github.com/repos/Ryanabcraft/victory-lite-enhanced';
const INTERVAL = 600_000;
const INSTALL_HEADING = '## 2. Instalar (faça nessa ordem)';

const one = (selector) => document.querySelector(selector);
const all = (selector) => Array.from(document.querySelectorAll(selector));

function showStatus(message) {
  const box = one('.status[data-live="status"]');
  if (!box) return;
  box.textContent = message ?? '';
  box.hidden = !message;
}

function markUpdated() {
  const time = one('time[data-live="updated"]');
  if (!time) return;
  const now = new Date();
  time.dateTime = now.toISOString();
  time.textContent = now.toLocaleString('pt-BR');
}

function fillLive(name, value) {
  all(`[data-live="${name}"]`).forEach((element) => { element.textContent = value; });
}

async function api(path, accept = 'application/vnd.github+json') {
  const response = await fetch(`${API}${path}`, { headers: { Accept: accept } });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return accept === 'application/vnd.github.raw' ? response.text() : response.json();
}

async function fetchText(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return response.text();
}

function commitCard(commit) {
  const card = document.createElement('article');
  card.className = 'card commit';

  const sha = document.createElement('span');
  sha.className = 'sha';
  sha.textContent = commit.sha ? commit.sha.slice(0, 7) : '';

  const message = document.createElement('h3');
  message.textContent = commit.message || 'Sem mensagem';

  const date = document.createElement('time');
  date.textContent = relativeDate(commit.date);

  card.append(sha, message, date);
  return card;
}

async function refreshHome() {
  const [repo, commits] = await Promise.all([api(''), api('/commits?per_page=5')]);
  const info = mapRepo(repo);

  fillLive('stars', String(info.stars));
  fillLive('pushed', relativeDate(info.pushed));
  fillLive('language', info.language);

  const list = one('[data-live="commits"]');
  if (list) {
    const items = mapCommits(commits);
    list.replaceChildren(...(items.length ? items.map(commitCard) : [document.createTextNode('Nenhuma mudança recente.')]));
  }
}

async function refreshInstalar() {
  const readme = await api('/readme', 'application/vnd.github.raw');
  const section = extractSection(readme, INSTALL_HEADING);
  const body = one('[data-live="readme-install"]');
  if (!body) return;
  body.innerHTML = section
    ? markdownToHtml(section)
    : '<p>Seção de instalação não encontrada no README.</p>';
}

async function refreshDocumentacao() {
  const [items, list, body] = await Promise.all([
    api('/contents/docs'),
    one('[data-live="docs-list"]'),
    one('[data-live="doc-body"]'),
  ]);
  if (!list || !body) return;

  const files = items.filter((item) => item.type === 'file' && item.name.toLowerCase().endsWith('.md'));
  list.replaceChildren();
  if (files.length === 0) {
    body.textContent = 'Nenhum documento Markdown encontrado.';
    return;
  }

  const buttons = files.map((file) => {
    const wrapper = document.createElement('span');
    const button = document.createElement('button');
    button.type = 'button';
    button.textContent = file.name;

    const link = document.createElement('a');
    link.href = file.html_url;
    link.target = '_blank';
    link.rel = 'noopener noreferrer';
    link.textContent = '↗';
    link.setAttribute('aria-label', `Abrir ${file.name} no repositório`);

    button.addEventListener('click', async () => {
      try {
        body.innerHTML = markdownToHtml(await fetchText(file.download_url));
        buttons.forEach((other) => other.removeAttribute('aria-current'));
        button.setAttribute('aria-current', 'true');
        showStatus();
      } catch (error) {
        showStatus(statusMessage(error));
      }
    });

    wrapper.append(button, link);
    list.append(wrapper);
    return button;
  });

  buttons[0].setAttribute('aria-current', 'true');
  body.innerHTML = markdownToHtml(await fetchText(files[0].download_url));
}

function personCard(person) {
  const card = document.createElement('article');
  card.className = 'person';

  if (person.avatar_url) {
    const image = document.createElement('img');
    image.src = person.avatar_url;
    image.alt = `Avatar de ${person.login}`;
    image.loading = 'lazy';
    card.append(image);
  }

  const name = document.createElement('h3');
  name.textContent = person.login;

  const count = document.createElement('p');
  count.textContent = `${person.contributions} ${person.contributions === 1 ? 'contribuição' : 'contribuições'}`;

  card.append(name, count);

  if (person.html_url) {
    const link = document.createElement('a');
    link.href = person.html_url;
    link.target = '_blank';
    link.rel = 'noopener noreferrer';
    link.textContent = 'Ver perfil';
    card.append(link);
  }
  return card;
}

async function refreshContribuidores() {
  const [items, container] = await Promise.all([
    api('/contributors?per_page=30'),
    one('[data-live="contributors"]'),
  ]);
  if (!container) return;

  const people = mapContributors(items);
  if (typeof people === 'string') {
    container.replaceChildren(document.createTextNode(people));
    return;
  }
  container.replaceChildren(...people.map(personCard));
}

export async function refresh() {
  try {
    const page = document.body.dataset.page;
    if (page === 'home') await refreshHome();
    else if (page === 'instalar') await refreshInstalar();
    else if (page === 'documentacao') await refreshDocumentacao();
    else if (page === 'contribuidores') await refreshContribuidores();
    showStatus();
    markUpdated();
  } catch (error) {
    showStatus(statusMessage(error));
  }
}

window.VictorySite = { refresh };

refresh();
setInterval(refresh, INTERVAL);
