import { Fragment, type ReactNode } from 'react';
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

const INLINE_TOKEN_RE =
  /(-=([0-9a-fA-F]{6})([\s\S]*?)=-)|(\*\*([^*]+?)\*\*)|(\*([^*]+?)\*)|(_([^_]+?)_)|(\^([^^]+?)\^)|(\(\(([\s\S]*?)\)\))/;

function parseInline(text: string, keyPrefix: string): ReactNode {
  if (!text) {
    return null;
  }

  const nodes: ReactNode[] = [];
  let remaining = text;
  let idx = 0;

  while (remaining.length > 0) {
    const match = INLINE_TOKEN_RE.exec(remaining);
    if (!match) {
      nodes.push(linkifyPlainText(remaining, `${keyPrefix}-t-${idx++}`));
      break;
    }

    if (match.index > 0) {
      nodes.push(
        linkifyPlainText(
          remaining.slice(0, match.index),
          `${keyPrefix}-p-${idx++}`,
        ),
      );
    }

    const tokenKey = `${keyPrefix}-m-${idx++}`;

    if (match[1] !== undefined) {
      const hex = match[2];
      const inner = match[3];
      const color = HEX_COLOR_RE.test(hex) ? `#${hex}` : undefined;
      nodes.push(
        <span key={tokenKey} style={color ? { color } : undefined}>
          {parseInline(inner, tokenKey)}
        </span>,
      );
    } else if (match[4] !== undefined) {
      nodes.push(
        <strong key={tokenKey}>{parseInline(match[5], tokenKey)}</strong>,
      );
    } else if (match[6] !== undefined) {
      nodes.push(<em key={tokenKey}>{parseInline(match[7], tokenKey)}</em>);
    } else if (match[8] !== undefined) {
      nodes.push(<em key={tokenKey}>{parseInline(match[9], tokenKey)}</em>);
    } else if (match[10] !== undefined) {
      nodes.push(
        <span key={tokenKey} style={{ fontSize: '1.2em' }}>
          {parseInline(match[11], tokenKey)}
        </span>,
      );
    } else if (match[12] !== undefined) {
      nodes.push(
        <span key={tokenKey} style={{ fontSize: '0.82em' }}>
          {parseInline(match[13], tokenKey)}
        </span>,
      );
    }

    remaining = remaining.slice(match.index + match[0].length);
  }

  return nodes.length === 1 ? nodes[0] : nodes;
}

function renderLineContent(line: string, keyPrefix: string): ReactNode {
  const trimmed = line.trim();

  if (/^-{3,}$/.test(trimmed)) {
    return <Divider key={keyPrefix} />;
  }

  const headerMatch = /^(#{1,4})\s+(.+)$/.exec(line);
  if (headerMatch) {
    const level = headerMatch[1].length;
    const fontSizeMap: Record<number, string> = {
      1: '1.45em',
      2: '1.3em',
      3: '1.15em',
      4: '1.05em',
    };
    return (
      <Box
        key={keyPrefix}
        bold
        style={{
          fontSize: fontSizeMap[level],
          lineHeight: 1.35,
          textIndent: 0,
        }}
      >
        {parseInline(headerMatch[2], keyPrefix)}
      </Box>
    );
  }

  const centerMatch = /^\s*\|(.+?)\|\s*$/.exec(line);
  if (centerMatch) {
    return (
      <Box key={keyPrefix} style={{ textAlign: 'center', textIndent: 0 }}>
        {parseInline(centerMatch[1], keyPrefix)}
      </Box>
    );
  }

  const listMatch = /^( *)\*\s+(.+)$/.exec(line);
  if (listMatch) {
    const indentLevel = Math.min(4, Math.floor(listMatch[1].length / 2));
    return (
      <Box
        key={keyPrefix}
        style={{
          paddingLeft: `${1.25 + indentLevel * 1.1}em`,
          textIndent: '-0.85em',
        }}
      >
        {'• '}
        {parseInline(listMatch[2], keyPrefix)}
      </Box>
    );
  }

  if (line.length === 0) {
    return <br key={keyPrefix} />;
  }

  return <Box key={keyPrefix}>{parseInline(line, keyPrefix)}</Box>;
}

export function renderFlavorMarkdown(
  text: unknown,
): ReactNode {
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
