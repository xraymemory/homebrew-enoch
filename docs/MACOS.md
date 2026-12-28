# Enoch on Apple Silicon

## Install with Homebrew

The [Enoch tap](https://github.com/xraymemory/homebrew-enoch) supplies a native Apple Silicon compiler, EnochScript, the standard library and a Homebrew-managed [Z3 solver](https://formulae.brew.sh/formula/z3). This is a third-party tap.

~~~sh
brew tap xraymemory/enoch
brew trust --formula xraymemory/enoch/enoch
brew install xraymemory/enoch/enoch
brew test xraymemory/enoch/enoch
~~~

Review [the formula](https://github.com/xraymemory/homebrew-enoch/blob/main/Formula/enoch.rb) first. The [trust command](https://docs.brew.sh/Manpage#trust-options-target-) authorizes just this formula. Skip that line on older Homebrew versions without the command.

## Use the standalone archive

Download the portable Apple Silicon archive and its checksums from [Releases](https://github.com/xraymemory/homebrew-enoch/releases). It contains a private Z3 executable and its MIT license. Check the package against the published checksum before running it. Keep `bin/` and `libexec/` together.

~~~sh
tar -xjf enoch-0.6.0-darwin-arm64.tar.bz2
cd enoch-0.6-darwin-arm64
shasum -a 256 -c SHA256SUMS
export PATH="$PWD/bin:$PATH"
~~~

The tools use ad hoc code signatures. This release has no Apple notarization. macOS security settings may affect downloaded executables.

## First program

~~~sh
enoch --version
enochscript -i '§●==0;♪55;★※☴²↑6'
enoch-doc square --exact
~~~

The script prints 55. Save the following in `hello.en`.

~~~enoch
Ђ "std/result"
►() §●==0 ♪ "Hello, world!"{
 greeting←success("Hello, world!")
 ✔ greeting.ok
 ★greeting.data
}
Ж example{✔ success("hi").data=="hi"}
~~~

~~~sh
enoch test hello.en
enoch build hello.en -o hello
./hello
~~~

The compiler checks contracts and tests before authorizing the executable. Ordinary compiled programs need no installed compiler or Z3. Programs that request compiler, solver or external services still depend on those services.

## Package layout

From the development checkout, `make macos-package` writes a new portable archive, a Homebrew payload and a local checksum-pinned formula under `build/macos/`. Since 0.2.1 the published packages also include the offline evidence tools: `enoch-proof`, `enoch-closed`, `enoch-witness` and `enoch-audit`.

The kernel supplies the executable location. In the packaged layout the compiler looks up the standard library inside `libexec/enoch/std` and the solver at `libexec/enoch/bin/enoch-z3`. Ordinary compiler builds also know the four absolute system solver paths in the bootstrap guide. Keep the installation directory trusted. The solver is a separate program, with [its own license](https://github.com/Z3Prover/z3/blob/master/LICENSE.txt). This avoids a library dependency in ordinary Enoch programs.

The compiler defaults to one solver. Choose more with `enoch --jobs 4 build hello.en -o hello`. Use `brew upgrade xraymemory/enoch/enoch` for updates.
