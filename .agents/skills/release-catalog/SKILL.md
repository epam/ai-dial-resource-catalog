---
name: release-catalog
description: Prepare and publish a catalog release (validate, check examples, tag, push). Use only when the user asks to release, tag or publish a new catalog version.
---

# Release the catalog

Consumers pin a git ref (`catalog.ref`) of this repository, so a release is an annotated tag on `development`. Tagging and pushing are outward-facing: confirm the version and the target with the user before the push.

## Contract

- **Interactive only.** A release is a tag and a push to the shared repository; a robot never runs it, and `_shared/open-pr.md` does not apply.

## Procedure

1. Be on an up-to-date `development` with a clean tree (`git status`, `git pull --ff-only`).
2. `python scripts/validate.py` and `python scripts/examples.py --check` must both pass. If `--check` reports drift, run `python scripts/examples.py`, commit `examples/` through a normal PR, and start again.
3. Pick the version `vX.Y.Z` (semantic versioning: a removed or renamed resource or an incompatible field change is a major bump; new resources a minor; data fixes a patch). Show the user the commits since the last tag (`git log <last-tag>..HEAD --oneline`) and ask for the version.
4. `git tag -a vX.Y.Z -m "Release vX.Y.Z"`.
5. After the user confirms: `git push origin development --tags`.
6. Report the tag and remind that consumers bump `catalog.ref`.

## Gotchas

- Never move or delete a pushed tag; publish a new patch version instead.
- Do not tag from a feature branch.
