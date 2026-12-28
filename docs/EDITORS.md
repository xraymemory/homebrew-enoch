# Enoch in your editor

`enoch-lsp` is a language server for `.en` and `.ens` files. It is an Enoch program and comes with the other tools. It has to sit next to `enoch-quest`, which it uses to prove files.

## Typing glyphs

Type a glyph's name and accept the completion. `post` becomes `§`, `for` becomes `ტ`, and `push` becomes `Ψ`. A few letters are enough. If a name is left in the file, the editor marks it and offers a fix for that word or for the whole file.

## What it does

| Feature | Details |
| --- | --- |
| Diagnostics while typing | Words that should be glyphs, scanning errors, open quests and todos |
| Diagnostics on open and save | Every failed proof, with inputs that break it when the solver finds some |
| Hover | A glyph's name and meaning, or a function's contract |
| Go to definition | In the same file and in imported files |
| Outline | Functions, records, tests, quests and todos |

Proofs run on the saved file, so save to refresh them. The server handles one request at a time, and a large program can hold up the editor's other requests until its proof finishes. A proof run stops after two minutes. A failure in an imported file is shown on the first line. The server never runs your program and changes files only through the fixes that you accept.

## Setup

**Visual Studio Code.** Install Enoch, download `enoch-0.6.0.vsix` from [Releases](https://github.com/xraymemory/homebrew-enoch/releases/latest) and run:

```sh
code --install-extension enoch-0.6.0.vsix
```

You can also choose *Install from VSIX* in the Extensions view. The play button runs the open file. If the editor cannot find the tools, set `enoch.toolsDirectory` to the directory that holds `enoch-lsp`. The extension stays off in untrusted workspaces, because checking a program runs its compile-time tests.

**Neovim 0.11 or later**, in `init.lua`:

```lua
vim.filetype.add({ extension = { en = "enoch", ens = "enoch" } })
vim.lsp.config("enoch", { cmd = { "enoch-lsp" }, filetypes = { "enoch" }, root_markers = { ".git" } })
vim.lsp.enable("enoch")
```

**Helix**, in `languages.toml`:

```toml
[language-server.enoch]
command = "enoch-lsp"

[[language]]
name = "enoch"
scope = "source.enoch"
file-types = ["en", "ens"]
comment-token = "//"
language-servers = ["enoch"]
```

Other editors need the command `enoch-lsp`, which talks over standard input and output.

`make test-lsp` runs the [protocol test](https://github.com/xraymemory/enoch-lang/blob/main/tests/lsp.sh). The server is in [lsp.en](https://github.com/xraymemory/enoch-lang/blob/main/tools/lsp.en) and [lsptext.en](https://github.com/xraymemory/enoch-lang/blob/main/tools/lsptext.en). The [extension](https://github.com/xraymemory/enoch-lang/blob/main/editors/vscode) is a small client for it. `make test-vscode` tests it and `make vscode-package` builds it.
