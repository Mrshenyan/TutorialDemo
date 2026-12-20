import { uri } from '@kit.ArkTS'

// Event id used by EntryAbility and ch63 pages to pass a parsed deep link
// inside the same process. Keep it in this module so both sides share one id.
export const CH63_OPEN_EVENT: string = 'ch63.applinking.open'

// Explicit class instead of an object literal: safe under ArkTS strict mode.
// target is a router url, source is 'custom-scheme' / 'app-linking' / 'invalid'.
export class Ch63LinkResult {
  target: string
  params: Record<string, Object>
  source: string
  raw: string

  constructor(target: string, params: Record<string, Object>, source: string, raw: string) {
    this.target = target
    this.params = params
    this.source = source
    this.raw = raw
  }
}

const MAX_LINK_LENGTH: number = 2048
const MAX_QUERY_LENGTH: number = 64
const MAX_KEY_LENGTH: number = 32
const QUERY_PATTERN: RegExp = /^[A-Za-z0-9_.:-]*$/

const CUSTOM_PREFIX: string = 'tutorial://cc.dev/chapter/'
const APP_LINK_PREFIX: string = 'https://cc.example.com/chapter/'

function emptyParams(): Record<string, Object> {
  const result: Record<string, Object> = {}
  return result
}

function emptyResult(raw: string, source: string): Ch63LinkResult {
  return new Ch63LinkResult('', emptyParams(), source, raw)
}

// Chapter id -> registered page. Unknown ids are rejected by returning ''.
function chapterTarget(tail: string): string {
  let id: string = tail
  if (id.endsWith('/')) {
    id = id.substring(0, id.length - 1)
  }
  if (id.indexOf('/') >= 0) {
    return ''
  }
  if (id === '61') {
    return 'pages/ch61/Index'
  }
  if (id === '62') {
    return 'pages/ch62/Index'
  }
  if (id === '63') {
    return 'pages/ch63/Ch63Receive'
  }
  return ''
}

// Read one query value with length and character-set checks.
// Returns '' for missing, oversized or unexpected values.
export function safeQuery(raw: string, key: string): string {
  if (raw.length === 0 || raw.length > MAX_LINK_LENGTH) {
    return ''
  }
  if (key.length === 0 || key.length > MAX_KEY_LENGTH) {
    return ''
  }
  try {
    const parsed: uri.URI = new uri.URI(raw)
    const value: string = parsed.getQueryValue(key)
    if (value.length === 0 || value.length > MAX_QUERY_LENGTH) {
      return ''
    }
    if (!QUERY_PATTERN.test(value)) {
      return ''
    }
    return value
  } catch (error) {
    return ''
  }
}

// Parse a trusted-prefix deep link. No URLSearchParams: use uri.URI instead.
// Only three chapter paths are mapped; everything else gets an empty target.
export function parseLink(raw: string): Ch63LinkResult {
  if (raw.length === 0 || raw.length > MAX_LINK_LENGTH) {
    return emptyResult(raw, 'invalid')
  }

  let body: string = raw
  const hashIndex: number = body.indexOf('#')
  if (hashIndex >= 0) {
    body = body.substring(0, hashIndex)
  }
  const queryIndex: number = body.indexOf('?')
  const base: string = queryIndex >= 0 ? body.substring(0, queryIndex) : body

  let source: string = ''
  let tail: string = ''
  if (base.startsWith(CUSTOM_PREFIX)) {
    source = 'custom-scheme'
    tail = base.substring(CUSTOM_PREFIX.length)
  } else if (base.startsWith(APP_LINK_PREFIX)) {
    source = 'app-linking'
    tail = base.substring(APP_LINK_PREFIX.length)
  } else {
    return emptyResult(raw, 'untrusted')
  }

  const target: string = chapterTarget(tail)
  if (target.length === 0) {
    return new Ch63LinkResult('', emptyParams(), source, raw)
  }

  const params: Record<string, Object> = emptyParams()
  const issue: string = safeQuery(raw, 'issue')
  if (issue.length > 0) {
    params['issue'] = issue
  }
  const from: string = safeQuery(raw, 'from')
  if (from.length > 0) {
    params['from'] = from
  }
  const token: string = safeQuery(raw, 'token')
  if (token.length > 0) {
    params['token'] = token
  }
  return new Ch63LinkResult(target, params, source, raw)
}
