# automated-reviews constitution

The existing repository governing sources are [AGENTS.md](../../AGENTS.md), [CONTRIBUTING.md](../../CONTRIBUTING.md), [README.md](../../README.md). Preserve their requirements and acceptance criteria.

Every authorized work unit follows the [shared native Spec Kit workflow](https://github.com/dzackgarza/ai/blob/main/spec-kit/workflows/README.md). The global policy supplies the common constitution defaults and required contribution alignment; the existing repository-specific rules govern the substantive work. The owning issue and its existing feature artifacts retain requirements, dependencies, proofs, tests and delivery evidence. No local copy of the global workflow or Frontier extension is required.

## Sources

The principles below restate these sources. Where a source and this document disagree, the source states the fact and this document is corrected.

| ID | Source |
| --- | --- |
| S1 | [AGENTS.md](../../AGENTS.md) |
| S2 | [README.md](../../README.md) |
| S3 | [ARCHITECTURE.md](../../ARCHITECTURE.md), inspected at 97d2a41 |
| S4 | [policies.md](../../src/automated_reviews/resources/skills/policy-index/references/policies.md), Record Schema |
| S5 | [style-guide-index.md](../../src/automated_reviews/resources/skills/style-guide/references/style-guide-index.md) |
| S6 | [policy_index.py](../../src/automated_reviews/policy_index.py) |
| S7 | [tests/test_policy_index.py](../../tests/test_policy_index.py) |
| S8 | [justfile](../../justfile), [.github/workflows/ambient.yml](../../.github/workflows/ambient.yml) |
| S9 | [CONTRIBUTING.md](../../CONTRIBUTING.md) |
| S10 | [automated-reviews#8](https://github.com/dzackgarza/automated-reviews/issues/8): contradictory discard rules in `reviewing-llm-code` |
| S11 | [automated-reviews#9](https://github.com/dzackgarza/automated-reviews/issues/9): review-skill quality obligations |
| S12 | [automated-reviews#7](https://github.com/dzackgarza/automated-reviews/issues/7): frozen review-calibration experiment |
| S13 | [automated-reviews#4](https://github.com/dzackgarza/automated-reviews/issues/4): repository ledger |

## Core Principles

### A1. This repository is the single owner of the review skills

The canonical review skills are `anti-slop`, `bespoke-software-policy`, `policy-index`, `reviewing-llm-code`, `style-guide` and `test-guidelines`, under `src/automated_reviews/resources/skills/` (S1, S2). The top-level `skills/` directory holds only symlinks to those directories (S1, S2). `just install-skills` publishes them by symlink into `$AI_SKILLS_DIR`: it fails when `AI_SKILLS_DIR` is unset, replaces existing symlinks, and refuses to replace any non-symlink entry (S2, S8). Consumers load the skills through these links, not through copies; a separate copy of a skill body elsewhere is a defect (S3, S10 item 6).

### A2. Each catalogue owns one kind of record

`policies.md` owns every `POLICY.*` record; `style-guide-index.md` owns every `REMEDIATE.*` construction (S1). A policy record carries `Category`, `Rule`, `Invalid local fixes`, `Detection handles` and `Related remediation` (S4). The remediation catalogue holds constructions, not an inverse mapping from policies: it contains no `POLICY.` text (S7).

### A3. The loader enforces the routing invariants

`load_policy_index()` reads both catalogues as package resources into frozen records and raises `PolicyIndexError`, carrying an `error_code`, when (S6, S7):

- a catalogue file is missing (`MISSING_INDEX_FILE`) or contains no records (`EMPTY_SOURCE`);
- a policy lacks a required field (`MISSING_FIELDS`) or detection handles (`INVALID_DETECTION_HANDLES`);
- a policy does not name exactly one remediation, or names one absent from the remediation catalogue (`MISSING_REMEDIATION`);
- a remediation code is duplicated (`DUPLICATE_REMEDIATION`);
- a lookup names an unknown policy or remediation (`UNKNOWN_POLICY`, `UNKNOWN_REMEDIATION`).

Every remediation is owned by at least one policy: the set of remediation codes equals the set of codes the policies name (S7). A catalogue edit that breaks any of these is rejected by the loader, not repaired by a fallback.

### A4. Paths on `main` are a public interface

Other repositories link to the policy documents by their path on `main`, so a move or rename breaks those links (S1). `dzackgarza/ai-review-ci` imports `automated_reviews.policy_index` for its deterministic detectors (S1, S2). A change to a catalogue path, a record identifier, the loader's public functions (`load_policy_index`, `canonical_route`, `skills_root`, `skills_path`, S3) or their error codes is a change to that interface, and is made only together with its consumers.

### A5. A design-choice signal protects the feature, never its implementation

A named feature, external integration, narrow scope, unusual coupling or deliberate constraint protects the user's requested behavior from unsolicited product critique. It does not establish that the user chose the mechanism that implements it; implementation ownership is still reviewed against the bridge-burning policies, and an unnecessary custom engine is still a finding (S10). The `reviewing-llm-code` skill states this at its design-choice checklist, and at 909e1e4 still contradicts it in two later "Drop it" / "Do not critique it" passages; that contradiction is open defect S10, whose "Exact intended behavior" section is the specification for the correction. Until it is corrected, the feature/implementation rule above governs.

### A6. Skill quality is measured, not asserted

A rule written into a skill is not evidence that reviews follow it (S11). The obligations in S11 are open: an evaluation runner and a measured slop-framing variant (precision above 0.494 at recall at least 0.95 on the 123-thread ground truth pinned at ai-review-ci a345347), the three gates for a slop finding, the four reviewer behaviors, no policy-contradicting remedies, and the conditional evidence rule. No skill change is described as improving review quality without that measurement.

### A7. Frozen experimental evidence stays frozen

The review-calibration fixture, answer key, scorer and ledger are an immutable historical record in the archived repository at bb177049 (S12). A regression built from that fixture has its own substantive-match scorer beside the frozen scorer and never replaces it; its runs use the S11 evaluation runner and start no new paid experiment (S12).

### A8. Planning lives in issues

Every open issue for planned work is reachable from the ledger S13. Completion of an issue is shown by its stated completion evidence, not by a status note.

### A9. Contribution lessons

Each recorded policy in [CONTRIBUTING.md](../../CONTRIBUTING.md) is a class of mistake with a stable identifier, a category, a bad contribution and its good replacement (S9).

## Engineering defaults particular to this repository

### E1. Test tiers

The commit and push tiers are the central syntax checks (`ai-review-ci local-check --scope staged|push`); the CI tier is the central Python profile (`test-ci`); `ambient` runs the scheduled whole-tree audit (S8). The behavioral suite is `tests/test_policy_index.py`, run by pytest; `just test-file <file> [case]` runs one file or case through `ai-test-focus` (S8).

### E2. Feedback loop

The development feedback loop, its current state and its unmet requirements are specified in [specs/000-feedback-loop/spec.md](../../specs/000-feedback-loop/spec.md).

## Governance

This constitution restates the sources above; it adds no requirement they do not state. An amendment cites its source, bumps the version and updates the date.

**Version**: 1.0.0 | **Ratified**: 2026-12-12 | **Last Amended**: 2026-12-12
