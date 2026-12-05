ai_review_ci_schema_version := "1"
ai_review_ci_profile := "python"
ai_review_ci_ref := "main"
ai_review_ci_release_channel := "main"
ai_review_ci_workflow_template_version := "1"
ai_review_ci_local_delegation := "global-justfile"
ai_review_ci_default_branch := "main"
[doc("List available recipes.")]
[private]
default:
    @just --list

[doc("Check staged-file syntax through the central implementation.")]
[private]
test-commit:
    @ai-review-ci local-check --scope staged

[doc("Check outgoing-file syntax through the central implementation.")]
[private]
test-push:
    @ai-review-ci local-check --scope push

[doc("Run CI acceptance QC through the central implementation.")]
[private]
test-ci:
    @just -f ~/ai-review-ci/justfiles/python.just -d . test-ci

[doc("Link the review-facing skills into the configured skill vault.")]
[private]
install-skills:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ "${AI_SKILLS_DIR+x}" != x ]]; then
        echo "ERROR: AI_SKILLS_DIR must be set."
        exit 1
    fi
    mkdir -p "$AI_SKILLS_DIR"
    for skill in "{{ justfile_directory() }}"/skills/*; do
        name="$(basename "$skill")"
        target="$AI_SKILLS_DIR/$name"
        if [[ -e "$target" && ! -L "$target" ]]; then
            echo "ERROR: refusing to replace non-symlink skill: $target"
            exit 1
        fi
        ln -snf "$skill" "$target"
    done

[doc("Run the scheduled whole-tree audit (semgrep and debt scans) through the central implementation.")]
[private]
ambient:
    @just -f ~/ai-review-ci/justfiles/python.just -d . ambient

[doc("Run one test file or an exact case in that file.")]
test-file file case="":
    @ai-test-focus --runner pytest --file {{quote(file)}} {{if case == "" { "" } else { "--case " + quote(case) }}}
