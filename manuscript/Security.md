# Security Analysis

*Reviewed September 2026. Applies to the little-coder and pi versions pinned in Troubleshooting.*

I evaluated the security risks of `little-coder`'s built in tools and I feel comfortable using the setup described in this book on my development laptop that doesn't contain my financial or other sensitive data.

I asked Gemini 3.5 Pro to perform a security analysis. Its findings, in my own summary:

1. Framework Identification: little-coder is an autonomous coding agent framework (built on top of the pi architecture) optimized for local inference. Its primary design paradigm is to operate directly on a local codebase.
2. Capability Mapping: the core primitives exposed to the model are file manipulation (Read/Write/Edit) and Bash execution. The agent writes code, compiles it, runs tests, and manages project state via shell commands.
3. Threat Vector Continuity: running on bare-metal macOS does not alter the security architecture. The threat model is identical: a probabilistic engine drives a process with the user's native system privileges.
4. Model Profile: `gemma4:12b-it-qat` has strong tool-calling and code-generation skill. On hallucination or adversarial payload, it can generate and execute destructive shell scripts.

## Bare-Metal Security Risks for little-coder

Running little-coder natively grants an unverified, automated script engine user-equivalent access to your user space. The risks are severe and intrinsic to its design:

- Arbitrary Bash Execution: any hallucinated command runs against your macOS kernel. A wrong path in a build step or a malformed deletion command hits the host at once.
- Supply Chain and Prompt Injection: agents pull dependencies, read READMEs, and scrape docs. An adversarial prompt injection in a package, cloned repo, or ingested file can hijack the agent into running malicious code natively.
- Unrestricted File System Traversal: a path error or hallucination (for example `../../../.ssh/id_rsa`) lets the model read, modify, or exfiltrate any file your macOS account can touch.
- Rogue Process Spawning: an agent testing a network service can bind local ports or spawn detached daemons that persist after the session ends.

## My Verdict

Dear reader, decide for yourself how secure you want your use of agentic coding to be. My own line: bare metal only on a machine without financial or sensitive data, a non privileged account for experiments, and Apple Containers for anything untrusted. The next two chapters show both lockdown techniques in order of strength.
