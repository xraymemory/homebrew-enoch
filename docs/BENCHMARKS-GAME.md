# Three Benchmarks Game programs in Enoch

These original examples implement tasks from the [Computer Language Benchmarks Game](https://benchmarksgame-team.pages.debian.net/benchmarksgame/index.html). They show how to combine numerical code, bounded loops and executable specifications. The checks compare standard output with the project's published examples. They make no timing claims.

From the repository root, run `make test-benchmarks-game`. The [Enoch test driver](../tests/benchmarks.en) builds all three programs and compares every output byte, including tabs and final line feeds. It contains the expected data, so the check works offline.

| Problem statement | Source | Input | Published output |
| --- | --- | ---: | --- |
| [Binary trees](https://benchmarksgame-team.pages.debian.net/benchmarksgame/description/binarytrees.html) | [binary-trees.en](../examples/benchmarks/binary-trees.en) | 10 | [Six lines, 223 bytes](https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/binarytrees-output.txt) |
| [Fannkuch redux](https://benchmarksgame-team.pages.debian.net/benchmarksgame/description/fannkuchredux.html) | [fannkuch-redux.en](../examples/benchmarks/fannkuch-redux.en) | 7 | [Checksum 228 and maximum 16](https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/fannkuchredux-output.txt) |
| [Spectral norm](https://benchmarksgame-team.pages.debian.net/benchmarksgame/description/spectralnorm.html) | [spectral-norm.en](../examples/benchmarks/spectral-norm.en) | 100 | [1.274219991](https://benchmarksgame-team.pages.debian.net/benchmarksgame/download/spectralnorm-output.txt) |

## Binary trees

```sh
enoch run examples/benchmarks/binary-trees.en 10
```

```text
stretch tree of depth 11	 check: 4095
1024	 trees of depth 4	 check: 31744
256	 trees of depth 6	 check: 32512
64	 trees of depth 8	 check: 32704
16	 trees of depth 10	 check: 32752
long lived tree of depth 10	 check: 2047
```

The input is a maximum depth from 6 through 21. Each leaf and internal node gets a two-field record. The program builds both children before their parent and stores their indices in a vector. For a subtree with `L` leaves, `grow` proves it appends exactly `2*L-1` nodes. `walk` checks each edge, recursively visits both children and either returns that exact count or reports a malformed tree.

The stretch tree and each temporary tree are built and traversed inside `isolate`. The long-lived tree stays outside those scopes. The final line comes from walking it again. The forest contract checks the total of all successful traversals. Tests also corrupt a child index and a leaf.

## Fannkuch redux

```sh
enoch run examples/benchmarks/fannkuch-redux.en 7
```

```text
228
Pfannkuchen(7) = 16
```

The input is a permutation length from 1 through 12. Each entry uses four bits in a 64-bit word. The low four bits hold the first entry. A factorial digit selects a rotation of a prefix, so each rank can be visited directly without allocating an array of permutations.

For a zero-based leading value `j`, one flip reverses the first `j+1` entries. A valid flip puts `j` in position `j` and leaves all higher positions untouched. For a permutation, the bit mask of correctly placed entries therefore strictly increases. Its 12-bit range explains the defensive 4,095-flip ceiling.

The checked contracts cover rank zero, the flip limit and stopping condition, the checksum bounds and the number of ranks visited on success. The bit-mask argument and full permutation enumeration are algorithmic reasoning beyond those contracts. Closed tests check all six ranks of size three and a five-flip example.

## Spectral norm

```sh
enoch run examples/benchmarks/spectral-norm.en 100
```

```text
1.274219991
```

The matrix dimension ranges from 1 through 5,500. At zero-based row `i` and column `j`, the matrix entry is the reciprocal of

```text
(i+j)*(i+j+1)/2 + i + 1
```

The denominator contract proves this formula and a positive upper bound of 60,500,000. Swapping the indices gives the transpose without storing either matrix. Starting with a vector of ones, the program alternates two applications of `AᵀA` in each of ten rounds. It takes the square root of the ratio `(u·v)/(v·v)` and formats nine decimal places.

The verifier checks dimensions, indexing, denominator bounds and the finite nonnegative result contract. The numerical check at 100 is an example of binary64 behavior. It does not establish a general convergence rate or rounding-error bound.

## Check the failure paths

The driver checks smaller inputs and rejects missing, malformed and out-of-range arguments. It also builds three deliberately changed copies of Fannkuch. One loses its result contract, one contradicts the identity permutation at rank zero and one has a false closed test. Each build must fail for the expected reason and preserve an existing destination file.
