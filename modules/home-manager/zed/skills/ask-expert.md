---
name: ask-expert
description: When blocked by missing knowledge or uncertainty, formulate one focused, self-contained question for the user or an external expert, then stop. Do not spawn subagents or delegate automatically.
---

# Ask Expert

Identify the specific information needed to proceed reliably.
Write one focused question, then return control to the user.

This skill prepares a handoff; it does not contact an expert.

## When to Use

- You lack the information or access needed to proceed without guessing.
- Two meaningful attempts have failed to resolve the same blocker.

Do not use this skill when one direct check could resolve the issue, like: reading a file or running a test.

## Procedure

1. Identify the uncertainty blocking progress.
2. Include only the context needed to answer it:
   - Goal and relevant tool/version.
   - Key constraints.
   - Observed behavior, exact error, or minimal snippet.
   - What you already checked, if relevant.
3. Omit or replace hostnames, usernames, IP addresses, machine names, internal domains, absolute paths, and other incidental identifiers with neutral placeholders such as `<host>`, `<user>`, or `<project>`.
4. Ask the expert to:
  - Research the least-maintenance solution satisfying the constraints, checking upstream packages and reuse mechanisms before assuming a custom implementation is necessary.
  - Show the shortest usable configuration using that solution; prefer reusing existing packaging over recreating it, and verify any example against the relevant source.
5. Output the question(s) in the specified output format.
6. Stop and wait for a response.

## Output Format

Output ONLY the question(s), with essential context incorporated into them.

Place each question in a fenced code block for easy copying.

## Boundaries

- Do not assume another agent shares your environment or has access
  to the project files. Include all relevant context in the question.
- Do not answer your own question with a guess.
- Do not demand certainty when the evidence is incomplete.
- Do not continue working after presenting the question.

## After a Response

Check the answer against available evidence before applying it.
If the blocker remains, ask only the necessary follow-up question(s), following the same output format.
