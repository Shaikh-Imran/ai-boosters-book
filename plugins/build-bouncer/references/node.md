# Node: npm / yarn / pnpm / bun

Pick the package manager from the lockfile: `package-lock.json` → npm, `yarn.lock` → yarn, `pnpm-lock.yaml` → pnpm, `bun.lockb`/`bun.lock` → bun.

| Task | Command |
|---|---|
| Install | `npm ci --loglevel=error --no-audit --no-fund` |
| Build | `npm run build --silent` |
| Test | `npm test --silent` (add `-- --silent` for Jest, `-- --reporter=dot` for Vitest/Mocha) |
| Clean | `npm run clean --silent` (if the script exists) |
| yarn | `yarn install --silent`, `yarn build --silent`, `yarn test --silent` (Yarn v1; omit `--silent` on Yarn v2+) |
| pnpm | `pnpm install --reporter=silent`, `pnpm run --silent build`, `pnpm run --silent test` |
| bun | `bun install --silent`, `bun run --silent build`, `bun test --dots` |
| tsc | `npx tsc --noEmit --pretty false` (prints errors only) |