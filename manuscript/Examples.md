# Hands-On Coding Examples with Little-Coder

This chapter walks through five real-world scenarios demonstrating how `little-coder` uses its local skills config to execute, test, and write code safely with local Gemma 4 models.

**Dear reader, This chapter documents my current experiments for improving tougher edge-cases of using small local models for agentic coding. Please consider this chapter to be a work in progress.**

A note on names: the Write-and-Notify strategy is defined by the skill file `.pi/agent/skills/write-temp-strategy.md` (skill id `no-edit-create-new-files`). When this chapter says Write-and-Notify, it means that skill.

## Example 1: Headless Common Lisp Execution

Interacting with interactive Lisp environments (REPLs) can be dangerous for automated agents. If an agent executes a command that drops into an interactive debugger or waits for keyboard input, the agent's execution will hang and time out.

The `common-lisp.md` skill prevents this by forcing all SBCL actions to be headless and non-interactive.

### Scenario: Verifying a Lisp Script compiles
An agent needs to compile and test a new macro defined in `utils.lisp`.

**Unoptimized command (Will hang on failure/repl):**
```bash
sbcl --load utils.lisp
```

**Optimized agent command (From Skill):**
```bash
sbcl --no-userinit --non-interactive --load utils.lisp --eval "(quit)"
```

### Scenario: Running tests via ASDF
If the agent needs to load a system and execute tests, the skill defines a clean exit sequence:
```bash
sbcl --no-userinit --non-interactive \
     --eval "(asdf:load-system :my-app)" \
     --eval "(asdf:test-system :my-app)" \
     --eval "(quit)"
```
By appending `--eval "(quit)"` and utilizing `--non-interactive`, any error encountered during test loading will dump its stack trace to `stderr` and exit immediately, allowing the agent to parse the logs and self-correct.

---

## Example 2: Clojure Deps Automation and Execution

When working in Clojure, agents sometimes default to legacy tools like Leiningen (`lein`). This causes build overhead and configuration mismatches if the project uses the modern CLI deps structure (`deps.edn`).

The `clojure.md` skill enforces modern CLI tool usage and provides exact invariants for execution.

### Scenario: Evaluating inline namespaces
To test if a particular utility function works, the agent runs:
```bash
clojure -M -e "(use 'my.namespace) (some-function)"
```

### Scenario: Running tests
Instead of guessing the runner, the agent checks the repository structure and defaults to the configured testing alias:
```bash
clojure -M:test
```
The rule mandates that the agent must not call `lein` unless a `project.clj` is explicitly detected via glob tools.

---

## Example 3: Rapid TypeScript Iteration via TSX

Traditionally, running TypeScript requires compiling files to JavaScript using the TypeScript Compiler (`tsc`) and then executing them with Node.js. This introduces disk write overhead and creates temporary `.js` files that clutter the directory.

The `typescript.md` skill optimizes this loop using `tsx` (TypeScript Execute).

### Scenario: Execution and Watch Loop
The agent wants to execute a test script `test-api.ts` directly:
```bash
npx tsx test-api.ts
```


### Scenario: Strict Type Validation
Before completing a task, the agent runs a compiler check to ensure no type errors were introduced:
```bash
npx tsc --noEmit
```

Using `--noEmit` validates the entire type tree without writing anything to disk.

---

## Example 4: The Write-and-Notify File Strategy

Agents that perform search-and-replace regex edits on existing production files frequently corrupt code or mess up line indentation.

To mitigate this, the `write-temp-strategy.md` skill enforces the Write-and-Notify strategy.

### Workflow in Action:
Instead of running an inline edit tool on `src/auth.ts`, the agent:

1. **Creates a new, isolated temporary file** containing the full implementation:
   `tmp_auth_validation.ts`

2. **Writes the complete, functional code block** with imports included:
   ```typescript
   // tmp_auth_validation.ts
   import { User } from "./types";

   export function validateUser(user: User): boolean {
     return !!user.email && user.age >= 18;
   }
   ```

3. **Informs the user** in the final response:
   > "I have created the new validation logic in `tmp_auth_validation.ts`. You can run `npx tsx tmp_auth_validation.ts` to test it, and copy it to `src/auth.ts` when ready."

This strategy preserves codebase integrity and lets the user control the merge step manually. Clean up `tmp_*` files once you merge them.

---

## Example 5: Headless Python Execution via uv

Python is half of my daily work in this setup, so it gets the same treatment: a `python.md` skill that pins the runtime loop.

The skill enforces one runner per project. If the project has `pyproject.toml` or `uv.lock`, the agent uses `uv run`. Otherwise it uses `python3 -m venv` plus `pytest`. The agent never installs packages globally and never guesses between `pip`, `conda`, and `uv`.

### Scenario: Running a script headless
```bash
uv run python csv_stats.py data.csv
```

### Scenario: Running tests
```bash
uv run pytest -q
```

### Scenario: Adding a dependency
```bash
uv add httpx
uv run pytest -q
```

Small models corrupt Python files the same way they corrupt TypeScript files, so the Write-and-Notify strategy applies here too: new logic goes in `tmp_*` files first, and you merge by hand.

---

## Writing Your First Skill

When you adopt a new language or build tool, add one skill file. The recipe is short:

1. Create `.pi/agent/skills/<name>.md` in this repo, then copy it to `~/.pi/agent/skills/` per the Setup chapter.
2. Start with front matter the loader reads:
   ```
   ---
   name: <name>
   description: <one line, headless focus>
   ---
   ```
3. Write one `# Skill:` title, a `## Tool Invariants` section with exact commands the agent must run, and a `## Rules` section with bans (for example: never open a REPL, never use the global installer).
4. Test with the prompt from Setup: ask what skills are loaded for your topic and check the answer names your file. Then give the agent one small real task and confirm it ran your invariant commands.
5. Keep skills short. Three invariants and three rules beat ten. Prune lines the agent never cites.
