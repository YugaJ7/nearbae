# 0001. Record architecture decisions

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
NEARBAE_SPEC (`docs/SPEC.md`) §0.2 requires that any answer not in the spec, and any place where current docs contradict the spec, be recorded. Without a written log, decisions made in chat are lost between sessions and agents.

## Decision
We record every significant decision as an ADR in `docs/adr/NNNN-kebab-title.md`, in Michael Nygard format: Status, Date, Context, Decision, Consequences, Alternatives considered, Sources. ADRs are immutable once accepted. A change is a new ADR that marks the old one `Superseded by NNNN`. `docs/adr/README.md` is the index. **Where an ADR contradicts `docs/SPEC.md`, the ADR wins**, and the ADR names the spec section it overrides.

## Consequences
- Reviewers (`spec-guardian`) check changes against the spec **plus** the ADRs.
- A short extra step every time a decision is made.

## Alternatives considered
- Editing the spec in place: this loses the history and the reasoning.
- A wiki: it lives outside the repo, isn't reviewed in PRs, and isn't available to agents.

## Sources
- https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions
