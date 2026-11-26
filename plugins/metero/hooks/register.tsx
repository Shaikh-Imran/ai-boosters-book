import { atom, read, update } from 'claude-code'
import type { Register, EngineInterface } from 'claude-code'
import type { Git } from '../types'

const tick = atom({ plugin: 'metero', key: 'tick' } as const, 0)
const git = atom({ plugin: 'metero', key: 'git' } as const, null as Git)

const fmt = (n: number | undefined) =>
  n === undefined ? '?' : n >= 1000 ? `${(n / 1000).toFixed(n >= 100000 ? 0 : 1)}k` : `${n}`

const bar = (pct: number, width = 20) => {
  const filled = Math.max(0, Math.min(width, Math.round((pct / 100) * width)))
  return '█'.repeat(filled) + '░'.repeat(width - filled)
}

// claude-opus-5-5-20260101[1m] -> opus-5.5, claude-haiku-4-5 -> haiku-4.5, claude-3-5-sonnet -> sonnet-3.5
const shortModel = (id: string) => {
  const s = id
    .replace(/\[.*?\]$/, '')
    .replace(/^claude-/, '')
    .replace(/-\d{8}$/, '')
  const m = s.match(/^([a-z]+)-(\d+)(?:-(\d{1,2}))?(?:-|$)/)
  if (m) return m[3] ? `${m[1]}-${m[2]}.${m[3]}` : `${m[1]}-${m[2]}`
  const legacy = s.match(/^(\d+)(?:-(\d+))?-([a-z]+)/)
  if (legacy) return legacy[2] ? `${legacy[3]}-${legacy[1]}.${legacy[2]}` : `${legacy[3]}-${legacy[1]}`
  return s
}

const git$ = async ($: EngineInterface, cwd: string, args: string[]) => {
  const { exitCode, stdout } = await $.process.run(['git', ...args], { cwd, timeoutMs: 3000 })
  return exitCode === 0 ? stdout : null
}

// Branch (short sha on a detached HEAD) and count of uncommitted paths; null outside a repo.
async function readGit($: EngineInterface): Promise<Git> {
  try {
    const cwd = await $.session.cwd()
    const status = await git$($, cwd, ['status', '--porcelain'])
    if (status === null) return null
    let branch = (await git$($, cwd, ['rev-parse', '--abbrev-ref', 'HEAD']))?.trim() ?? ''
    if (!branch || branch === 'HEAD') branch = (await git$($, cwd, ['rev-parse', '--short', 'HEAD']))?.trim() || '?'
    const changes = status.split('\n').filter(l => l.trim()).length
    return { branch, changes }
  } catch {
    return null
  }
}

const bump = ($: EngineInterface) => update($, tick, (n: number) => n + 1)

async function refresh($: EngineInterface) {
  const g = await readGit($)
  await update($, git, () => g)
  await bump($)
}

// Module variables start over on reload; that only restarts the poller.
let mainWorking = false
let poller: { cancel: () => void } | undefined

const LIVE_STATUSES = new Set(['pending', 'running', 'waiting'])

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await refresh($).catch(() => {})
    poller?.cancel()
    // Redraw every 2s while the main turn or any subagent is running, so the
    // meter tracks tokens mid-turn instead of only at turn.complete.
    poller = $.clock.every(2000, () => {
      void (async () => {
        const busy = mainWorking || (await $.agent.list()).some(a => LIVE_STATUSES.has(a.status))
        if (busy) await bump($)
      })().catch(() => {})
    })
    return next(e)
  })

  on('turn.start', async ($, e, next) => {
    if (e.agentId === undefined) mainWorking = true
    return next(e)
  })

  // Each model request of any loop (main or subagent): pass the stream through,
  // then redraw once the response is in and its usage counted.
  on('turn.step', async function* ($, e, next) {
    const r = yield* next(e)
    await bump($).catch(() => {})
    return r
  })

  on('turn.complete', async ($, e, next) => {
    if (e.agentId === undefined) mainWorking = false
    await refresh($).catch(() => {})
    return next(e)
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    await read($, tick)
    const g = await read($, git)
    if (e.props.hasSurvey) return next(e)

    const u = await $.session.usage()
    const { Box, Text } = $.ui.resolve(e)

    // Viewing a subagent's transcript: show that agent's own figures.
    const viewed = e.props.view.agentId
    const agent = viewed ? (await $.agent.list()).find(a => a.id === viewed) : undefined

    let tokens: number | undefined
    let window: number | undefined
    let pct: number
    let model: string
    let cost: number | undefined
    let who = ''
    if (agent) {
      tokens = agent.tokenCount
      window = agent.contextWindowSize
      pct = window ? Math.round((tokens / window) * 100) : 0
      model = shortModel(String(agent.model ?? (await $.session.model())))
      cost = agent.cost?.usd
      who = `└ ${agent.name ?? agent.type} · `
    } else {
      tokens = u.context.tokens
      window = u.context.window
      pct = u.context.percent ?? 0
      model = shortModel(String(await $.session.model()))
      cost = u.cost?.usd
    }
    const color = pct >= 85 ? 'red' : pct >= 60 ? 'yellow' : 'green'

    // Segments after the bar, most important first; on a narrow band the tail
    // is dropped rather than letting each Text wrap inside its own column.
    const segs: string[] = [`${fmt(tokens)}/${fmt(window)} T`, model]
    if (cost !== undefined) segs.push(`$${cost.toFixed(2)}`)
    for (const r of u.rateLimits) segs.push(`${r.kind} ${Math.round(r.percentUsed)}%`)
    if (g) segs.push(`${g.branch}${g.changes ? ` ±${g.changes}` : ''}`)

    const cols = Math.max(20, e.props.bodyColumns)
    const pctText = ` ${pct}%`
    // Bar shrinks from 20 to 8 cells before segments start dropping.
    const room = (barW: number) => cols - who.length - barW - pctText.length
    const fits = (n: number, barW: number) => ` · ${segs.slice(0, n).join(' · ')}`.length <= room(barW)
    let n = segs.length
    let barW = 20
    while (n > 0 && !fits(n, barW)) {
      if (barW > 8) barW = Math.max(8, barW - (` · ${segs.slice(0, n).join(' · ')}`.length - room(barW)))
      else n--
    }
    const tail = n ? ` · ${segs.slice(0, n).join(' · ')}` : ''

    return (
      <Box flexWrap="nowrap">
        {who ? <Text color="cyan" wrap="truncate-end">{who}</Text> : null}
        <Text color={color} wrap="truncate-end">{bar(pct, barW)}{pctText}</Text>
        {tail ? <Text dimColor wrap="truncate-end">{tail}</Text> : null}
      </Box>
    )
  })
}
