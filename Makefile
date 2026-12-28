.PHONY: test-benchmarks-game
test-benchmarks-game:
	mkdir -p build/benchmarks-game
	enoch build tests/benchmarks.en -o build/benchmarks-game/check
	build/benchmarks-game/check "$$(command -v enochc)" build/benchmarks-game
