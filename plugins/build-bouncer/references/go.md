# Go

| Task | Command |
|---|---|
| Build | `go build ./...` |
| Test | `go test ./... 2>&1 | grep -vE '^(ok|\?)\s'` (hides passing and no-test packages) |
| Vet | `go vet ./...` |
| Clean | `go clean -cache -testcache` (or `go clean ./...` for build outputs only) |
| Deps | `go mod download` |

Read `${PIPESTATUS[0]}` for the verdict, not the `grep` exit code.
