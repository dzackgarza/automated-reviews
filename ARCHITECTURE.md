# automated-reviews: source architecture

Inspected commit: [`97d2a41b4c87d18902ee0a3422e2b1d00fd067a1`](https://github.com/dzackgarza/automated-reviews/tree/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1). Inspection date: **2026-12-11**.

automated-reviews packages authored review/testing/style skills and a deterministic policy-to-remediation resolver. The Python parser reads two canonical Markdown catalogs into typed records. Skill installation links those packaged resources into a configured skill vault. Bundled browser-testing examples and a server-lifecycle helper are executable support tools; the repository is not itself a hosted review agent or detector service.

This document describes the checked-in implementation and configuration. The canonical model is [model.c4](docs/architecture/model.c4); [rendered views](docs/architecture/README.md), [native JSON](docs/architecture/model.json), and the [tracked source census](docs/architecture/source-files.csv) accompany it.

## Entrypoints and implemented scope

The package exposes Python functions, not a declared console script: `load_policy_index`, `canonical_route`, `skills_root` and `skills_path`. The two fixed catalogs are package resources. [src/automated_reviews/policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py); [pyproject.toml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/pyproject.toml)

Operational entrypoints are `just install-skills`, quality recipes and the optional browser helper scripts. Installation is symlink publication, not copying separate skill bodies. [justfile](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/justfile); [src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py)

## Subsystems and ownership

Each element below has a semantic responsibility. Multiple elements may cite one large implementation file; the census assigns that file one primary owner, while the model records its internal responsibilities and calls.

### `project.resolver` — Policy parser and route resolver

Parses POLICY heading blocks and REMEDIATE table rows into frozen Pydantic records. Requires policy fields and one remediation code, validates referenced remediation existence, and exposes load_policy_index/canonical_route with machine-readable errors. Runtime loading fixes the two packaged source paths.

Implementation: [src/automated_reviews/policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py).

### `project.catalogs` — Canonical policy and remediation catalogs

Policy records own the rule, category, detection handles and canonical remediation edge. Style-guide tables own remediation constructions; the resolver reads both authored Markdown files at runtime. These are executable-data inputs, not generated scan findings.

Implementation: [src/automated_reviews/resources/skills/policy-index/references/policies.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/policy-index/references/policies.md); [src/automated_reviews/resources/skills/style-guide/references/style-guide-index.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/style-guide/references/style-guide-index.md); [src/automated_reviews/policy_index.py#L192-L219](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py#L192-L219).

### `project.skills` — Packaged agent instruction library

Contains the six canonical skill families and their linked reference/card resources. They are consumed as instructions by an external agent; this package does not execute the prose as a workflow engine.

Implementation: [src/automated_reviews/resources/skills/policy-index/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/policy-index/SKILL.md); [src/automated_reviews/resources/skills/style-guide/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/style-guide/SKILL.md).

### `project.skills.review` — Review and structural-debt guidance

reviewing-llm-code, anti-slop and bespoke-software-policy provide review procedures, pattern catalogs, source-policy routing and prose/code review boundaries. These texts reference other skills by links; external referenced skills are not bundled Python dependencies.

Implementation: [src/automated_reviews/resources/skills/reviewing-llm-code/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/reviewing-llm-code/SKILL.md); [src/automated_reviews/resources/skills/anti-slop/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/anti-slop/SKILL.md); [src/automated_reviews/resources/skills/bespoke-software-policy/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/bespoke-software-policy/SKILL.md).

### `project.skills.constructions` — Language and construction guidance

style-guide routes to Python, TypeScript/Bun, Bash and Sage guidance and construction cards. The policy-index skill supplies policy identity and remediation routing references, which the parser interprets separately.

Implementation: [src/automated_reviews/resources/skills/style-guide/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/style-guide/SKILL.md); [src/automated_reviews/resources/skills/policy-index/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/policy-index/SKILL.md).

### `project.skills.testing` — Test-quality guidance and references

test-guidelines defines test/proof guidance and links cleanup, property-based testing and browser-testing material. Its prose resources are distinct from the executable helper scripts.

Implementation: [src/automated_reviews/resources/skills/test-guidelines/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/SKILL.md).

### `project.browser_helpers` — Server lifecycle and Playwright examples

with_server.py starts configured shell server commands, polls each TCP port, runs a selected command, then terminates/kills child server processes in finally. Example scripts use Playwright for DOM discovery/screenshots, console capture and file-URL HTML automation. These run only when explicitly invoked.

Implementation: [src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/console_logging.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/console_logging.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/static_html_automation.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/static_html_automation.py).

### `project.install` — Skill linking and package build

uv_build packages automated_reviews and its resources. Top-level skills entries are symlinks to canonical resource directories. install-skills requires AI_SKILLS_DIR and creates/replaces symlinks while rejecting existing non-symlink destinations; QC recipes and scheduled ambient workflow delegate to ai-review-ci.

Implementation: [pyproject.toml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/pyproject.toml); [justfile](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/justfile); [.github/workflows/ambient.yml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/.github/workflows/ambient.yml).

### `project.tests` — Policy contract tests

Tests exercise canonical catalog loading and policy/remediation route validation, including malformed and missing metadata cases.

Implementation: [tests/test_policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/tests/test_policy_index.py).

### `project.workflow` — Installed development scaffolding

Spec Kit scripts/templates/integration metadata support development of these packaged resources.

Implementation: [.specify/scripts/bash/common.sh](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/.specify/scripts/bash/common.sh); [.specify/integration.json](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/.specify/integration.json).

## Runtime and data flows

### Policy → remediation route

The resolver reads the canonical policy and remediation Markdown sources, parses typed records, checks required metadata and referenced remediation codes, and returns a PolicyRoute for the requested policy. It raises a classified PolicyIndexError when loading/lookup fails. [src/automated_reviews/policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py)

### Skill distribution

uv_build packages the resource tree. Top-level skill symlinks point at canonical directories, and install-skills links those entries into AI_SKILLS_DIR after rejecting conflicting ordinary files/directories. [pyproject.toml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/pyproject.toml); [justfile](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/justfile)

### Browser support lifecycle

The server wrapper starts each configured command, waits on its corresponding TCP port, runs the supplied command and cleans up server processes. The three separate examples delegate browser operations to Playwright; they are not invoked by the policy resolver. [src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py)

### Verified interfaces

| Source → destination | Actual interface and evidence |
| --- | --- |
| `project.resolver` → `project.catalogs` | Loads and validates canonical routes. load_policy_index fixes policies.md and style-guide-index.md paths; load_policy_index_from_paths validates references. [src/automated_reviews/policy_index.py#L192-L219](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py#L192-L219) |
| `project.install` → `project.skills` | Publishes the canonical skill directories as links. install-skills iterates top-level skills/* and ln -snf to AI_SKILLS_DIR after checking destination type. [justfile](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/justfile) |
| `project.skills` → `agents` | Supplies agent instruction resources. The resource SKILL.md frontmatter names the consumable skills; skills_root/skills_path expose the canonical package tree. [src/automated_reviews/policy_index.py#L95-L102](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py#L95-L102); [src/automated_reviews/resources/skills/reviewing-llm-code/SKILL.md](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/reviewing-llm-code/SKILL.md) |
| `project.browser_helpers` → `playwright` | Calls browser automation APIs. Examples import sync_playwright, launch Chromium, navigate and collect DOM/console/screenshots. [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/console_logging.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/console_logging.py) |
| `project.browser_helpers` → `commands` | Starts servers and runs the supplied test command. with_server.main invokes Popen(shell=True), polls localhost ports and runs args.command; finally cleans up. [src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py) |
| `project.install` → `qc` | Delegates local and scheduled quality checks. Just calls ai-review-ci local-check/shared python.just; ambient workflow uses _qc.yml. [justfile](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/justfile); [.github/workflows/ambient.yml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/.github/workflows/ambient.yml) |

## Persistence, configuration, and lifecycle

Canonical state is authored Markdown packaged with source. Resolver records are in-memory immutable Pydantic objects; there is no database, job queue or authentication service. Browser examples write screenshots/console logs under /tmp when invoked. [src/automated_reviews/policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/console_logging.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/console_logging.py); [src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/references/webapp-testing/element_discovery.py)

## External delegation and inherited behavior

Review judgments and detector execution belong to external consumers. This repository supplies the rule/construction resources and deterministic route parsing. Playwright/browser behavior and the chosen server/test commands are external execution boundaries. [src/automated_reviews/policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/policy_index.py); [src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/src/automated_reviews/resources/skills/test-guidelines/scripts/with_server.py); [pyproject.toml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/pyproject.toml)

## Build, test, and deployment ownership

uv_build packages the library; pytest tests the parser and catalog contract. The optional webapp-testing dependency enables browser examples. Local and ambient quality gates delegate to ai-review-ci; no live browser/server process was started for this map. [pyproject.toml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/pyproject.toml); [tests/test_policy_index.py](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/tests/test_policy_index.py); [justfile](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/justfile); [.github/workflows/ambient.yml](https://github.com/dzackgarza/automated-reviews/blob/97d2a41b4c87d18902ee0a3422e2b1d00fd067a1/.github/workflows/ambient.yml)

## Source coverage

The pinned tracked tree contains **112 paths**. The source census contains **109 implementation, configuration, build, test, and runtime-content paths**. The remaining **3 paths** are classified explicitly below. Counts come from the complete tracked tree before source filtering; this is ownership coverage, not a claim that every line was executed or individually inspected.

| Included role | Paths |
| --- | ---: |
| authored-instructions | 57 |
| build-configuration | 4 |
| dependency-lock | 1 |
| executable-example | 4 |
| implementation | 2 |
| inherited-development-tooling | 30 |
| integration-symlink | 6 |
| runtime-resource | 2 |
| test | 2 |
| typing-marker | 1 |

| Excluded path or prefix/pattern | Paths | Classification and reason |
| --- | ---: | --- |
| `Root prose` | 3 | documentation: Repository prose; runtime resources are counted separately. |

The census pins each tracked blob and assigns one fully qualified model owner. Generated implementation remains included with its own role. External libraries and services are boundary elements, not counted as repository-owned source. Historical issue discussions, pull-request discussion, complaints, and earlier audits were not used as architectural evidence.

## Regenerating the standard views

From the repository root:

```bash
npx --yes likec4@1.61.1 validate --max-warnings 0 docs/architecture
npx --yes likec4@1.61.1 export markdown docs/architecture
npx --yes likec4@1.61.1 export json --pretty --skip-layout -o docs/architecture/model.json docs/architecture
```

Validation for this documentation change checks the LikeC4 model and its exports. No application workload or live service operation is needed to regenerate these views.
