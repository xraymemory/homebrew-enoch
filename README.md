# Enoch

Enoch is a self-hosted, natively compiled language with statically checked contracts. Source is written in *spells*, a compact Unicode syntax, and compiles to native binaries. Before emitting an executable, the compiler verifies the contracts via Z3, runs declared tests, and validates the generated machine code.

[Source code](https://github.com/xraymemory/enoch-lang) · [Apple Silicon release](https://github.com/xraymemory/homebrew-enoch/releases/latest) · [Formula](Formula/enoch.rb) · [Installation guide](docs/MACOS.md) · [Examples](examples/benchmarks)

## Install (Apple Silicon)

~~~sh
brew tap xraymemory/enoch
brew trust --formula xraymemory/enoch/enoch
brew install xraymemory/enoch/enoch
brew test xraymemory/enoch/enoch
~~~

Read the [formula](Formula/enoch.rb) before trusting it. If your Homebrew version doesn't have `brew trust`, skip that line. Homebrew pulls in Z3 as a dependency; if you'd rather not use Homebrew, the [portable archive](https://github.com/xraymemory/homebrew-enoch/releases/download/v0.6.0/enoch-0.6.0-darwin-arm64.tar.bz2) bundles Z3 (MIT-licensed)—just keep its `bin` and `libexec` directories together.

## Quick start

Run one-liners with `enochscript`:

~~~sh
enochscript -i '§●==0;♪55;★※☴²↑6'
~~~

It prints `55`. Read it right-to-left: `↑6` produces `0..5`, `☴²` squares each element, `※` sums them, `★` prints the result, and `♪55` asserts the output.

## Compiling with contracts

Save this as `answer.en`:

~~~enoch
○ increment(x)
† x<9223372036854775807
§●>x
§●==x+1
{x+1}

►()§●==0♪ 42{
 ★increment(41)
}

Ж boundary{
 ✔ increment(9223372036854775806)==9223372036854775807
}
~~~

Build, test, and inspect it:

~~~sh
enoch test answer.en
enoch build answer.en -o answer
./answer
enoch inspect answer.en --symbol increment --ast
enoch attest answer.en --image answer
~~~

If you delete the `†` line and rebuild, `x + 1` can wrap on `INT64_MAX`, violating `result > x`. The build fails and leaves the previous `answer` binary untouched.

## Working with several agents

Write `¿` in place of a body to leave a **quest**, or `ξ` to leave a **todo** that runs as a placeholder. `enoch-quest` proves the rest of the program, hands out briefs, and accepts a body only if it meets the contract. See the [quest guide](docs/QUESTS.md).

## Examples

The repo includes three [Computer Language Benchmarks Game](https://benchmarksgame-team.pages.debian.net/benchmarksgame/index.html) implementations (checked byte-for-byte against reference outputs; see [docs/BENCHMARKS-GAME.md](docs/BENCHMARKS-GAME.md) for proof boundaries) plus a web server, the Game of Life and a couple of trait examples. 

| Program | Notes | Command |
| --- | --- | --- |
| [Website](examples/website.en) | HTML pages, JSON health check, proved HTML escaping | `enoch run examples/website.en 8080` |
| [Binary trees](examples/benchmarks/binary-trees.en) | Short-lived allocations alongside a retained tree | `enoch run examples/benchmarks/binary-trees.en 10` |
| [Fannkuch-redux](examples/benchmarks/fannkuch-redux.en) | Permutations, prefix reversals, alternating checksums | `enoch run examples/benchmarks/fannkuch-redux.en 7` |
| [Spectral norm](examples/benchmarks/spectral-norm.en) | Power iteration over implicit matrix products | `enoch run examples/benchmarks/spectral-norm.en 100` |
| [Game of Life](examples/life.en) | A glider on a wrapping board | `enoch run examples/life.en 4` |
| [Two orders](examples/traits/order.en) | Named trait implementations and checked laws | `enoch run examples/traits/order.en` |
| [Associated types](examples/traits/associated.en) | Multiple key types on one record | `enoch run examples/traits/associated.en` |

## Included tools

- `enoch` / `enochc`: compiler, verifier, inspector, and runner.
- `enochscript`: interpreter and REPL.
- `enoch-doc`: standard library search (e.g. `enoch-doc jsonLoads --verified`).
- `enoch-live` / `enoch-live-web`: live updates with verification and rollback.
- `enoch-quest`: divides a program between agents at its contracts, finds overflow, and proves only what changed.
- `enoch-hub`: shares quests between machines, with post-quantum encryption.
- `enoch-mcp`: gives AI agents these tools over MCP, e.g. `claude mcp add enoch -- enoch-mcp`.
- `enoch-lsp`: language server. Type `post`, get `§`. There is a [VS Code extension](docs/EDITORS.md).
- `enoch-replay`: re-checks exported solver queries.
- `enoch-tokens`: measures token counts against an external tokenizer rank file.
- `enoch-proof` / `enoch-closed` / `enoch-witness` / `enoch-audit`: offline proof and evidence tools.

Verification runs single-threaded by default; pass `--jobs 4` to parallelize it. Compiled binaries have no runtime dependency on the compiler or Z3 unless your program explicitly invokes them.

## Limitations

- Proofs only cover what your contracts actually state—a loose contract will happily pass a buggy implementation. Tests and branch coverage are still on you.
- Translation validation trusts Z3, the checker itself, the modeled instruction semantics, runtime contracts, and the host OS/hardware. This is not an end-to-end verified stack.
- The Apple Silicon binaries in this tap are ad-hoc signed and not notarized by Apple.

## License

[MIT](LICENSE).
