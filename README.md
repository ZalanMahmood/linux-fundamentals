# Linux Fundamentals

Learning Linux one step at a time — commands, notes, scripts and exercises.

This course was built for embedded test and validation work: building C
programs, running tests, checking logs, talking to boards over serial,
and using Git from the terminal. Each day folder has detailed notes with
what each command is, what it is used for, and why it matters.

## Course contents

### Module 1: Linux basics
Terminal, pwd, whoami, ls, cd, what Linux is, WSL and Ubuntu.

### Module 2: Files and folders
mkdir, cp, mv, rm, echo with > and >>, cat, nano.

### Module 3: Reading and searching files
grep including -i, wc, pipes, history.

### Module 4: Permissions and users
ls -l, chmod +x, file ownership, sudo.

### Module 5: Processes
ps, ps aux, background jobs with &, jobs, kill.

### Module 6: Bash scripts
What Bash is, shebang, variables, if and else, arguments with $1,
for loops.

### Module 7: Building C on Linux
gcc, make and Makefile, CMake and CMakeLists.txt, header files,
object files and linking, two-file build with greet.c and greet.h.

### Module 8: Python on Linux
Running Python scripts, shebang, reading files, checking a log for
PASS/FAIL, arguments with sys.argv, pip, venv, pyserial,
requirements.txt.

### Module 9: Networking and remote machines
ping, IP addresses, ssh, SSH keys, scp, starting and stopping the
SSH server.

### Module 10: Git on Linux
git clone, git status, git log, git add, git commit, git push over
SSH, git pull, git diff, git restore, .gitignore, README.

### Module 11: System checks and troubleshooting
df, free, uptime, uname, /etc/os-release, nproc, du, dmesg, lsusb,
serial devices in /dev, journalctl, top.

### Module 12: Final project
final-project/ — a C program that checks simulated sensor readings
against valid ranges, and a Bash script that builds it, runs it,
saves a log, counts PASS/FAIL, and reports a final result.

## Day notes

- Day 1: Modules 1-5, setup, first C program (day-01/)
- Day 2: Permissions, first script, processes (day-02/)
- Day 3: Module 6, Bash scripts (day-03/)
- Day 4: Module 7, make, CMake, headers (day-04/)
- Day 5: Module 8, Python, venv, pyserial (day-05/)
- Day 6: Module 9, ping, ssh, scp (day-06/)
- Day 7: Module 10, Git on Linux (day-07/)
- Day 8: Module 11, system checks (day-08/)
- Day 9: Module 12, final project (day-09/)

## Final project

    cd final-project
    ./run_test.sh

Builds sensor_check.c with gcc, runs it, saves test.log, counts
PASS and FAIL lines, and prints FINAL RESULT: PASS or FAIL.
Exit code 0 means PASS, 1 means FAIL.

## Related project

STM32 Nucleo and BME280 sensor project, with FreeRTOS, a Python
serial test, and a KiCad carrier board:
https://github.com/ZalanMahmood/embedded-sprint
