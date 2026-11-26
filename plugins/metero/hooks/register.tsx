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

async function refresh($: EngineInterface) {
  const g = await readGit($)
  await update($, git, () => g)
  await update($, tick, (n: number) => n + 1)
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await refresh($).catch(() => {})
    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    await refresh($).catch(() => {})
    return next(e)
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    await read($, tick)
    const g = await read($, git)
    if (e.props.hasSurvey) return next(e)

    const u = await $.session.usage()
    const model = shortModel(String(await $.session.model()))
    const pct = u.context.percent ?? 0
    const { Box, Text } = $.ui.resolve(e)
    const color = pct >= 85 ? 'red' : pct >= 60 ? 'yellow' : 'green'

    const parts: string[] = []
    if (u.cost) parts.push(`$${u.cost.usd.toFixed(2)}`)
    for (const r of u.rateLimits) parts.push(`${r.kind} ${Math.round(r.percentUsed)}%`)
    if (g) parts.push(`⎇ ${g.branch}${g.changes ? ` ±${g.changes}` : ''}`)

    return (
      <Box>
        <Text color={color}>{bar(pct)} {pct}%</Text>
        <Text dimColor>
          {' '}{fmt(u.context.tokens)}/{fmt(u.context.window)} T · {model}
          {parts.length ? ' · ' + parts.join(' · ') : ''}
        </Text>
      </Box>
    )
  })
}
