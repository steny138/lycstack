# ADR Format

ADRs live in `docs/adr/`, numbered sequentially: `0001-slug.md`, `0002-slug.md`. For the next number, scan `docs/adr/` for the highest and add one.

## Template

```md
# {Short title of the decision}

{1-3 sentences: the context, what was decided, and why.}
```

An ADR can be a single paragraph. Its value is recording _that_ a decision was made and _why_.

## Optional sections

Add one only when it carries real information:

- **Status** frontmatter (`proposed | accepted | deprecated | superseded by ADR-NNNN`): when decisions get revisited.
- **Considered Options**: when the rejected alternatives are worth remembering.
- **Consequences**: when downstream effects are non-obvious.

## What typically qualifies

- **Architectural shape.** "We're using a monorepo." "The write model is event-sourced; the read model is projected into Postgres."
- **Integration patterns between contexts.** "Ordering and Billing communicate via domain events, not synchronous HTTP."
- **Technology choices that carry lock-in.** Database, message bus, auth provider, deployment target: the ones that would take a quarter to swap out.
- **Boundary and scope decisions.** "Customer data is owned by the Customer context; other contexts reference it by ID only." The explicit no's are as valuable as the yes's.
- **Deliberate deviations from the obvious path.** "Manual SQL instead of an ORM because X." These stop the next engineer from "fixing" something deliberate.
- **Constraints invisible in the code.** "No AWS because of compliance." "Responses under 200ms because of the partner API contract."
- **Non-obvious rejections.** If GraphQL lost to REST for subtle reasons, record it before someone proposes GraphQL again.
