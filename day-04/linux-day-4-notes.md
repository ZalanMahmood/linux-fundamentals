# Linux Day 4 Notes

Fourth Linux session: December 11, 2026, morning, finished December 12, 2026, evening.
This session was Module 7 of the 12-module course: building C on Linux, with `gcc`, `make`, CMake, and header files. Module 7 is now done.

Each topic starts with what it is and why you need it, then the command. That was Zalan's request on December 8.

## What is `make`?

**What it is:** `make` is a tool that remembers how to build a program, so you do not have to type the long `gcc` command every time. You write the build steps once in a file called `Makefile`, then you just run `make`.

**Why do you need it?** Real firmware and test programs have many files, not just one `hello.c`. Typing `gcc` for each file every time is slow and easy to get wrong. `make` builds only the files that changed, and runs the same steps every time. The STM32 BME280 project used CMake, which makes a Makefile like this behind the scenes.

First, get back into Ubuntu and the practice folder, and check `make` is installed:

```bash
wsl
cd ~/linux-practice
pwd
make --version
```

`make --version` just checks that `make` is installed. It came with `build-essential`. It showed:

```text
GNU Make 4.4.1
```

## The Makefile

**What is in it?** A Makefile says: to make `hello`, you need `hello.c`, and the command to build it is `gcc hello.c -o hello`. The command line must start with a Tab, not spaces. That is a strict rule in Makefiles.

`printf` was used to write it, so the Tab is correct:

```bash
printf 'hello: hello.c\n\tgcc hello.c -o hello\n\nclean:\n\trm -f hello\n' > Makefile
cat Makefile
```

```text
hello: hello.c
        gcc hello.c -o hello

clean:
        rm -f hello
```

It has two parts:

- `hello: hello.c` means the target `hello` needs `hello.c`, and the next line is the command to build it.
- `clean:` is a second target that deletes the `hello` program, so you can start fresh.

## Building with `make`

Delete the old program first, then let `make` build it again:

```bash
rm hello
ls
make
ls
./hello
```

```text
Makefile  check-file.sh  first-script.sh  hello.c  hello.txt
gcc hello.c -o hello
Makefile  check-file.sh  first-script.sh  hello  hello.c  hello.txt
Hello from Linux
```

`make` ran `gcc hello.c -o hello` for you, and the program worked.

## `make clean`

```bash
make clean
ls
```

```text
rm -f hello
Makefile  check-file.sh  first-script.sh  hello.c  hello.txt
```

`make clean` ran the second part of the Makefile, `rm -f hello`, so the program is gone. This is how you start a build fresh.

## `make` rebuilds only what changed

This is the smart part. After rebuilding, `./hello` still printed the old message:

```text
Hello from Linux
```

Then `hello.c` was changed in `nano`, so the message inside the quotes became:

```c
int main() { printf("Hello from Linux with make\n"); return 0; }
```

Save with Ctrl+O, press Enter, exit with Ctrl+X. Then:

```bash
make
./hello
```

```text
gcc hello.c -o hello
Hello from Linux with make
```

Because `hello.c` changed, `make` saw it was newer than `hello`, rebuilt it, and the new message showed. That is the whole idea of `make`: it checks the dates, and only rebuilds what changed. On a big project, that is what makes it fast.

## Commands learned

| Command | What it does |
|---|---|
| `make --version` | Check that `make` is installed |
| `printf '...' > Makefile` | Write a Makefile with a correct Tab |
| `cat Makefile` | Show the Makefile |
| `make` | Build the program using the Makefile |
| `make clean` | Run the `clean` target, deleting the built program |
| `./hello` | Run the built program |

## Why this matters for test and firmware work

- One command, `make`, builds the program the same way every time. No long `gcc` line to type wrong.
- Only changed files rebuild, so a big project builds fast after a small change.
- `make clean` gives a fresh build, so you know no old program is hiding a problem.
- This is the same build idea under the STM32 project: CMake wrote the Makefile, and `make` ran it.

## CMake — December 12, 2026

**What is CMake?** CMake is a tool that writes the Makefile for you. You write a small file called `CMakeLists.txt` that says what program to build and which C files to use, and CMake creates the Makefile that `make` then runs.

**Why do you need it?** The STM32 project used CMake. Real embedded projects use CMake because the same `CMakeLists.txt` works on Windows and Linux, and for a big project writing the Makefile by hand is too long and easy to get wrong.

Check if CMake is installed:

```bash
cmake --version
```

It was not installed at first. It showed:

```text
Command 'cmake' not found, but can be installed with:
sudo apt install cmake
```

Install it, then check again:

```bash
sudo apt install cmake -y
cmake --version
```

```text
cmake version 4.2.3
```

## `CMakeLists.txt`

**What is `CMakeLists.txt`?** It is the small file where you tell CMake what to build. CMake reads it and writes the Makefile for you, so you do not write the Makefile by hand.

```bash
cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.10)
project(hello)
add_executable(hello hello.c)
EOF
cat CMakeLists.txt
```

- First line: the oldest CMake version this needs.
- Second line: the project name is `hello`.
- Third line: make a program called `hello` from `hello.c`.

## The `build` folder

**What is the `build` folder?** CMake writes many generated files, including the Makefile. We put them in `build`, so they do not mix with your source files. To clean everything, you just delete the `build` folder. The STM32 project had a `build` folder for the same reason.

```bash
mkdir build
cd build
cmake ..
```

The `..` means the `CMakeLists.txt` is one folder up, in `linux-practice`.

```text
-- The C compiler identification is GNU 15.2.0
-- Configuring done (1.6s)
-- Generating done (0.0s)
-- Build files have been written to: /home/zalan/linux-practice/build
```

CMake found the GNU 15.2.0 compiler, and wrote the build files into `~/linux-practice/build`.

Then look inside, and build:

```bash
ls
make
./hello
```

```text
CMakeCache.txt  CMakeFiles  Makefile  cmake_install.cmake
[ 50%] Building C object CMakeFiles/hello.dir/hello.c.o
[100%] Linking C executable hello
[100%] Built target hello
Hello from Linux with make
```

The `Makefile` in `build` was written by CMake, not by hand.

- `Building C object ... hello.c.o` — gcc first turns `hello.c` into an object file, `hello.c.o`. That is machine code, but not a complete program yet.
- `Linking C executable hello` — the linker joins the object file with library code, like `printf` from `stdio.h`, to make the final `hello` program.

Running `make` again, with nothing changed, does not compile again:

```bash
make
```

```text
[100%] Built target hello
```

## Header files

**What is a header file?** A header file, ending in `.h`, holds declarations. It tells the compiler, "this function exists, and this is how to call it." The real code for the function is in a `.c` file.

You already used one: `#include <stdio.h>` tells the compiler about `printf`, so it knows how to call it. The `printf` code itself is in the C library, and the linker joins it at the end.

**Why do you need your own?** In a real project, code is split into files, like a sensor driver in `bme280.c` with `bme280.h`. Other files include the header to use the driver, without seeing all its code.

First go back to `linux-practice`, then create `greet.h`:

```bash
cd ..
cat > greet.h << 'EOF'
#ifndef GREET_H
#define GREET_H
void greet(void);
#endif
EOF
cat greet.h
```

The `#ifndef` / `#define` / `#endif` lines are a guard. They stop the header being included twice by mistake. `void greet(void);` is the declaration, it says a function called `greet` exists, takes nothing, returns nothing.

Then `greet.c`, where the real code for `greet` lives:

```bash
cat > greet.c << 'EOF'
#include <stdio.h>
#include "greet.h"
void greet(void) { printf("Hello from greet.c\n"); }
EOF
cat greet.c
```

- `<stdio.h>` with angle brackets means a system header, installed with Linux.
- `"greet.h"` with quotes means your own header, in this folder.

Then update `hello.c` to use it, and update `CMakeLists.txt` to build both C files:

```bash
cat > hello.c << 'EOF'
#include <stdio.h>
#include "greet.h"
int main() { printf("Hello from Linux with make\n"); greet(); return 0; }
EOF
cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.10)
project(hello)
add_executable(hello hello.c greet.c)
EOF
cat hello.c
cat CMakeLists.txt
```

`hello.c` includes `greet.h`, so the compiler knows `greet()` exists. It does not need to see the code inside `greet.c`.

Build again:

```bash
cd build
make
./hello
```

```text
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /home/zalan/linux-practice/build
[ 33%] Building C object CMakeFiles/hello.dir/hello.c.o
[ 66%] Building C object CMakeFiles/hello.dir/greet.c.o
[100%] Linking C executable hello
[100%] Built target hello
Hello from Linux with make
Hello from greet.c
```

CMake noticed `CMakeLists.txt` changed and updated its Makefile by itself. Then `make` compiled `hello.c` and `greet.c` into two object files, and linked them into one program.

That finished Module 7: `gcc`, `make`, CMake, and header files, with a two-file build.

## Commands learned, CMake part

| Command | What it does |
|---|---|
| `cmake --version` | Check that CMake is installed |
| `sudo apt install cmake -y` | Install CMake |
| `cat > CMakeLists.txt << 'EOF' ... EOF` | Write the CMake file with a heredoc |
| `mkdir build` | Make the build folder |
| `cmake ..` | Read `CMakeLists.txt` one folder up, write the Makefile in `build` |
| `make` in `build` | Build using CMake's Makefile |
| `#include "greet.h"` | Include your own header from this folder |

## What is next

- Module 8: Python on Linux.
- The Day 4 notes were kept local until CMake finished Module 7, as Zalan chose on December 12.
