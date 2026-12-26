# Codex (GPT), called by Kiln

In the project, write the brief to `.kiln/calls/NAME.brief.md` using a fresh name. Take the model and effort from the seat. In the commands below, PLUGIN is the absolute plugin path. Use the job name from `open` for a checker, prover or witness. Use `-` in that position for any other worker.

```bash
bash "PLUGIN/hooks/gate.sh" call NAME gpt gpt-6.2-sol medium read-only JOB
```

Use `read-only` for a checker. Give it the absolute project path. Kiln starts Codex in a fresh writable folder outside the project and clears it when the call ends. Run the product from there using its absolute path and keep data and browser profiles inside that folder. A promise the checker cannot try goes in `untried`.

Use `workspace-write` for a builder or prover. Install dependencies before the call. Codex's write sandbox has no network. Keep the call in the background and leave its live `.jsonl`, `.exit` and diagnosis beside the brief. A plain call's answer is in `NAME.md`. A fact from a gated job is filed automatically and can be read in `.kiln/facts.json`.

Kiln checks that Codex is logged in through ChatGPT before using its ChatGPT-only option. It strips API keys, ignores outside config and permission rules, disables outside hooks, plugins and apps, and uses the default service tier. Project instructions and skills may still appear in the worker's context.

For another look, use a fresh job, a fresh call name and its brief. Add the previous `thread_id` as the last argument. If Codex loses its connection and reports that it is waiting for the network, Kiln ends the call and tells you the thread ID. Prepare a fresh brief and call name with the **same** job and thread when the connection returns. If the product changed meanwhile, open a new job.

A quiet call can be thinking. Use the background command's completion and read its short diagnosis on failure. Do not copy raw streams or errors into the story.
