# C / C++: make, CMake, Ninja

| Task | Command |
|---|---|
| make | `make -s --no-print-directory` |
| make clean | `make -s clean` |
| CMake configure | `cmake -S . -B build --log-level=ERROR` |
| CMake build | `cmake --build build -- -s` (Make) or `cmake --build build -- --quiet` (Ninja) |
| CMake clean | `cmake --build build --target clean -- -s` (Make) or `cmake --build build --target clean -- --quiet` (Ninja) |

For compilers, the first error is usually the cause, so use `head -n 40` instead of `tail`.
