import test from 'node:test';
import assert from 'node:assert/strict';
import {
  markdownToHtml,
  extractSection,
  mapRepo,
  mapCommits,
  mapContributors,
  relativeDate,
  statusMessage,
} from './core.mjs';

test('markdownToHtml escapa HTML e converte títulos, listas, código, negrito e links', () => {
  const html = markdownToHtml(
    '# Título\n- item com `code` e **negrito** e [link](https://example.com)\n<img src=x onerror=alert(1)>',
  );
  assert.match(html, /<h1>Título<\/h1>/);
  assert.match(html, /<li>item com <code>code<\/code> e <strong>negrito<\/strong> e <a href="https:\/\/example\.com"/);
  assert.match(html, /&lt;img/);
  assert.doesNotMatch(html, /<img/);
  assert.doesNotMatch(markdownToHtml('[x](javascript:alert(1))'), /<a /);
});

test('extractSection pega a seção de instalação e para no próximo ##', () => {
  const readme = '# T\n## 2. Instalar (faça nessa ordem)\npasso A\n## 3. Outra\npasso B';
  const section = extractSection(readme, '## 2. Instalar (faça nessa ordem)');
  assert.match(section, /passo A/);
  assert.doesNotMatch(section, /passo B/);
});

test('extractSection devolve string vazia quando o cabeçalho não existe', () => {
  assert.equal(extractSection('# T\n## 1. Outra', '## 2. Instalar (faça nessa ordem)'), '');
});

test('mapRepo devolve stars, pushed e language', () => {
  assert.deepEqual(
    mapRepo({ stargazers_count: 12, pushed_at: '2026-11-20T10:00:00Z', language: 'Rust' }),
    { stars: 12, pushed: '2026-11-20T10:00:00Z', language: 'Rust' },
  );
});

test('mapCommits limita a 5 e devolve sha, message e date', () => {
  const items = Array.from({ length: 7 }, (_, i) => ({
    sha: `sha${i}`,
    commit: { message: `msg ${i}`, author: { date: '2026-11-20T10:00:00Z' } },
  }));
  const commits = mapCommits(items);
  assert.equal(commits.length, 5);
  assert.deepEqual(Object.keys(commits[0]).sort(), ['date', 'message', 'sha']);
  assert.equal(commits[0].message, 'msg 0');
  assert.equal(commits[0].date, '2026-11-20T10:00:00Z');
});

test('mapContributors([]) devolve mensagem em PT-BR', () => {
  assert.equal(mapContributors([]), 'Nenhum contribuidor encontrado.');
});

test('relativeDate não mostra NaN para data nula ou futura', () => {
  assert.doesNotMatch(relativeDate(null), /NaN/);
  assert.doesNotMatch(relativeDate('data inválida'), /NaN/);
  assert.equal(relativeDate(new Date(Date.now() + 86_400_000).toISOString()), 'agora mesmo');
});

test('statusMessage devolve aviso em PT-BR quando a API falha', () => {
  assert.match(statusMessage(new Error('x')), /Não foi possível atualizar/);
});
