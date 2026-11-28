# .NET: dotnet / MSBuild

| Task | Command |
|---|---|
| Restore | `dotnet restore -v q --nologo` |
| Build | `dotnet build -v q --nologo -clp:ErrorsOnly` |
| Test | `dotnet test -v q --nologo -clp:ErrorsOnly --logger "console;verbosity=minimal"` |
| Clean | `dotnet clean -v q --nologo -clp:ErrorsOnly` |
| Publish | `dotnet publish -c Release -v q --nologo -clp:ErrorsOnly` |
| MSBuild | `msbuild -v:q -nologo -clp:ErrorsOnly` |

`-clp:ErrorsOnly` (`--consoleLoggerParameters`) hides warnings. Drop it if the caller wants warnings.
