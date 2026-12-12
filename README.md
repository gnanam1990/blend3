# Blend 3

Blend 3 is a Windows x64 UCI chess engine. It combines modified Stockfish 15.1 search and classical evaluation with a Rust evaluator based on Anandhan’s Julia project. The [trained model](julia-next/engine/assets/julia_984b.jnet) is 984 bytes. The engine and its evaluation library are separate binaries.

Each search thread records small corrections to the static evaluation by pawn structure and side to move. Quiet positions provide the feedback. The search applies those corrections during pruning and quiescence and clears the history between games. See [search.cpp](stockfish15/src/search.cpp) and the [Rust bridge](julia-next/engine/src/lib.rs).

## Build on Windows

Use a CPU with AVX2, BMI2 and POPCNT. Install Visual Studio Build Tools with the x64 C++ workload and Windows SDK, and a Rust 2024 toolchain with Cargo. The tested Rust target is `x86_64-pc-windows-gnu`. The Rust build uses the local CPU’s features.

Run these commands in PowerShell from the repository root.

```powershell
.\rebuild.ps1
.\blend3.exe
```

The script tests and builds the Rust evaluator, then compiles the C++ engine. Keep `blend3.exe` and `julia984_eval.dll` together. Select the executable in a UCI chess GUI, or enter the following commands in the engine console for a short search.

```text
uci
setoption name Threads value 6
setoption name Hash value 16
isready
position startpos
go depth 10
```

Wait for `bestmove`, then enter `quit`.

## Local benchmark

Blend 3 scored **216/300** against strength-limited Stockfish 19. Blend used six threads and Stockfish used one. Each engine had 16 MiB of hash and five seconds plus 0.05 seconds per move. Each opening was played with both colors.

| Stockfish 19 UCI_Elo | Wins | Draws | Losses | Points |
| --- | ---: | ---: | ---: | ---: |
| 3050 | 74 | 19 | 7 | 83.5/100 |
| 3100 | 62 | 14 | 24 | 69/100 |
| 3150 | 57 | 13 | 30 | 63.5/100 |

The results include 33 losses on time by Blend 3. The tested executable had SHA-256 `8235c03aca1d831e83848ad94868cb2a378490c312513153d67943bb5a50a5f6`. Rebuilt binaries can differ with the compiler and build environment.

## License and credits

Blend 3 is distributed under the [GNU GPL version 3 or later](LICENSE).

- [Stockfish 15.1](https://github.com/official-stockfish/Stockfish/tree/758f9c9350abee36a5865ec701560db8ea62004d) provides the search and classical evaluation. See the [Stockfish authors](stockfish15/AUTHORS) and [license](stockfish15/Copying.txt).
- [Anandhan’s Julia](https://github.com/anandh8x/julia/tree/bee6ff6eca0d9bc12db82483c25d2efbe4fed371) provides the Rust evaluation code and model. The Julia components retain their [MIT license](julia-next/LICENSE).
