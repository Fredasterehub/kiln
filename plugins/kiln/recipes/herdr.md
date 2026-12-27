# Herdr: a pane for each worker

When the status names a terminal after `Herdr:`, put each worker in view as soon as the call or agent starts.

```bash
perl "PLUGIN/viewer.pl" build "Claude builds: the balance after each cost" FILE
```

PLUGIN is the folder above this page’s. Use `plan` for research and planning, `build` for builders and their checks, and `proof` for provers and witnesses. Give the worker a title in the person’s language that says who does what and what it is about.

FILE is `.kiln/calls/NAME.jsonl` for an outside call, or the `output_file` returned when a Claude agent starts. For a checker, prover or witness, add the gate job name after FILE. The command prints the pane’s name when it opens, and the pane closes when the worker has finished. If Herdr cannot open it, go on.
