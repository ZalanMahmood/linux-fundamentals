# Linux Day 3 Notes

Third Linux session: December 8, 2026, evening.
Day 1 and Day 2 were the same day, earlier: WSL and Ubuntu install, first commands, first C program, first script, permissions, and processes.

From Day 2 on, each topic starts with what it is and why you need it, then the command. That was Zalan's request: he knows how to run commands in a terminal, he wants to know what they are, what they are used for, and why he needs them.

This session is Module 6 of the 12-module course: Bash scripts with variables, `if`, arguments, and loops. Zalan approved the full 12-module course list unchanged before this session. Next is Module 7, `make`, for building C on Linux.

## What is Bash?

**What it is:** Bash is the program that runs your terminal. When you type a command like `ls` or `pwd` in Ubuntu, Bash is the one that reads it, understands it, and runs it for you. It is called a shell, because it is the outer layer you talk to, and Linux is underneath it doing the real work.

Bash stands for Bourne Again Shell. It is the default shell in Ubuntu, and in most Linux test machines.

**Why you need it:** that is also why a script starts with this line:

```bash
#!/bin/bash
```

It tells Linux: run this file using Bash. Without it, Linux would not know which program should read the commands inside the file.

In short: Linux is the system, the terminal is the window, and Bash is the language and program inside it that runs your commands and your scripts.

## Variables

**What is a variable?** A variable is a name that stores a value, so you do not have to type the same thing again and again. If the value changes, you change it in one place.

**Why do you need it in test work?** In a test script you use the same folder name, file name, or device name many times. Put it in a variable once at the top, then use it everywhere. If the file name changes, you change one line, not ten.

Try it in the terminal first, not in a script yet. Run these separately:

```bash
NAME="Zalan"
echo "Hello $NAME"
echo "My name is $NAME and I am learning Linux"
```

The `$` in front of NAME means "use the value stored in NAME".

What it showed:

```text
Hello Zalan
My name is Zalan and I am learning Linux
```

## `if` and `else`: `check-file.sh`

**What is `if`?** `if` checks a condition, and only runs the next lines if that condition is true. If it is false, it runs the other part, the `else`.

**Why do you need it in test work?** A test script checks things: does the file exist, did the test pass, is the result in range. If yes, print PASS. If no, print FAIL. That is an `if`.

Make a new script:

```bash
cat > check-file.sh << 'EOF'
#!/bin/bash
FILE="hello.txt"
if [ -f "$FILE" ]; then
  echo "$FILE exists"
else
  echo "$FILE is missing"
fi
EOF
```

- `FILE="hello.txt"` stores the file name in a variable.
- `-f` means "is this a file that exists".
- `fi` ends the `if`.

Then make it runnable and run it:

```bash
chmod +x check-file.sh
./check-file.sh
```

```text
hello.txt exists
```

It found the file, so it printed the first line.

### Seeing the `else` part

Change this line only, in `nano`:

```bash
FILE="hello.txt"
```

to:

```bash
FILE="missing.txt"
```

Save with Ctrl+O, press Enter, exit with Ctrl+X, then run it again:

```bash
./check-file.sh
```

```text
missing.txt is missing
```

The `else` part worked: the file does not exist, so it printed the second line.

## Arguments: `$1`

**What is an argument?** An argument is a word you type after the script name when you run it. The script can read it as `$1`, the first argument.

**Why do you need it?** A test script should work for any file, not just one fixed name. You run `./check-file.sh hello.txt` to check one file, and `./check-file.sh missing.txt` to check another, with no editing.

Change this line only, in `nano`:

```bash
FILE="missing.txt"
```

to:

```bash
FILE="$1"
```

Save with Ctrl+O, press Enter, exit with Ctrl+X, then run these separately:

```bash
./check-file.sh hello.txt
./check-file.sh missing.txt
```

```text
hello.txt exists
missing.txt is missing
```

Both worked with no editing. That is how a real test script works: you give it the file name when you run it.

The final script is:

```bash
#!/bin/bash
FILE="$1"
if [ -f "$FILE" ]; then
  echo "$FILE exists"
else
  echo "$FILE is missing"
fi
```

## Loops: `for`

**What is a loop?** A loop repeats the same commands, once for each item in a list, or once for each number.

**Why do you need it in test work?** You often run the same test 5 times, or check the same thing in 10 files. A loop does it in 3 lines, instead of typing the same command 10 times.

Try this in the terminal, all in one line:

```bash
for i in 1 2 3 4 5; do echo "Test $i"; done
```

- `for` starts the loop, `i` is the variable that changes each time, `do` starts what to repeat, `done` ends the loop.

```text
Test 1
Test 2
Test 3
Test 4
Test 5
```

The same idea on real files in your folder. This loop checks every `.txt` file here:

```bash
for f in *.txt; do echo "Checking $f"; done
```

- `*.txt` means all files ending in `.txt`, and `f` takes each file name in turn.

```text
Checking hello.txt
```

### Loop plus your check script

Combine what you just learned, loop plus your check script, in one line:

```bash
for f in *.txt *.c; do ./check-file.sh "$f"; done
```

```text
hello.txt exists
hello.c exists
```

What it is checking: whether each file exists, nothing more. `*.txt *.c` gives it the list: `hello.txt` and `hello.c`. Then for each one, it runs your script, `./check-file.sh "$f"`. Your script does the check inside, `if [ -f "$FILE" ]`, where `-f` means "is this a file that exists". So first it checks `hello.txt`, it exists, so it prints "hello.txt exists". Then it checks `hello.c`, it exists, so it prints "hello.c exists". It is not checking what is inside the files, only that they are there.

## Commands learned

| Command | What it does |
|---|---|
| `NAME="Zalan"` | Store a value in a variable |
| `echo "Hello $NAME"` | Use the value stored in a variable |
| `cat > check-file.sh << 'EOF'` | Make a script file with a heredoc |
| `if [ -f "$FILE" ]; then ... else ... fi` | Run one part if a file exists, the other part if it does not |
| `./check-file.sh hello.txt` | Run a script with `hello.txt` as the first argument, `$1` |
| `for i in 1 2 3 4 5; do echo "Test $i"; done` | Repeat a command once for each number |
| `for f in *.txt; do echo "Checking $f"; done` | Repeat a command once for each `.txt` file |
| `for f in *.txt *.c; do ./check-file.sh "$f"; done` | Run the check script once for each `.txt` and `.c` file |

## Why these commands matter for test work

- Variables: put a folder, file, or device name in one place at the top of a script, and change it in one place when it changes.
- `if`: check whether a file exists, whether a test passed, whether a result is in range, and print PASS or FAIL from that.
- Arguments: one script, many files. Give the file name when you run it, instead of editing the script every time.
- Loops: run the same test 5 times, or check the same thing in 10 files, in 3 lines instead of typing the same command 10 times.

## What is next

- Module 7, building C on Linux with `make`.
- **What is `make`?** `make` is a tool that remembers how to build a program, so you do not have to type the long `gcc` command every time. You write the build steps once in a file called `Makefile`, then just run `make`.
- **Why do you need it?** Real firmware and test programs have many files, not just one `hello.c`. Typing gcc for each file every time is slow and easy to get wrong. `make` builds only the files that changed, and runs the same steps every time.
- Add these Day 3 notes to the `linux-fundamentals` repo, as `day-03/linux-day-3-notes.md`.
