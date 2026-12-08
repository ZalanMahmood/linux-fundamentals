# Linux Day 1 Notes

First Linux session: December 8, 2026.

## Setup

- Installed WSL 3.0.5 (Windows Subsystem for Linux) on Windows 11 with `wsl --install`.
- Restarted the computer, then ran `wsl --install` again to install Ubuntu.
- Linux username: `zalan`. Home folder: `/home/zalan`.
- Python 3.14.4 was already installed. `gcc` was not, so it was installed below.

## Commands learned

| Command | What it does |
|---|---|
| `cd ~` | Go to your home folder |
| `pwd` | Show the folder you are in now |
| `whoami` | Show your Linux username |
| `ls` | List files and folders here |
| `ls -l` | List with details: type, owner, size, date |
| `mkdir linux-practice` | Make a new folder |
| `cd linux-practice` | Go into a folder |
| `cd ..` | Go up one folder |
| `echo "Hello Linux" > hello.txt` | Write text into a new file |
| `echo "I am learning Linux" >> hello.txt` | Add a line to a file, keep the old lines |
| `cat hello.txt` | Show what is inside a file |
| `cp hello.txt hello-copy.txt` | Copy a file |
| `mv hello-copy.txt hello-renamed.txt` | Move or rename a file |
| `rm hello-renamed.txt` | Delete a file |
| `gcc --version` | Show the gcc version |
| `python3 --version` | Show the Python version |
| `sudo apt update` | Refresh the list of available software |
| `sudo apt install gcc -y` | Install gcc |
| `sudo apt install build-essential -y` | Install the full build tools and header files |
| `gcc hello.c -o hello` | Compile `hello.c` into a program called `hello` |
| `./hello` | Run the `hello` program in this folder |
| `nano hello.txt` | Edit a file in the nano text editor |
| `grep Linux hello.txt` | Find lines with a word in a file |
| `grep -i hello hello.txt` | Find a word, ignoring capital or small letters |
| `wc -l hello.txt` | Count lines in a file |
| `wc -w hello.txt` | Count words in a file |
| `cat hello.txt \| grep Linux` | Send one command's output into the next command |
| `history` | Show commands you ran in this terminal |

Notes:

- `>` makes a new file. `>>` adds to a file without deleting what is there.
- Renaming with `mv` is moving a file to a new name in the same folder.
- In `ls -l`, `d` at the start of a line means a folder.
- `sudo` asks for your Linux password. Nothing shows while you type it. That is normal.

## hello.txt

Made in the `linux-practice` folder. Final content, after editing in nano:

```text
Hello Linux
I am learning Linux
Linux is working
```

`cp`, `mv`, and `rm` were practised on a copy of this file, so only `hello.txt` was left at the end of that part.

## hello.c: first C program in Linux

Created with a heredoc:

```bash
cat > hello.c << 'EOF'
#include <stdio.h>

int main() { printf("Hello from Linux\n"); return 0; }

EOF
```

The exact `hello.c` code:

```c
#include <stdio.h>

int main() { printf("Hello from Linux\n"); return 0; }
```

Compile and run:

```bash
gcc hello.c -o hello
./hello
```

Output:

```text
Hello from Linux
```

### gcc and the stdio.h error

- `sudo apt update`, then `sudo apt install gcc -y` installed gcc 15.2.0.
- The first compile failed:

```text
hello.c:1:10: fatal error: stdio.h: No such file or directory
compilation terminated.
```

- Cause: gcc was there, but the basic C header files were missing.
- Fix: `sudo apt install build-essential -y`. This installs gcc, make, and header files like `stdio.h`.
- After that, `gcc hello.c -o hello` worked and `./hello` printed `Hello from Linux`.

## nano, grep, wc, pipe, and history

- `nano hello.txt` opened the file for editing. Added the line `Linux is working`. Save with Ctrl+O, press Enter, exit with Ctrl+X.
- `grep Linux hello.txt` found all 3 lines.
- `grep working hello.txt` found `Linux is working`.
- `grep hello hello.txt` found nothing. `grep` is case-sensitive: the file has `Hello` with a capital H.
- `grep -i hello hello.txt` found `Hello Linux`. `-i` means ignore case.
- `wc -l hello.txt` gave 3 lines. `wc -w hello.txt` gave 9 words.
- The pipe `|` sends the output of one command into the next command.
  - `cat hello.txt | grep Linux` showed the 3 lines with Linux.
  - `ls | wc -l` gave 3, for the 3 items in the folder: `hello.txt`, `hello.c`, and `hello`.
- `history` showed 47 commands for the whole first session.

## Typos I hit

- `sl --install` instead of `wsl --install`. The `w` was missing, so it was not a real command.
- `cal hello.txt` instead of `cat hello.txt`. `cal` is a calendar command and was not installed. `cat` is the one that shows a file.

## What is next

- Permissions
- Processes
- A small script
- Then create the `linux-fundamentals` GitHub repo and put these notes and exercises in it
