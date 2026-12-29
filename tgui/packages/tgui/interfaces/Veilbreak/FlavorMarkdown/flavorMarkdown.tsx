import { type CSSProperties, Fragment, type ReactNode } from 'react';
import { Box, Divider } from 'tgui-core/components';

const HEX_COLOR_RE = /^[0-9a-fA-F]{6}$/;

const ESCAPE_MAP: Array<[string, string]> = [
  ['\\\\', '\uE001'],
  ['\\**', '\uE002'],
  ['\\*', '\uE003'],
  ['\\__', '\uE004'],
  ['\\_', '\uE005'],
  ['\\^', '\uE006'],
  ['\\((', '\uE007'],
  ['\\))', '\uE008'],
  ['\\|', '\uE009'],
  ['\\#', '\uE00A'],
  ['\\-=', '\uE00B'],
  ['\\=-', '\uE00C'],
  ['\\---', '\uE00D'],
];

const UNESCAPE_MAP: Array<[string, string]> = [
  ['\uE001', '\\'],
  ['\uE002', '**'],
  ['\uE003', '*'],
  ['\uE004', '__'],
  ['\uE005', '_'],
  ['\uE006', '^'],
  ['\uE007', '(('],
  ['\uE008', '))'],
  ['\uE009', '|'],
  ['\uE00A', '#'],
  ['\uE00B', '-='],
  ['\uE00C', '=-'],
  ['\uE00D', '---'],
];

function applyEscapes(text: string): string {
  let out = text;
  for (const [seq, token] of ESCAPE_MAP) {
    out = out.split(seq).join(token);
  }
  return out;
}

function restoreEscapes(text: string): string {
  let out = text;
  for (const [token, literal] of UNESCAPE_MAP) {
    out = out.split(token).join(literal);
  }
  return out;
}

function linkifyPlainText(text: string, keyPrefix: string): ReactNode {
  const restored = restoreEscapes(text);
  const urlRegex = /https?:\/\/[^\s/$.?#].[^\s]*/gi;
  const parts: ReactNode[] = [];
  let lastIndex = 0;
  let match: RegExpExecArray | null;
  let idx = 0;

  while ((match = urlRegex.exec(restored)) !== null) {
    if (match.index > lastIndex) {
      parts.push(restored.slice(lastIndex, match.index));
    }
    const url = match[0];
    parts.push(
      <a
        key={`${keyPrefix}-url-${idx++}`}
        style={{
          color: '#0591e3',
          textDecoration: 'none',
        }}
        href={url}
      >
        {url}
      </a>,
    );
    lastIndex = match.index + url.length;
  }

  if (lastIndex < restored.length) {
    parts.push(restored.slice(lastIndex));
  }

  return parts.length === 1 ? parts[0] : parts;
}

/**
 * Finds the matching closing token index for a delimiter starting at `searchFrom`.
 * Supports nested pairs of the same delimiter (e.g. `((outer ((inner))))` or `-=AA0000...-=00AA00...=-=-`).
 */
function findClosingDelimiter(
  text: string,
  searchFrom: number,
  openDelim: string | RegExp,
  closeDelim: string,
): number {
  let depth = 1;
  let pos = searchFrom;

  while (pos < text.length) {
    const closeIdx = text.indexOf(closeDelim, pos);
    if (closeIdx === -1) {
      return -1;
    }

    let nextOpenIdx = -1;
    let nextOpenLen = 0;
    if (typeof openDelim === 'string') {
      nextOpenIdx = text.indexOf(openDelim, pos);
      nextOpenLen = openDelim.length;
    } else {
      const slice = text.slice(pos);
      const m = openDelim.exec(slice);
      if (m && m.index !== undefined) {
        nextOpenIdx = pos + m.index;
        nextOpenLen = m[0].length;
      }
    }

    if (nextOpenIdx !== -1 && nextOpenIdx < closeIdx) {
      depth++;
      pos = nextOpenIdx + Math.max(1, nextOpenLen);
    } else {
      depth--;
      if (depth === 0) {
        return closeIdx;
      }
      pos = closeIdx + closeDelim.length;
    }
  }

  return -1;
}

/**
 * Character-by-character tokenizer that supports adjacent/pressed-together tokens
 * (e.g. `**bold***italic*^big^((small))-=FF0000red=-`) and arbitrary nesting.
 */
function tokenizeInline(text: string, keyPrefix: string): ReactNode {
  if (!text) {
    return null;
  }

  const nodes: ReactNode[] = [];
  let plainBuf = '';
  let i = 0;
  let nodeIdx = 0;

  const flushPlain = () => {
    if (plainBuf.length > 0) {
      nodes.push(linkifyPlainText(plainBuf, `${keyPrefix}-t-${nodeIdx++}`));
      plainBuf = '';
    }
  };

  while (i < text.length) {
    // 1. Hex color span: -=RRGGBB...=-
    if (text[i] === '-' && text[i + 1] === '=') {
      const hexCandidate = text.slice(i + 2, i + 8);
      if (HEX_COLOR_RE.test(hexCandidate)) {
        const closeIdx = findClosingDelimiter(
          text,
          i + 8,
          /-=[0-9a-fA-F]{6}/,
          '=-',
        );
        if (closeIdx !== -1) {
          flushPlain();
          const tokenKey = `${keyPrefix}-c-${nodeIdx++}`;
          const inner = text.slice(i + 8, closeIdx);
          nodes.push(
            <span key={tokenKey} style={{ color: `#${hexCandidate}` }}>
              {tokenizeInline(inner, tokenKey)}
            </span>,
          );
          i = closeIdx + 2;
          continue;
        }
      }
    }

    // 2. Small text: ((...))
    if (text[i] === '(' && text[i + 1] === '(') {
      const closeIdx = findClosingDelimiter(text, i + 2, '((', '))');
      if (closeIdx !== -1) {
        flushPlain();
        const tokenKey = `${keyPrefix}-sm-${nodeIdx++}`;
        const inner = text.slice(i + 2, closeIdx);
        nodes.push(
          <span key={tokenKey} style={{ fontSize: '0.82em' }}>
            {tokenizeInline(inner, tokenKey)}
          </span>,
        );
        i = closeIdx + 2;
        continue;
      }
    }

    // 3. Bold: **...**
    if (text[i] === '*' && text[i + 1] === '*') {
      const closeIdx = text.indexOf('**', i + 2);
      if (closeIdx !== -1 && closeIdx > i + 2) {
        flushPlain();
        const tokenKey = `${keyPrefix}-b-${nodeIdx++}`;
        const inner = text.slice(i + 2, closeIdx);
        nodes.push(
          <strong key={tokenKey}>{tokenizeInline(inner, tokenKey)}</strong>,
        );
        i = closeIdx + 2;
        continue;
      }
    }

    // 4. Underline / Italic: __...__
    if (text[i] === '_' && text[i + 1] === '_') {
      const closeIdx = text.indexOf('__', i + 2);
      if (closeIdx !== -1 && closeIdx > i + 2) {
        flushPlain();
        const tokenKey = `${keyPrefix}-u-${nodeIdx++}`;
        const inner = text.slice(i + 2, closeIdx);
        nodes.push(<u key={tokenKey}>{tokenizeInline(inner, tokenKey)}</u>);
        i = closeIdx + 2;
        continue;
      }
    }

    // 5. Italic: *...*
    if (text[i] === '*') {
      const closeIdx = text.indexOf('*', i + 1);
      if (closeIdx !== -1 && closeIdx > i + 1) {
        flushPlain();
        const tokenKey = `${keyPrefix}-i-${nodeIdx++}`;
        const inner = text.slice(i + 1, closeIdx);
        nodes.push(<em key={tokenKey}>{tokenizeInline(inner, tokenKey)}</em>);
        i = closeIdx + 1;
        continue;
      }
    }

    // 6. Italic: _..._
    if (text[i] === '_') {
      const closeIdx = text.indexOf('_', i + 1);
      if (closeIdx !== -1 && closeIdx > i + 1) {
        flushPlain();
        const tokenKey = `${keyPrefix}-ui-${nodeIdx++}`;
        const inner = text.slice(i + 1, closeIdx);
        nodes.push(<em key={tokenKey}>{tokenizeInline(inner, tokenKey)}</em>);
        i = closeIdx + 1;
        continue;
      }
    }

    // 7. Large text: ^...^
    if (text[i] === '^') {
      const closeIdx = text.indexOf('^', i + 1);
      if (closeIdx !== -1 && closeIdx > i + 1) {
        flushPlain();
        const tokenKey = `${keyPrefix}-lg-${nodeIdx++}`;
        const inner = text.slice(i + 1, closeIdx);
        nodes.push(
          <span key={tokenKey} style={{ fontSize: '1.2em' }}>
            {tokenizeInline(inner, tokenKey)}
          </span>,
        );
        i = closeIdx + 1;
        continue;
      }
    }

    // 8. Inline centering block: |...| (when placed mid-line or pressed against other tokens)
    if (text[i] === '|') {
      const closeIdx = text.indexOf('|', i + 1);
      if (closeIdx !== -1 && closeIdx > i + 1) {
        flushPlain();
        const tokenKey = `${keyPrefix}-ctr-${nodeIdx++}`;
        const inner = text.slice(i + 1, closeIdx);
        nodes.push(
          <Box
            key={tokenKey}
            style={{
              display: 'block',
              width: '100%',
              textAlign: 'center',
              textIndent: 0,
            }}
          >
            {tokenizeInline(inner, tokenKey)}
          </Box>,
        );
        i = closeIdx + 1;
        continue;
      }
    }

    plainBuf += text[i];
    i++;
  }

  flushPlain();
  return nodes.length === 1 ? nodes[0] : nodes;
}

interface LineDirectives {
  content: string;
  centered: boolean;
  headerLevel: number;
  isBullet: boolean;
  bulletIndent: number;
  isDivider: boolean;
  outerColor?: string;
}

/**
 * Peels outer line-level wrappers (`-=RRGGBB...=-`, `|...|`, `#`..`####`, `* `, `---`)
 * in ANY order and even when pressed directly against each other with no spaces.
 */
function parseLineDirectives(rawLine: string): LineDirectives {
  let content = rawLine;
  let centered = false;
  let headerLevel = 0;
  let isBullet = false;
  let bulletIndent = 0;
  let outerColor: string | undefined;

  let changed = true;
  while (changed) {
    changed = false;
    const trimmed = content.trim();

    if (/^-{3,}$/.test(trimmed)) {
      return {
        content: '',
        centered,
        headerLevel,
        isBullet,
        bulletIndent,
        isDivider: true,
        outerColor,
      };
    }

    // Peel outer hex color wrapper when it wraps the entire remaining line: -=RRGGBB...=-
    if (trimmed.startsWith('-=') && trimmed.length >= 10) {
      const hexCandidate = trimmed.slice(2, 8);
      if (HEX_COLOR_RE.test(hexCandidate)) {
        const closeIdx = findClosingDelimiter(
          trimmed,
          8,
          /-=[0-9a-fA-F]{6}/,
          '=-',
        );
        if (closeIdx === trimmed.length - 2) {
          if (!outerColor) {
            outerColor = `#${hexCandidate}`;
          }
          content = trimmed.slice(8, closeIdx);
          changed = true;
          continue;
        }
      }
    }

    // Peel outer centering pipes: |...|
    if (
      trimmed.length >= 3 &&
      trimmed.startsWith('|') &&
      trimmed.endsWith('|')
    ) {
      centered = true;
      content = trimmed.slice(1, -1);
      changed = true;
      continue;
    }

    // Peel leading header hashes (# to ####), with or without a space after #
    if (headerLevel === 0) {
      const headerMatch = /^(#{1,4})(?:\s*(.+))?$/.exec(trimmed);
      if (headerMatch && headerMatch[2] !== undefined && headerMatch[2].length > 0) {
        headerLevel = headerMatch[1].length;
        content = headerMatch[2];
        changed = true;
        continue;
      }
    }

    // Peel leading bullet item (* item)
    if (!isBullet && headerLevel === 0) {
      const listMatch = /^( *)\*\s+(.+)$/.exec(content);
      if (listMatch) {
        isBullet = true;
        bulletIndent = Math.min(4, Math.floor(listMatch[1].length / 2));
        content = listMatch[2];
        changed = true;
        continue;
      }
    }
  }

  return {
    content,
    centered,
    headerLevel,
    isBullet,
    bulletIndent,
    isDivider: false,
    outerColor,
  };
}

const HEADER_FONT_SIZES: Record<number, string> = {
  1: '1.45em',
  2: '1.3em',
  3: '1.15em',
  4: '1.05em',
};

function renderLineContent(line: string, keyPrefix: string): ReactNode {
  if (line.length === 0) {
    return <br key={keyPrefix} />;
  }

  const dir = parseLineDirectives(line);

  if (dir.isDivider) {
    return (
      <Box
        key={keyPrefix}
        style={dir.outerColor ? { color: dir.outerColor } : undefined}
      >
        <Divider />
      </Box>
    );
  }

  const boxStyle: CSSProperties = {};
  if (dir.outerColor) {
    boxStyle.color = dir.outerColor;
  }
  if (dir.centered) {
    boxStyle.textAlign = 'center';
    boxStyle.textIndent = 0;
  }
  if (dir.headerLevel > 0) {
    boxStyle.fontSize = HEADER_FONT_SIZES[dir.headerLevel];
    boxStyle.fontWeight = 'bold';
    boxStyle.lineHeight = 1.35;
    boxStyle.textIndent = 0;
  }
  if (dir.isBullet) {
    if (!dir.centered) {
      boxStyle.paddingLeft = `${1.25 + dir.bulletIndent * 1.1}em`;
      boxStyle.textIndent = '-0.85em';
    } else {
      boxStyle.textIndent = 0;
    }
  }

  return (
    <Box key={keyPrefix} style={boxStyle}>
      {dir.isBullet ? '• ' : null}
      {tokenizeInline(dir.content, keyPrefix)}
    </Box>
  );
}

export function renderFlavorMarkdown(text: unknown): ReactNode {
  if (typeof text !== 'string' || !text) {
    return null;
  }

  const escaped = applyEscapes(text);
  const lines = escaped.split(/\r\n|\r|\n/);

  return (
    <Fragment>
      {lines.map((line, idx) => renderLineContent(line, `fm-${idx}`))}
    </Fragment>
  );
}
