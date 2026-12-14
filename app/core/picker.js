// What the screen picker knows about each library screen, and how a search is matched.
// No Electron in here, so it can be tested with plain node. The window gets these entries over
// IPC and matches a search with `matches` (copied there, since the window cannot require this).

/** "chat/direct" -> "Chat / Direct": the fallback title when a screen file has none. */
function words(text) {
  return String(text || '').replace(/[-_]+/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
}

/**
 * A Figma node id from a pasted link or id: "…?node-id=34798-304433…", "34798-304433" or
 * "34798:304433" all give "34798:304433". Null when the text holds none.
 */
function figmaNode(text) {
  const s = String(text || '');
  const link = s.match(/node-id=(\d+)(?:-|:|%3A)(\d+)/i);
  if (link) return `${link[1]}:${link[2]}`;
  const bare = s.trim().match(/^(\d+)[-:](\d+)$/);
  return bare ? `${bare[1]}:${bare[2]}` : null;
}

/** One picker entry from a listScreens record (which carries the screen file's header). */
function pickerEntry(s) {
  const area = s.screen.split('/')[0];
  const title = s.title || s.screen.split('/').map(words).join(' / ') + (s.state ? ' · ' + s.state : '');
  const flow = s.flow || words(area);
  const tags = Array.isArray(s.tags) ? s.tags : [];
  const figma = (s.figma && figmaNode(s.figma)) || (s.figma && /^\d+:\d+$/.test(s.figma) ? s.figma : null);
  const search = [title, flow, tags.join(' '), s.note || '', s.screen, s.state, s.screen.replace(/\//g, ' '),
    s.status === 'not-ready' ? 'not ready' : ''].join(' \n ').toLowerCase();
  return { file: s.file, screen: s.screen, state: s.state, title, flow, tags, status: s.status || '', figma, note: s.note || '', search };
}

/**
 * The entries a search shows. A Figma link or node id finds the screens built from that frame;
 * otherwise every word typed must appear in the title, flow, tags, notes or file name.
 */
function matches(entries, query) {
  const node = figmaNode(query);
  if (node) return entries.filter(e => e.figma === node);
  const terms = String(query || '').toLowerCase().split(/\s+/).filter(Boolean);
  return entries.filter(e => terms.every(t => e.search.includes(t)));
}

module.exports = { words, figmaNode, pickerEntry, matches };
