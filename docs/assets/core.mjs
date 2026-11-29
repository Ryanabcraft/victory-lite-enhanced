// Funções puras compartilhadas pelas páginas do site. Sem dependências.

export function markdownToHtml(text) {
  if (typeof text !== 'string' || text.length === 0) return '';

  const escaped = text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');

  const inline = (line) => line
    .replace(/`([^`]+)`/g, '<code>$1</code>')
    .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
    .replace(/\[([^\]]+)\]\((https?:\/\/[^\s)]+)\)/g, '<a href="$2" target="_blank" rel="noopener noreferrer">$1</a>');

  const out = [];
  let inList = false;
  let inFence = false;

  for (const line of escaped.split(/\r?\n/)) {
    if (/^\s*```/.test(line)) {
      if (inList) { out.push('</ul>'); inList = false; }
      out.push(inFence ? '</code></pre>' : '<pre><code>');
      inFence = !inFence;
      continue;
    }
    if (inFence) { out.push(line); continue; }
    if (/^\s*---+\s*$/.test(line)) continue;

    const list = line.match(/^\s*-\s+(.+)$/);
    if (list) {
      if (!inList) { out.push('<ul>'); inList = true; }
      out.push(`<li>${inline(list[1])}</li>`);
      continue;
    }
    if (inList) { out.push('</ul>'); inList = false; }

    const heading = line.match(/^(#{1,6})\s+(.+)$/);
    if (heading) {
      const level = heading[1].length;
      out.push(`<h${level}>${inline(heading[2])}</h${level}>`);
      continue;
    }
    if (line.trim() === '') continue;
    out.push(`<p>${inline(line)}</p>`);
  }

  if (inList) out.push('</ul>');
  if (inFence) out.push('</code></pre>');
  return out.join('\n');
}

export function extractSection(readme, heading) {
  if (typeof readme !== 'string' || typeof heading !== 'string') return '';
  const lines = readme.split(/\r?\n/);
  const start = lines.findIndex((line) => line.trim() === heading.trim());
  if (start === -1) return '';
  const rest = lines.slice(start + 1);
  const end = rest.findIndex((line) => /^##\s/.test(line));
  return (end === -1 ? rest : rest.slice(0, end)).join('\n').trim();
}

export function mapRepo(data) {
  const repo = data && typeof data === 'object' ? data : {};
  return {
    stars: typeof repo.stargazers_count === 'number' ? repo.stargazers_count : 0,
    pushed: repo.pushed_at ?? null,
    language: repo.language ?? '—',
  };
}

export function mapCommits(items) {
  if (!Array.isArray(items)) return [];
  return items.slice(0, 5).map((item) => {
    const commit = item?.commit ?? {};
    return {
      sha: item?.sha ?? '',
      message: (commit.message ?? '').split('\n')[0],
      date: commit.author?.date ?? null,
    };
  });
}

export function mapContributors(items) {
  if (!Array.isArray(items) || items.length === 0) return 'Nenhum contribuidor encontrado.';
  return items.map((item) => ({
    login: item?.login ?? 'contribuidor',
    avatar_url: item?.avatar_url ?? '',
    html_url: item?.html_url ?? '',
    contributions: typeof item?.contributions === 'number' ? item.contributions : 0,
  }));
}

export function relativeDate(iso) {
  const date = iso ? new Date(iso) : null;
  if (!date || Number.isNaN(date.getTime())) return 'data indisponível';
  const diff = date.getTime() - Date.now();
  if (diff > 0) return 'agora mesmo';

  const rtf = new Intl.RelativeTimeFormat('pt-BR', { numeric: 'auto' });
  const seconds = Math.round(diff / 1000);
  if (Math.abs(seconds) < 60) return rtf.format(seconds, 'second');
  const minutes = Math.round(diff / 60_000);
  if (Math.abs(minutes) < 60) return rtf.format(minutes, 'minute');
  const hours = Math.round(diff / 3_600_000);
  if (Math.abs(hours) < 24) return rtf.format(hours, 'hour');
  return rtf.format(Math.round(diff / 86_400_000), 'day');
}

export function statusMessage() {
  return 'Não foi possível atualizar os dados agora. Verifique sua conexão e tente de novo em instantes.';
}
