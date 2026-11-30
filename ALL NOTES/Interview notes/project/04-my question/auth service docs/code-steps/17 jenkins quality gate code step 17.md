# 17 Jenkins Quality Gate Code Step 17

This step adds an enterprise-style Jenkins pipeline and coverage gate.

## 1) JaCoCo coverage enforcement in Maven

Updated:
- `services/auth-service/pom.xml`

Added:
- `jacoco-maven-plugin` with:
  - `prepare-agent`
  - `report` (verify phase)
  - `check` (verify phase)
- minimum line coverage gate:
  - `coverage.minimum.line.ratio = 0.70`

Result:
- `mvn clean verify` fails if line coverage is below 70%.

## 2) Jenkins pipeline file

Added:
- `sri bank/Jenkinsfile`

Pipeline stages:
1. Checkout
2. Build, Test, Coverage Gate
3. SonarQube (optional placeholder stage)

Post actions:
- publish JUnit reports
- archive JaCoCo HTML artifacts

## 3) Parameters

- `RUN_INTEGRATION_TESTS` (default true)
- `SONAR_ENABLED` (default false)

## 4) Why this matters

- Converts local quality checks into mandatory CI gate.
- Standard enterprise pattern: build fails early on test/coverage regressions.
