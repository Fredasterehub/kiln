# Coming from 3.2.2

- **Finish an open run first.** I cannot continue one from 3.2.2. A window that is already open keeps 3.2.2 until you restart it.
- **Update:** `claude plugin update kiln@kiln` in your terminal, then restart Claude Code. If it says 3.2.2 is the latest, run
  `claude plugin marketplace update kiln` first.
- **Your old `.kiln/` folder:** I tell you what I found and ask. With your yes I set it aside unchanged in `.kiln-old/` (or `-2`, `-3`, if that is
  taken; I tell you which). What Git had, it keeps with your next full commit, usually shown as moved. Files Git had not known no longer show in
  `git status` there, and `git clean -X` would remove them. With a no I touch nothing.
- **Back to 3.2.2:**
  ```bash
  claude plugin marketplace remove kiln
  claude plugin marketplace add 'Fredasterehub/kiln#v3.2.2'
  claude plugin install kiln@kiln
  ```
  To take up the old run again, in the project: first `mv .kiln .kiln-new` (any name that is still free), then `mv .kiln-old/.kiln .` with the exact
  folder I named to you (`git mv` if Git had it).

What changed in each version: [releases](https://github.com/Fredasterehub/kiln/releases).
