# Quests and todos: programs with parts still to be written

Enoch proves a caller against the contract of the function it calls, never against the body. That makes it possible to leave a body out and still know that the rest is right.

| Write | Name | Meaning |
| :---: | --- | --- |
| `¿` | `quest` | Someone must write this. The program cannot be built until they do. |
| `ξ` | `todo` | This can wait. The program runs with a placeholder that does nothing. |

Both go where the body would be:

```enoch
☆ bounded(v []ი)β{∀(k,0,λ(v),0<=v[k]&&v[k]<=100)}

○ best(v []ი)
 † λ(v)>0
 § ∀(k,0,λ(v),v[k]<=●)
 § Э(k,0,λ(v),v[k]==●)
¿

sendReport(score) § ●==0||●==1 ξ
```

A planner can write the contracts, prove that the program built on them is correct, and hand each body to a different agent. The agents do not need to see each other's work.

## Todos

A todo returns the zero value of its result type: `0`, `□` (false), `""`, `0.0` or an empty vector. Write a fallback after it to return something else, on the same line:

```enoch
Mail{ok β,note ß}
receipt(id)Mail § ●.ok||●.note!="" ξ Mail(□,"not built yet")
retries() § ●>=1 ξ 3
```

The placeholder is an ordinary body with an ordinary proof. If returning it would break the contract, the build fails. So write the contract of a future feature to allow for its absence, as `sendReport` does by allowing 0. A record or fixed array result always needs a fallback.

The compiler prints `todo NAME` on standard error for every placeholder in a program that it accepts. Todos work for functions, pure functions, generators, tests and `main`, but not for generic functions or lemmas.

## The workflow

```sh
enoch-quest list examples/quests/plan.en
enoch-quest check examples/quests/plan.en
enoch-quest trick examples/quests/plan.en best
enoch-quest next examples/quests/plan.en alice
enoch-quest brief examples/quests/plan.en best > build/brief.en
enoch-quest fill examples/quests/plan.en best=examples/quests/bodies/best.body -o build/next.en --by alice
```

| Command | What it does |
| --- | --- |
| `list FILE` | Prints one JSON object per quest and todo, with its file, contract, terms, claim and number of dependents. |
| `check FILE [--since OLD_FILE]` | Proves everything that has a body. Quests are assumed to meet their contracts. With `--since`, proves only what a change since the old version could affect. |
| `wraps FILE` | Lists arithmetic that can leave the 64-bit range, with example inputs. |
| `reopen FILE NAME -o NEW_FILE [--save BODY_FILE]` | Turns a finished function back into a quest, so that someone can rewrite it against the same contract. |
| `brief FILE QUEST [DECLARATION ...]` | Prints the context for one quest: its contract, the definitions and tests it depends on, and the contracts of the functions they name. Name more declarations to include their contracts. |
| `trick FILE QUEST` | Tries lazy bodies such as `{0}`, an empty vector or one of the arguments. If one satisfies the contract, the contract may be too weak. Sometimes the lazy body is simply the right answer. |
| `next FILE AGENT` | Claims the unclaimed quest with the most dependents. Todos come after quests. |
| `claim`, `release` `FILE QUEST AGENT` | Takes or gives up one quest. |
| `fill FILE QUEST=BODY_FILE ... -o NEW_FILE` | Proves the given bodies and everything around them, then writes a new file. The rest stay open. Use `--in-place` instead of `-o` to update the files that held the quests. |
| `pact OLD_FILE NEW_FILE` | Lists contracts and definitions that were changed, removed or added. The exit status is 1 if anything was changed or removed. |
| `audit LEDGER [FILE [PUBLIC_KEY]]` | Checks a ledger of receipts, and compares it with a program. |
| `key NEW_KEY_FILE` | Makes a signing key and prints its public half. |

A quest can be in any file of the program, including an imported one. It can be a function, pure function, generator, generic function, lemma, test or `main`. The one exception is a spec, because a spec is a definition that proofs unfold. Use a pure function with a contract instead.

A brief is itself an Enoch file, so the agent that receives it can run `check` and `fill` on it. The reply is a single `{ ... }` block, or for a lemma an `induct` block. `fill` rejects a reply that closes the block early or adds a declaration, so a worker cannot change its own contract.

## Failures as data

The compiler stops at the first failed proof. `check` and `fill` report all of them, and show inputs that break the claim:

```json
{"ok":false,"error":"best: unproved function postcondition at byte 1 of the body","failures":[{"function":"best","kind":"counterexample","needs":"function postcondition","near":"v[0]}","when":{"v":[8,9]}}]}
```

- `counterexample`: the solver found a case that breaks the claim. `when` shows its inputs. Integers, booleans, and vectors of either are shown in full or cut to six items. A string is shown by its length. Other types are left out. Inside a loop, the case may be one that only a stronger invariant would rule out.
- `unresolved`: the solver ran out of time.
- `vacuous`: a contract is contradictory or says nothing.

## Terms

Terms are optional limits on a reply. There are none unless the plan sets them:

```text
¿(size 60, may none)
¿(may files print)
```

`size` is the largest number of Enoch tokens in the body. These are language tokens, not model tokens. `may` lists the effects that the body and everything it calls can have: `none`, `print`, `input`, `files`, `network`, `time`, `process`, `system` or `actors`.

`fill` enforces the terms and then removes them along with the quest, so they do not limit later edits. If a body with a `may` limit calls another open quest that is not pure, fill that one first.

## Find overflow

Integers wrap at 64 bits. A proof can be correct and still hide that, because the contract wraps in the same way. `wraps` asks about every addition, subtraction, multiplication and division in the program's own files:

```json
{"function":"mid","operator":"+","can_wrap":true,"when":{"lo":-9223372036854775808,"hi":-9223372036854775808,"exact result":-18446744073709551616}}
```

That is the classic fault in `(lo+hi)/2`. Fix it with a precondition or by rewriting the expression, or leave it if wrapping is intended. The report can include arithmetic that a surrounding condition makes unreachable. Inside a loop, it may need a stronger invariant to see that a total stays small. It does not cover arithmetic in preconditions or under quantifiers.

## Check only what changed

`check FILE --since OLD_FILE` compares every declaration with the old version. It proves a function again if its text changed, or if anything it depends on now promises something different. Closed tests always run. The result relies on the old version having passed a full check. The compiler itself never skips a proof.

## Work across machines

`enoch-hub` holds the claims and answers for a team. It is a small server written in Enoch, and it needs no other service. On one machine:

```sh
enoch-hub key team.key
enoch-hub serve team.key quests.state 0.0.0.0 7707
```

Copy `team.key` to every agent. Each one works on its own copy of the plan:

```sh
hub="--hub 10.0.0.5:7707 --team team.key"
enoch-quest next plan.en alice $hub
enoch-quest brief plan.en best > brief.en
enoch-quest offer plan.en best=best.body alice $hub
```

`offer` proves the body first and publishes it only if it passes. The planner then collects the answers:

```sh
enoch-quest board plan.en $hub
enoch-quest gather plan.en $hub --in-place --ledger quests.jsonl
```

`gather` proves each answer again before accepting it, so the hub and its other users do not have to be trusted for correctness. When several agents answer the same quest, the first answer that proves wins.

- **Claims are exclusive.** The hub serves one request at a time, so exactly one agent gets a quest. `claim ... --after 60` takes over a claim that is at least 60 minutes old, by the hub's clock.
- **State survives a restart.** The hub saves every change before it replies.
- **A claim belongs to a contract.** If the plan changes a contract, old claims and answers no longer apply to it.
- **Everything is encrypted.** Each connection agrees on fresh keys with [ML-KEM-768](https://github.com/xraymemory/enoch-lang/blob/main/docs/CRYPTO.md#post-quantum-encryption), mixed with the team key, and encrypts every request and reply with AES-256-GCM. A recorded conversation stays closed even if the team key leaks later or a quantum computer arrives. An observer still sees addresses, times and sizes.
- **Protect the team key.** Whoever has it can join the team, and can pose as the hub or as an agent. This cryptography has had no outside audit, so do not rely on it alone on the open internet.
- Anyone with the team key can use any agent name. The hub accepts numeric IPv4 addresses only, and holds about 2 MB of claims and answers.

The hub listens on `127.0.0.1` unless you give it an address.

## Use it from an AI agent

`enoch-mcp` offers the same tools through the [Model Context Protocol](https://modelcontextprotocol.io). It is also an Enoch program. For Claude Code, run this in the directory of your program:

```sh
claude mcp add enoch -- enoch-mcp
```

The agent then has tools such as `quest_next`, `quest_brief`, `quest_fill` and `enoch_check`. To use a hub, set `ENOCH_TEAM` to the path of the team key when you start the server. The key is never shown to the model. The server can read and write the files that its user can.

## Claims and receipts

Without a hub, a claim is a file next to the program, named `PROGRAM.QUEST.claim`. Creating it is atomic, so two agents that share a directory cannot take the same quest. `fill` refuses a quest claimed by someone else and removes the claim when it succeeds.

```sh
enoch-quest key build/alice.key
enoch-quest fill app.en best=best.body --in-place --by alice --ledger quests.jsonl --key build/alice.key
enoch-quest audit quests.jsonl app.en PUBLIC_KEY
```

With `--ledger`, `fill` appends one receipt per body. It holds the agent's name, hashes of the contract, the body and the solver request, and a hash of the previous receipt. With `--key`, each receipt also has an Ed25519 signature. Hashes ignore layout, comments and spelling.

`audit` finds edited, reordered or missing lines, and lists quests whose body or contract changed after it was accepted. Three limits matter:

- An unsigned ledger can be rewritten from the start by anyone who can edit it.
- Removing lines from the end leaves a valid shorter ledger.
- A signature shows which key was used. It does not prove who used it. Agent names are not checked.

The Ed25519 code is [experimental](https://github.com/xraymemory/enoch-lang/blob/main/docs/CRYPTO.md). Keep key files private.

## What is guaranteed

- **The compiler refuses every quest.** `build`, `run`, `verify`, `test` and the other commands all fail. The quest tool never writes an executable, so a finished program still goes through the ordinary build.
- **An accepted body meets its contract**, given the contracts of the quests that are still open. If one of those is impossible to satisfy, nothing can fill it and the program never builds.
- **Separately accepted bodies combine**, with two exceptions. Enoch does not support mutual recursion, so two bodies that call each other are refused once both are present. A proof can also time out. `fill` checks the combined program each time.

`check` does not run tests while a quest is open. A worker that needs a helper function has to ask for one in the plan. Plans that use macros or plugins are not supported.

`make test-quest` runs the [workflow test](https://github.com/xraymemory/enoch-lang/blob/main/tests/quest.sh). The tools are Enoch programs: [plan](https://github.com/xraymemory/enoch-lang/blob/main/tools/questplan.en), [proof](https://github.com/xraymemory/enoch-lang/blob/main/tools/questproof.en), [ledger](https://github.com/xraymemory/enoch-lang/blob/main/tools/questledger.en), [wire protocol](https://github.com/xraymemory/enoch-lang/blob/main/tools/hubwire.en), [hub](https://github.com/xraymemory/enoch-lang/blob/main/tools/hub.en), [commands](https://github.com/xraymemory/enoch-lang/blob/main/tools/quest.en) and [MCP server](https://github.com/xraymemory/enoch-lang/blob/main/tools/mcp.en).
