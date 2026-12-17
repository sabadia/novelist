# The command line

`novelist` is both the **server** (`serve`, `worker`, `db migrate`) and a **client** of the REST API: nearly
every other command calls exactly one API operation, which the [command-line reference](../reference/cli.md)
names beside it. A test fails if an operation has no command, so anything you can click in the app or send over
HTTP you can script here.

## Install and sign in

```sh
uv tool install novelist            # or pipx install novelist / pip install novelist
novelist version
novelist login                      # asks for the token with a hidden prompt, or reads standard input
novelist whoami
```

The address defaults to `http://127.0.0.1:8000`; set `NOVELIST_API_URL` (or pass `--url` to `login` and `pair`) for
another server. To sign in with a pairing code instead of a token: `novelist pair`
([People, tokens and pairing](access.md#pairing-a-phone-or-another-computer)).

| Variable | Meaning |
|---|---|
| `NOVELIST_API_URL` | The API's address |
| `NOVELIST_API_TOKEN` | A token. Wins over the saved file |
| `NOVELIST_API_TOKEN_FILE` | A file holding a token |
| `NOVELIST_CONFIG_DIR` | Where `login` keeps `credentials.json` (default `$XDG_CONFIG_HOME/novelist`, or `~/.config/novelist` when that is unset; mode 600) |
| `NOVELIST_BRANCH` | The same as `--branch` |

No command takes a token or a key as an argument, so neither lands in your shell history or process list.

## How commands behave

- **Output** is plain text for a person and JSON with `--json` (most client commands have it; `login`, `logout`,
  `novel export` and `version` do not). Paged lists (`novel list`, `entity list`, `token list`, `thread list`,
  `revision list` and others) come back as `{"items": [...], "next_cursor": ...}`; send the cursor back with
  `--cursor`, and `--limit` sets the page size. `export list`, `repair list` and `audit` take only `--limit`;
  `canon search` pages with `--after` and `next_after`; some lists (`branch list`, `impact list`) are not paged.
- **Ids** are printed on their own, so `NOVEL=$(novelist novel create ...)` just works. Commands that start a job
  print the job id first, so `JOB=$(... | head -1)` is the idiom.
- **Exit codes** are stable: `0` success, `1` failure (not found, a server error, cannot reach the server), `2` invalid
  input, `3` not allowed (no token, a bad token, a role that is too low), `4` a conflict (a stale edit, a busy
  novel) **or a job that needs a person** (`job watch` and `job stream`). See
  [exit codes](../reference/cli.md#exit-codes).
- **Edits are versioned.** A command that changes something reads the current version first and sends it; pass
  `--if-match` to send the one you saw. A stale edit exits `4`.
- **Branches.** `--branch NAME` (before the command) makes any command on a novel's manuscript, canon, jobs or exports
  read and change that branch; the `branch` commands themselves are not affected.
- **Retries are safe.** Commands that start a job send an idempotency key (`--idempotency-key` sets your own).
- **Errors** print the title, the stable `code`, the field paths and the request id: quote the id when you report
  one.

## What is where

| Area | Commands |
|---|---|
| Novels | `novel create`, `list`, `show`, `edit`, `delete`, `outline`, `settings`, `set`, `usage`, `jobs`, `setup`, `generate`, `export` |
| Manuscript | `chapter add`, `show`, `edit`; `scene add`, `show`, `edit`, `revise`; `text show`, `write`; `revision list`, `show`, `diff` |
| Story bible | `entity ...`, `rules show`, `set`; `arcs show`, `set`; `thread ...`; `foreshadow ...` |
| Canon and revision | `canon search`, `show`, `add`, `close`, `retract`; `impact list`, `dismiss`; `repair propose`, `list`, `show`, `approve`, `reject`; `branch fork`, `list`, `show` |
| Jobs | `job show`, `events`, `watch`, `stream`, `cancel`, `resume`, `approve`, `budget`, `usage` |
| Exports | `export start`, `list`, `show`, `download`; `novel export` (start, wait, save) |
| Access | `token create`, `list`, `show`, `revoke`, `grant`, `ungrant`, `pair`, `adult-content` (owner); `pair`, `login`, `logout` and `whoami` need no owner token |
| Server configuration (owner) | `provider ...`, `config show`, `check`, `set`, `import`, `reset`; `limits show`, `set`; `models`; `secret-store`; `audit`; `server worker` (`server info` is open to any caller) |
| Operator (on the server) | `serve`, `worker`, `db migrate`, `admin token create`, `list`, `revoke` |
| Health | `health live`, `health ready` |

Use `novelist COMMAND --help` for any command; the reference lists every option.

## Patterns

```sh
# Wait for a job and act on how it ended
novelist job watch "$JOB"; case $? in 0) echo done;; 4) echo "needs you";; *) echo failed;; esac

# Machine-readable
novelist novel list --json | jq -r '.items[] | [.id, .title] | @tsv'

# Work on a branch for one command
novelist --branch what-if novel export "$NOVEL" --out what-if.md
```

More in the [Cookbook](cookbook.md). The commands that run the server are covered in
[Running Novelist](operating.md#the-processes).
