# Feature Specification: Development feedback loop

**Feature Branch**: `000-feedback-loop`
**Created**: 2026-12-12
**Status**: Draft (records the measured current state; unmet requirements are marked)
**Input**: Global Spec Kit constitution defaults (feedback-loop spec, test tiers,
feedback cadence, timing history) applied to this repository's `justfile`,
`pyproject.toml` and workflows.

This is the one specification of how a change to automated-reviews is
exercised while it is being made, and the only one that states timing.

## Current state (measured at 909e1e4)

| Recipe | Visibility | What it runs |
| --- | --- | --- |
| `test-file file case=""` | public | `ai-test-focus --runner pytest --file <file> [--case <case>]` |
| `test-commit` | private | `ai-review-ci local-check --scope staged`: syntax checks of staged files |
| `test-push` | private | `ai-review-ci local-check --scope push`: syntax checks of outgoing files |
| `test-ci` | private | central `python.just test-ci` |
| `ambient` | private | central scheduled whole-tree audit (semgrep and debt scans) |
| `install-skills` | private | symlinks each `skills/*` entry into `$AI_SKILLS_DIR` |

The behavioral suite is `tests/test_policy_index.py`: 11 tests of the policy
loader, its routing invariants and its error codes. `uv run pytest -q` passed
all 11 in 0.31 s at 909e1e4. The suite reads only the packaged catalogues and
temporary files; it needs no network. The browser-testing example scripts
under `test-guidelines` need the optional `webapp-testing` extra
(Playwright) and are not part of the suite.

Workflows: `ambient.yml` runs the central ambient tier daily at 07:00 UTC and
on manual dispatch. No workflow runs the test suite on a push to `main`.

## User Scenarios & Testing

### User Story 1 - Exercise one loader behavior while editing (Priority: P1)

A contributor changing a catalogue or the loader runs the file or case that
covers it and gets a pass/fail answer with a log, without network access.

**Independent Test**: `just test-file tests/test_policy_index.py
test_every_remediation_route_is_owned_by_a_policy_record` runs one case.

**Acceptance Scenarios**:

1. **Given** a synced environment, **When** the contributor runs
   `just test-file <file> [case]`, **Then** only that file or case runs and
   the result and log location are reported.
2. **Given** a catalogue edit that leaves a policy without exactly one
   existing remediation, **When** the suite runs, **Then** it fails with
   `PolicyIndexError` and the matching `error_code`.

### User Story 2 - Hooks gate only what is leaving (Priority: P1)

**Independent Test**: stage a Python file with a syntax error and run
`just test-commit`; the commit tier rejects it naming the file.

### User Story 3 - The complete suite runs at a declared boundary (Priority: P1)

**Independent Test**: push a commit to `main` that breaks a policy record; a
workflow run on that commit fails.

## Requirements

- **FR-001**: A public focused recipe MUST run one file or case through the
  shared focused runner. *Current state: met (`test-file`).*
- **FR-002**: The suite MUST run offline against the packaged catalogues.
  *Current state: met.*
- **FR-003**: `test-commit` and `test-push` MUST check only staged and
  outgoing files and MUST NOT install, build or run the suite. *Current
  state: met.*
- **FR-004**: The complete suite MUST run at a declared CI boundary for every
  change to `main`, because `dzackgarza/ai-review-ci` imports the loader and
  other repositories link to the catalogues on `main`. *Current state: not
  met. Work lands directly on `main`; the only workflow, `ambient.yml`, runs
  the scheduled whole-tree audit, not the suite.*
- **FR-005**: A catalogue path, record identifier, public loader function or
  error code MUST NOT change without a change to its consumers in the same
  delivery (constitution A4). *Current state: no automated check; the suite
  covers the invariants of the catalogues, not the consumers' links.*
- **FR-006**: Timing history of focused runs and hooks MUST be kept where the
  global default says it ships with the repository. *Current state: not met;
  the shared runner keeps logs and hook timing under the Git common
  directory, out of Git. The conflict between the global default and the
  central implementation is
  [dzackgarza/ai#84](https://github.com/dzackgarza/ai/issues/84).*

## Success Criteria

- **SC-001**: Any one test file or case runs offline with a single public
  command.
- **SC-002**: No hook runs the suite or an install.
- **SC-003**: A broken policy record pushed to `main` fails a workflow run
  (not met while FR-004 is not met).

## Assumptions

- Measuring review quality (automated-reviews#9) is separate from this loop:
  it needs model runs and an evaluation runner, and is not part of the
  focused, hook or CI tiers.
