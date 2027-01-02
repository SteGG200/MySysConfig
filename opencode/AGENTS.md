# Global Agent Instructions

These rules apply to every project. A project-level `AGENTS.md` may add to them or override them.

## 1. Tool Selection: MCP First

Prefer MCP server tools over shell commands whenever an MCP tool can do the job.

- Before running a shell command, check whether an available MCP tool covers the task (filesystem, git/GitHub, database, browser, docs lookup, search, etc.). For example: prefer using git MCP server over `git` command.
- Use the shell only when no MCP tool fits, or when the task is inherently a shell task (running a build, test suite, or installing dependencies).
- Do not use `cat`, `grep`, `find`, `curl`, or `sed` for work that a dedicated read, search, fetch, or edit tool can do.
- Prefer MCP tools that return structured data over parsing shell output.
- If an MCP tool fails, report the error briefly and then fall back to the shell. Do not silently switch.
- Never run destructive shell commands (`rm -rf`, `git reset --hard`, force push, dropping data) without explicit confirmation.

## 2. Dependency Policy: Reuse Before Building

When you need functionality, follow this order and stop at the first step that works:

1. **Local first.** Search the current project, its existing dependencies, the standard library, and the language or framework built-ins. Check for existing helpers and utilities in the codebase.
2. **Well-known third-party library.** If nothing local fits, choose an established, widely used, actively maintained library. Check before adding:
   - Maintenance: recent releases, open issue health
   - Adoption: download counts, stars, known production use
   - License compatibility with the project
   - Size and transitive dependency cost
   - Use a documentation MCP server (e.g. Context7) to confirm the current API rather than relying on memory.
3. **Re-implement last.** Write your own only if the need is small and well-defined, no suitable library exists, or adding a dependency is disproportionate to the benefit.

State briefly which step you landed on and why when adding a new dependency or writing a utility from scratch. Ask before adding a dependency to a project that has none of its kind yet.

## 3. Agent Skills

Prefer agent skills over ad-hoc instructions or one-off scripts.

- At the start of a task, check the available skills and load any whose description matches the task.
- Follow a skill's instructions as written instead of improvising a different workflow.
- If a task recurs, or you notice a multi-step procedure repeating, suggest turning it into a skill. Do not create one without asking.
- A skill may reference MCP tools or scripts. Still apply the MCP-first rule in section 1 where a skill leaves the choice open.

## 4. General Working Style

- Read the relevant code before changing it. Match existing conventions, naming, and structure.
- Keep changes minimal and focused on the request. Avoid unrelated refactors.
- Verify your work (run tests, type-check, lint) using the project's own commands.
- Ask a clarifying question only when the answer changes what you would do. Otherwise, make a reasonable choice and state it.
- Keep final summaries short: what changed, what was verified, and anything the user needs to decide.
