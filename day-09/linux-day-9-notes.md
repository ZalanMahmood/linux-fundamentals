# Linux Day 9 Notes

Ninth Linux session: December 14, 2026.
This session was Module 12 of the 12-module course: the final project. Module 12 is now done, and that finishes all 12 modules.

Each topic starts with what it is and why you need it, then the command. That was Zalan's request on December 8.

Commands are given one line at a time, waiting for output. Text inside a file is given as one whole block, to copy-paste into the terminal with Ctrl+Shift+V. That was clarified on December 13.

## What is the final project?

**What it is:** One small project that uses everything together: a C program, a Bash script that builds it, runs it, checks PASS/FAIL in the output, and saves a log. Then commit and push it to the linux-fundamentals repo from the terminal.

**Why do you need it?** This is exactly the shape of test work: build, run, check results automatically, save evidence in a log. In an interview you can open the repo and explain it in one minute. It also proves the course ended with something working, not just notes.

Plan:

1. `sensor_check.c` — a small C program that simulates sensor readings and prints PASS/FAIL lines, like the BME280 test.
2. `run_test.sh` — a Bash script that compiles it with `gcc`, runs it, saves output to `test.log`, counts PASS and FAIL, and prints a final result.
3. Run it, check the log, prove the FAIL path works.
4. Commit and push both files to the repo from Linux. The compiled program and log stay out, `.gitignore` covers them.

Work happened in the repo clone, so the project was already in the right place.

## Pull first

The local clone was behind GitHub because Day 7 and Day 8 notes were added through the website. Pull them down first.

```bash
cd ~/linux-fundamentals && git pull
```

`&&` means run the second command only if the first one succeeds. `git pull` downloads new commits into the clone.

```text
From github.com:ZalanMahmood/linux-fundamentals
   58d008b..aa3e02b  main       -> origin/main
Updating 58d008b..aa3e02b
Fast-forward
 day-07/linux-day-7-notes.md | 354 +++++++++++++++++++++++++++++++++++++++++++++
 day-08/linux-day-8-notes.md | 290 +++++++++++++++++++++++++++++++++++++++++
 2 files changed, 644 insertions(+)
```

"Fast-forward" means the local copy simply moved forward, no conflicts.

```bash
mkdir final-project && cd final-project
```

## The C program: sensor_check.c

It simulates three sensor readings, temperature, pressure, humidity, checks each against a valid range, the same ranges as the Python BME280 test, and prints PASS or FAIL for each.

Text inside a file, copy the whole block and paste into the terminal with Ctrl+Shift+V:

```bash
cat > sensor_check.c << 'EOF'
#include <stdio.h>

int check_range(const char *name, double value, double min, double max, const char *unit)
{
    if (value >= min && value <= max) {
        printf("%s: %.2f %s PASS\n", name, value, unit);
        return 1;
    } else {
        printf("%s: %.2f %s FAIL (valid %.2f to %.2f)\n", name, value, unit, min, max);
        return 0;
    }
}

int main(void)
{
    double temperature = 24.50;   /* degrees C */
    double pressure    = 1013.25; /* hPa */
    double humidity    = 45.00;   /* percent */

    int passed = 0;
    passed += check_range("Temperature", temperature, 15.0, 35.0, "C");
    passed += check_range("Pressure", pressure, 900.0, 1050.0, "hPa");
    passed += check_range("Humidity", humidity, 0.0, 100.0, "%");

    printf("Passed: %d of 3\n", passed);

    if (passed == 3) {
        return 0;
    } else {
        return 1;
    }
}
EOF
```

Notes:

- `check_range` is a function, like the greet function in Module 7. It returns 1 for PASS, 0 for FAIL.
- `return 0` from `main` means success. `return 1` means failure. The Bash script reads this exit code to decide the final result. That is how programs report success or failure to scripts.
- `%.2f` works here because this is Linux gcc with the full C library, unlike the STM32 nano printf where it printed blank.

## Compile and run by hand first

Before writing the script, compile and run once by hand, to see it work.

```bash
gcc -Wall -o sensor_check sensor_check.c && ./sensor_check
```

- `gcc` compiles the C file. `-o sensor_check` names the output program.
- `-Wall` means warn about all common problems, unused variables, missing returns, that kind of thing. Good practice, companies build with warnings on.
- `&&` runs the program only if compiling succeeds.

```text
Temperature: 24.50 C PASS
Pressure: 1013.25 hPa PASS
Humidity: 45.00 % PASS
Passed: 3 of 3
```

Three PASS, no warnings.

```bash
echo $?
```

```text
0
```

`$?` is a Bash variable holding the exit code of the last command. `0` means success, because the program returned 0. The script uses this to decide PASS or FAIL overall, without reading the text.

## The Bash script: run_test.sh

The script automates it: build, run, save log, count PASS/FAIL, print final result.

Text inside a file, copy the whole block and paste with Ctrl+Shift+V:

```bash
cat > run_test.sh << 'EOF'
#!/bin/bash

# Build the C program, run it, save a log, and report PASS or FAIL.

LOG_FILE="test.log"

echo "Building sensor_check.c..."
if ! gcc -Wall -o sensor_check sensor_check.c; then
    echo "BUILD FAILED"
    exit 1
fi
echo "Build OK"

echo "Running sensor_check..."
./sensor_check | tee "$LOG_FILE"
RESULT=${PIPESTATUS[0]}

PASS_COUNT=$(grep -c "PASS" "$LOG_FILE")
FAIL_COUNT=$(grep -c "FAIL" "$LOG_FILE")

echo "------------------------------"
echo "PASS lines: $PASS_COUNT"
echo "FAIL lines: $FAIL_COUNT"
echo "Log saved to $LOG_FILE"

if [ "$RESULT" -eq 0 ] && [ "$FAIL_COUNT" -eq 0 ]; then
    echo "FINAL RESULT: PASS"
    exit 0
else
    echo "FINAL RESULT: FAIL"
    exit 1
fi
EOF
```

What each part does:

- `#!/bin/bash` is the shebang from Module 6, run this file with Bash.
- `LOG_FILE="test.log"` is a variable, so the log name is in one place.
- `if ! gcc ...; then` means if the build fails, print BUILD FAILED and exit with code 1. The `!` means NOT.
- `./sensor_check | tee "$LOG_FILE"` runs the program, shows output on screen, and saves it to the log at the same time. `tee` splits output to screen and file.
- `RESULT=${PIPESTATUS[0]}` saves the exit code of `sensor_check`, not of `tee`. With a pipe, `$?` would give the last command in the pipe, so `PIPESTATUS` is how you get the first command's result.
- `grep -c "PASS"` counts matching lines, `-c` means count, from Module 3.
- The final `if` checks both the exit code and the FAIL count, then prints FINAL RESULT and exits 0 or 1, so another script or a CI system can read it.

```bash
chmod +x run_test.sh
./run_test.sh
```

`chmod +x` is the permission step from Module 4. Without `x`, you cannot run it as `./run_test.sh`.

```text
Building sensor_check.c...
Build OK
Running sensor_check...
Temperature: 24.50 C PASS
Pressure: 1013.25 hPa PASS
Humidity: 45.00 % PASS
Passed: 3 of 3
------------------------------
PASS lines: 3
FAIL lines: 0
Log saved to test.log
FINAL RESULT: PASS
```

The whole flow works: build, run, log, count, FINAL RESULT: PASS.

```bash
cat test.log
```

```text
Temperature: 24.50 C PASS
Pressure: 1013.25 hPa PASS
Humidity: 45.00 % PASS
Passed: 3 of 3
```

The log contains only the program output. The script's own messages, Building, Build OK, FINAL RESULT, are not in the log, because `tee` only saved the program's output. That is deliberate: the log is evidence of what the program did.

## Prove the FAIL path works

A test that only ever passes proves nothing. Change the temperature to an invalid value, 50 degrees, outside the 15 to 35 range.

```bash
sed -i 's/24.50/50.00/' sensor_check.c
./run_test.sh
```

**What is `sed`?** A text editor for scripts. `s/old/new/` means substitute, replace old text with new text. `-i` means edit the file in place, instead of printing the result. It is how you change one line in a file without opening an editor, useful in automation.

```text
Building sensor_check.c...
Build OK
Running sensor_check...
Temperature: 50.00 C FAIL (valid 15.00 to 35.00)
Pressure: 1013.25 hPa PASS
Humidity: 45.00 % PASS
Passed: 2 of 3
------------------------------
PASS lines: 2
FAIL lines: 1
Log saved to test.log
FINAL RESULT: FAIL
```

The FAIL path works correctly. Temperature failed, the script counted it, FINAL RESULT: FAIL, and the log saved that evidence.

Note the count is right: PASS lines 2, not 3. The "Passed: 2 of 3" line does not contain the word PASS in capitals, so `grep -c "PASS"` does not count it. Case sensitivity, from Module 3, working in your favour here.

Restore the good value and run once more, to leave everything in a passing state:

```bash
sed -i 's/50.00/24.50/' sensor_check.c
./run_test.sh
```

Back to PASS, 3 of 3, FINAL RESULT: PASS.

## Project README

A short README inside the project folder, so anyone opening it knows what it is and how to run it. Created as `final-project/README.md` with a heredoc, copy-paste whole block with Ctrl+Shift+V.

One lesson from the session: a heredoc block must not contain a line that is only ``` inside it when pasted from chat, because that breaks the code block in the chat message. The first attempt contained inner code fences and left the terminal waiting at a `>` prompt. Ctrl+C cancelled it, nothing was saved, and the second version without inner fences worked. Ctrl+C stops the current command and brings back the normal prompt.

```bash
ls -l
```

```text
total 32
-rw-r--r-- 1 zalan zalan   962 Dec 14 11:14 README.md
-rwxr-xr-x 1 zalan zalan   693 Dec 14 11:08 run_test.sh
-rwxr-xr-x 1 zalan zalan 16000 Dec 14 11:12 sensor_check
-rw-r--r-- 1 zalan zalan   867 Dec 14 11:12 sensor_check.c
-rw-r--r-- 1 zalan zalan    91 Dec 14 11:12 test.log
```

`run_test.sh` and `sensor_check` have `x`, executable. The others do not, correct.

## Update .gitignore

So the compiled program and log are never committed by accident:

```bash
printf 'sensor_check\n*.log\n' >> ../.gitignore
cat ../.gitignore
```

- `printf` prints text with `\n` for new lines, same as making the Makefile in Module 7 so the Tab was correct.
- `>>` appends to the file instead of replacing it, from Module 2.
- `../.gitignore` is the file one folder up, in the repo root.
- `*.log` means any file ending in `.log`, in any folder.

```text
.venv/
build/
__pycache__/
*.o
hello
sensor_check
*.log
```

## Commit and push from Linux

```bash
git status
```

```text
On branch main
Your branch is up to date with 'origin/main'.

Changes not staged for commit:
        modified:   ../.gitignore

Untracked files:
        ./
```

Modified `.gitignore`, untracked `final-project/` shown as `./` because you are inside it, and no `sensor_check` binary or `test.log` listed. The ignore rules work.

```bash
git add ../.gitignore sensor_check.c run_test.sh README.md
git status
```

`git add` puts these four files in the staging area, the snapshot you are preparing, from Module 10. Naming them one by one is safer than `git add .`, because you choose exactly what goes in.

```text
Changes to be committed:
        modified:   ../.gitignore
        new file:   README.md
        new file:   run_test.sh
        new file:   sensor_check.c
```

Perfect staging: modified `.gitignore`, three new files, no binary, no log.

```bash
git commit -m "Add final project: sensor check test in C and Bash"
```

```text
[main f2a32f1] Add final project: sensor check test in C and Bash
 4 files changed, 99 insertions(+)
 create mode 100644 final-project/README.md
 create mode 100755 final-project/run_test.sh
 create mode 100644 final-project/sensor_check.c
```

Notice `create mode 100755 final-project/run_test.sh`. Mode 755 means executable, Git saved the `x` permission. When someone clones the repo, `run_test.sh` will already be executable. The other files are 100644, normal files.

```bash
git push
```

```text
To github.com:ZalanMahmood/linux-fundamentals.git
   aa3e02b..f2a32f1  main -> main
```

Push uses the SSH key from Modules 9 and 10, no password. The final project is live on GitHub, pushed from Linux.

## Update the main README with full course contents

Decided on December 13: update the README with the full course contents at the very end, after Module 12, so later you can see what you learned. This was the end, so it was done now.

```bash
cd ~/linux-fundamentals
cat > README.md << 'EOF'
# Linux Fundamentals
... full 12-module course contents, day notes list,
    final project instructions, related STM32 project link ...
EOF
git diff README.md
```

`git diff` shows exactly which lines changed, `+` for added, `-` for removed, from Module 10. The old short progress list was removed, the full course contents added. The diff was long, so Git opened a pager, a scrolling viewer with a `:` prompt at the bottom. Press `q` to quit it, same `q` as in `top` and `journalctl`. Ctrl+Z pauses it in the background instead, shown as `[1]+ Stopped git diff README.md`. That does no harm, `fg` brings it back, then `q` quits, and it ends when the terminal closes.

```bash
git add README.md
git commit -m "Update README with full course contents"
git push
```

```text
[main 59d1f48] Update README with full course contents
 1 file changed, 80 insertions(+), 7 deletions(-)
To github.com:ZalanMahmood/linux-fundamentals.git
   f2a32f1..59d1f48  main -> main
```

The README on GitHub now shows the full 12-module course contents, what each module covered, the day notes list, and how to run the final project. Anyone opening the repo can see what was learned.

## Commands learned

| Command | What it does |
|---|---|
| `gcc -Wall -o sensor_check sensor_check.c` | Compile with warnings on |
| `echo $?` | Exit code of the last command, 0 means success |
| `./run_test.sh` | Build, run, log, count PASS/FAIL, final result |
| `tee` | Show output on screen and save to file at the same time |
| `${PIPESTATUS[0]}` | Exit code of the first command in a pipe |
| `grep -c "PASS" test.log` | Count matching lines |
| `sed -i 's/old/new/' file` | Replace text in a file, in place |
| `printf 'text\n' >> file` | Append lines to a file |
| `git add <files>` | Stage exactly the files you name |
| `q` in a pager | Quit the scrolling viewer |

## Why this matters for test and firmware work

- Build, run, check automatically, save evidence: that is the daily shape of test automation. This project is that shape in miniature.
- Exit codes are how programs talk to scripts and CI systems. 0 is PASS, non-zero is FAIL. No human needs to read the output.
- A log file is evidence. The script messages stay on screen, the program output goes in the log.
- Proving the FAIL path works matters as much as the PASS path. A test that cannot fail is not a test.
- `.gitignore` keeps generated files, binaries and logs, out of the repo. Only source, scripts, and notes are committed.
- The executable permission on `run_test.sh` is saved in Git, so a fresh clone can run it immediately.

## Course complete

All 12 modules are done:

1. Linux basics
2. Files and folders
3. Reading and searching files
4. Permissions and users
5. Processes
6. Bash scripts
7. Building C on Linux
8. Python on Linux
9. Networking and remote machines
10. Git on Linux
11. System checks and troubleshooting
12. Final project

Repo: https://github.com/ZalanMahmood/linux-fundamentals

Next stage, decided December 13: interview prep and resume update in the Job Readiness chat, then applying. No further course first.
