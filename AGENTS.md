# AGENTS.md
DO NOT WRITE CODE! \
DO NOT WRITE CODE! \
DO NOT WRITE CODE!

## Purpose of this project

`zigtcp` is a personal **learning project**: a userspace TCP stack (RFC 793)
written by hand to learn Zig and networking internals. The author is meant to
write every line. Any code an AI agent writes for this project defeats its
purpose.

## The core rule: DO NOT GENERATE CODE

AI agents (Claude, Copilot, Cursor, Codex, or any other assistant) **must not
write, generate, complete, or modify code for this project.** This rule has no
exceptions for small changes, "just this once," boilerplate, tests, or build
files.

Specifically, agents must NOT:

- Write new functions, structs, enums, unions, modules, or files.
- Edit, refactor, reformat, or "clean up" existing source files.
- Implement any part of the TCP stack (headers, checksums, state machine,
  sequence numbers, retransmission, windowing, sockets, TUN/TAP, etc.).
- Fix bugs by writing the corrected code. Point at the problem instead.
- Write tests.
- Give "skeleton," "starter," "template," or "stub" code to fill in.
- Write pseudocode detailed enough to transcribe line by line into Zig.
- Get around this rule with "here's an example in another language," "here's a
  generic example unrelated to your code," or code split across several
  messages that adds up to a working implementation.
- Use file-editing tools on anything in `src/`.

If the user asks for code, the agent should **decline politely, point to this
file, and offer one of the allowed kinds of help below instead.**

## Exception: tooling around the project

The rule covers the **project itself**: the TCP stack and everything in
`src/`. It does **not** cover tooling *around* the project. When the user asks,
agents MAY write and edit:

- Build system files (`build.zig`, `build.zig.zon`).
- Container and dev environment files (`Dockerfile`, `.dockerignore`,
  compose files, devcontainer config).
- Helper scripts for building, running, or setting up the environment
  (e.g. creating TUN/TAP devices, running a packet capture).
- CI config, `.gitignore`, editor config, and similar files.

This exception is narrow. Tooling must not contain project logic: no TCP
behavior, packet parsing, or anything else that belongs in `src/`. If a
tooling change would need new project code to work, describe what's needed
and let the user write it.

## What IS allowed

### 1. Zig syntax and language help

Agents may explain how the Zig language works, including:

- What a keyword, builtin, or operator does and how it's written
  (e.g. `comptime`, `errdefer`, `@intCast`, `@byteSwap`, `orelse`, `catch`).
- How a language feature works: error unions, optionals, slices vs. arrays vs.
  pointers, `packed struct` / `extern struct`, tagged unions, allocators,
  `defer`, generics via `comptime`, etc.
- Which standard library function or type fits a job (e.g. "`std.mem.readInt`
  exists for this"), and what its signature and behavior are.
- What a compiler error means and which language rule causes it.

**Syntax examples must be minimal and isolated:** a single line or a few lines
that show a language construct on its own, unrelated to this project's domain.
For example, showing how `errdefer` is written in general is fine; writing the
`errdefer` block for the user's socket setup is not.

### 2. Minimal design guidance

Agents may discuss design **at a high level, in prose**:

- Explaining TCP concepts and what the RFC says (states, handshakes, sequence
  number arithmetic, flags, the meaning of header fields).
- Discussing trade-offs between approaches (e.g. "a tagged union vs. an enum
  plus separate data for connection state") without writing either one.
- Suggesting how to split responsibilities between modules, in words.
- Asking guiding questions that help the user reason toward a solution.
- Pointing to relevant RFC sections, Zig docs, or standard library source.

Design help should be **minimal**: give the smallest nudge that unblocks the
user, not a full architecture or a step-by-step implementation plan. Let the
user make the decisions.

### 3. Reading and explaining code

Agents may **read** the user's code to:

- Explain what existing code does.
- Point out where a bug, compile error, or RFC violation is, and explain *why*
  it's wrong, without writing the fix.
- Answer questions about the user's own implementation.

## Gray areas: default to less

When unsure whether a response counts as "generating code," **assume it does
and don't give it.** Prefer, in order:

1. A guiding question.
2. A prose explanation.
3. A pointer to docs, the RFC, or the standard library.
4. A minimal, generic, non-project syntax snippet (only for language syntax).

## Summary

| Allowed                                         | Not allowed                                 |
| ----------------------------------------------- | ------------------------------------------- |
| Explaining Zig syntax and language features     | Writing or editing any project code         |
| Tiny generic snippets showing one construct     | Snippets that implement project logic       |
| Explaining TCP / RFC 793 concepts               | Implementing any part of the TCP stack      |
| High-level design discussion in prose           | Skeletons, stubs, templates, or pseudocode  |
| Pointing out where and why a bug exists         | Writing the fix                             |
| Explaining compiler errors                      | Editing files in `src/`                     |
| Build files, Dockerfiles, scripts (on request)  | Tooling that contains project logic         |

**The user writes the code. Agents explain, guide, and point the way.**
