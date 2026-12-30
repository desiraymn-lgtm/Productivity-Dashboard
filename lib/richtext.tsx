function parseInline(text: string): (string | JSX.Element)[] {
  const parts: (string | JSX.Element)[] = [];
  const regex = /\*\*(.+?)\*\*/g;
  let lastIndex = 0;
  let match: RegExpExecArray | null;
  let key = 0;

  while ((match = regex.exec(text))) {
    if (match.index > lastIndex) parts.push(text.slice(lastIndex, match.index));
    parts.push(<strong key={key++}>{match[1]}</strong>);
    lastIndex = match.index + match[0].length;
  }
  if (lastIndex < text.length) parts.push(text.slice(lastIndex));

  return parts;
}

const CHECKLIST_ITEM = /^- \[([ x])\] (.*)$/;
const CHECKLIST_MARKER = /^(- \[)([ x])(\] .*)$/;

/**
 * Flips a single `- [ ]` / `- [x]` line within a stored content blob, by
 * absolute line number (as RichText reports via onToggle). Returns null if
 * that line isn't a checklist item (e.g. stale index after a manual edit).
 */
export function toggleChecklistLine(content: string, lineIndex: number): string | null {
  const lines = content.split('\n');
  const line = lines[lineIndex];
  if (line == null) return null;

  const match = line.match(CHECKLIST_MARKER);
  if (!match) return null;

  lines[lineIndex] = `${match[1]}${match[2] === 'x' ? ' ' : 'x'}${match[3]}`;
  return lines.join('\n');
}

/**
 * Purpose-built renderer for the small set of markdown patterns this app's
 * own seed content uses (## headings, - [ ] checklists, - bullets, | tables,
 * **bold**, and plain paragraphs) — not a general-purpose markdown parser.
 *
 * `onToggle`, when given, is a server action bound to the section's own
 * identifier (section key, row id, etc) — RichText binds the checklist
 * item's absolute line number on top of that, so each checkbox becomes a
 * zero-arg form action.
 */
export function RichText({
  content,
  onToggle,
}: {
  content: string;
  onToggle?: (lineIndex: number) => void | Promise<void>;
}) {
  const lines = content.split('\n');
  const blocks: JSX.Element[] = [];
  let i = 0;
  let key = 0;

  while (i < lines.length) {
    const line = lines[i];

    if (line.trim() === '') {
      i++;
      continue;
    }

    if (line.startsWith('## ')) {
      blocks.push(
        <h3 key={key++} className="richtext-heading">
          {line.slice(3)}
        </h3>
      );
      i++;
      continue;
    }

    if (line.trim().startsWith('|')) {
      const tableLines: string[] = [];
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        tableLines.push(lines[i]);
        i++;
      }
      const rows = tableLines
        .filter((l) => !/^[\s|:-]+$/.test(l))
        .map((l) => l.split('|').slice(1, -1).map((cell) => cell.trim()));
      const [header, ...body] = rows;
      if (header) {
        blocks.push(
          <table key={key++} className="richtext-table">
            <thead>
              <tr>
                {header.map((cell, ci) => (
                  <th key={ci}>{parseInline(cell)}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {body.map((row, ri) => (
                <tr key={ri}>
                  {row.map((cell, ci) => (
                    <td key={ci}>{parseInline(cell)}</td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        );
      }
      continue;
    }

    if (CHECKLIST_ITEM.test(line)) {
      const items: { checked: boolean; text: string; lineIndex: number }[] = [];
      while (i < lines.length) {
        const m = lines[i].match(CHECKLIST_ITEM);
        if (!m) break;
        items.push({ checked: m[1] === 'x', text: m[2], lineIndex: i });
        i++;
      }
      blocks.push(
        <ul key={key++} className="richtext-checklist">
          {items.map((item) => (
            <li key={item.lineIndex} className={item.checked ? 'is-checked' : ''}>
              {onToggle ? (
                <form action={onToggle.bind(null, item.lineIndex)}>
                  <button
                    type="submit"
                    className="richtext-check"
                    aria-label={item.checked ? 'Mark as not done' : 'Mark as done'}
                  >
                    {item.checked ? '✓' : ''}
                  </button>
                </form>
              ) : (
                <span className="richtext-check" aria-hidden="true">
                  {item.checked ? '✓' : ''}
                </span>
              )}
              {parseInline(item.text)}
            </li>
          ))}
        </ul>
      );
      continue;
    }

    if (line.startsWith('- ')) {
      const items: string[] = [];
      while (i < lines.length && lines[i].startsWith('- ') && !CHECKLIST_ITEM.test(lines[i])) {
        items.push(lines[i].slice(2));
        i++;
      }
      blocks.push(
        <ul key={key++} className="richtext-bullets">
          {items.map((item, ii) => (
            <li key={ii}>{parseInline(item)}</li>
          ))}
        </ul>
      );
      continue;
    }

    blocks.push(<p key={key++}>{parseInline(line)}</p>);
    i++;
  }

  return <>{blocks}</>;
}
