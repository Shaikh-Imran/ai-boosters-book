# Java / Kotlin: Maven and Gradle

Use `./mvnw` or `./gradlew` when the project has one.

## Maven

| Task | Command |
|---|---|
| Build | `mvn -q -B -ntp package -DskipTests` |
| Test | `mvn -q -B -ntp test` |
| Verify / install | `mvn -q -B -ntp verify` / `mvn -q -B -ntp install` |
| Clean | `mvn -q -B -ntp clean` |

`-q` prints errors only, `-B` turns off color, `-ntp` hides transfer logs. Failing tests are still reported. For full test output, read `target/surefire-reports/*.txt` for the failed classes only.

## Gradle

| Task | Command |
|---|---|
| Build | `./gradlew build -q --console=plain -x test` |
| Test | `./gradlew test -q --console=plain` |
| Clean | `./gradlew clean -q --console=plain` |
| Assemble | `./gradlew assemble -q --console=plain` |

`-q` prints errors only. Failing tests appear in the error output. Details are in `build/reports/tests/` and `build/test-results/`.
