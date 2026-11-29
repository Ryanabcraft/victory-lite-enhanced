import { mapRepo, mapCommits, extractSection, markdownToHtml, relativeDate, statusMessage } from './core.mjs';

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

export async function refresh() {
  try {
    const page = document.body.dataset.page;
    if (page === 'home') await refreshHome();
    else if (page === 'instalar') await refreshInstalar();
    showStatus();
    markUpdated();
  } catch (error) {
    showStatus(statusMessage(error));
  }
}

window.VictorySite = { refresh };

refresh();
setInterval(refresh, INTERVAL);
