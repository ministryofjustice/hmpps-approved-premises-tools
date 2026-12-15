---
name: form-change
description: Implement a form or page change from a description, ticket, or designs using existing repository patterns.
disable-model-invocation: true
---

# Form change

Help the developer implement a form or page change using the description,
ticket, designs, screenshots or other material provided. If no change has
been described, ask for a brief description and any available ticket or design.

## Understand the change

1. Read the supplied material and the affected repository's instructions.
   Check its branch and working-tree status and preserve existing changes. If
   material cannot be accessed, say so and ask for the relevant content rather
   than guessing.
2. Trace the affected journey and inspect comparable pages before changing
   code. As relevant, inspect routes, controllers, templates, validation,
   services, API contracts, navigation and tests, including add and edit flows.
3. Identify missing or conflicting details that would affect behaviour or
   scope, including fields, conditional display, errors, existing values,
   saving, navigation and API support. Do not infer validation, navigation or
   persistence from screenshots or invent business rules.
4. Group consequential missing questions together and wait for answers before
   deciding those gaps. Remember answers; if a necessary detail remains
   unavailable, pause the affected work and explain what is needed instead of
   repeatedly asking. Proceed with independent work only where safe.
5. Briefly summarise the intended change and reasonable assumptions. If the
   requirements are clear, proceed without an extra confirmation.

## Implement

- Follow the current repository's patterns and comparable flows. Reuse existing
  helpers, validation and components where appropriate; avoid unrelated changes,
  abstractions and dependencies.
- Consider accessibility, including labels, hints, keyboard use and error
  summaries. Retain entered input on validation errors and handle failures
  explicitly, following existing patterns.
- Keep affected routes, data mapping, API contracts and add/edit flows
  consistent. Explain missing capabilities or other blockers rather than
  silently changing the requirements.
- Add or update focused tests for changed behaviour and important edge cases.
  Update directly affected documentation when needed.

## Validate and report

Run the smallest relevant tests and checks, including typecheck and lint where
applicable, using the repository's documented commands. Report what was
implemented, what was blocked, and what was not verified. State the checks run
and their results, assumptions, and any visual or accessibility review still
needed. Do not claim a check was completed unless it was actually performed.
