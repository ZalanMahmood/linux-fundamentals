# Linux Day 5 Notes

Fifth Linux session: December 12, 2026, evening, and December 13, 2026, morning.
This session was Module 8 of the 12-module course: Python on Linux. Module 8 is now done.

Each topic starts with what it is and why you need it, then the command. That was Zalan's request on December 8.

## What is Python on Linux?

**What it is:** Python is a programming language that runs directly, with no compile step like C. On Linux, test engineers use Python to automate checks: run a program, read its output or a log file, look for PASS or FAIL, and save the result.

**Why do you need it?** The BME280 Python serial test was written on Windows. On Linux it is the same Python, but now it can also control Linux tools, files, and serial devices. Many embedded test jobs ask for Python with Linux together, for exactly this.

Check Python is installed:

```bash
cd ~/linux-practice
pwd
python3 --version
```

```text
Python 3.14.4
```

## First Python script

**What is a Python script?** It is a text file ending in `.py`, with Python commands inside. Unlike C, you do not compile it first. You run it directly with `python3`, and Python reads and runs it line by line.

```bash
cat > hello.py << 'EOF'
print("Hello from Python on Linux")
name = "Zalan"
print(f"My name is {name} and I am learning Linux")
EOF
python3 hello.py
```

```text
Hello from Python on Linux
My name is Zalan and I am learning Linux
```

The `f"..."` is an f-string. It lets you put a variable inside text with `{name}`, like `$NAME` in Bash.

## Shebang and running a script directly

**What is a shebang?** The shebang is the first line of a script, starting with `#!`. The name comes from "sharp" for `#` and "bang" for `!`.

```text
#!/usr/bin/env python3
```

It tells Linux: "run this file with Python 3."

- `#!/bin/bash` in Bash scripts, like `first-script.sh`, means run this with Bash.
- `#!/usr/bin/env python3` in Python scripts, like `hello.py`, means run this with Python 3.

Without a shebang, Linux does not know what program to use, so you must type `python3 hello.py` yourself. With a shebang and execute permission, you can run `./hello.py` directly.

```bash
chmod +x hello.py
ls -l hello.py
./hello.py
```

```text
-rwxr-xr-x 1 zalan zalan 126 Dec 12 20:45 hello.py
Hello from Python on Linux
My name is Zalan and I am learning Linux
```

The `x` in `-rwxr-xr-x` means it can run.

## Editing a file vs rewriting it

Question from the session: every time you edit a file, do you have to rewrite the whole thing, like adding just one line?

No. Rewriting the whole small file with `cat > file << 'EOF'` is a teaching way, so the complete file is clear. In real work you edit only the part you need:

- `nano file` — edit part of an existing file in the terminal. Move to the line, type the change, save with Ctrl+O, Enter, exit with Ctrl+X. This is the normal way for small edits.
- VS Code — for bigger files, like the STM32 project. Open the file, change one line, save.
- `echo ... >> file` — append a line to the end only, without touching the rest.

So:

- `cat > file << 'EOF'` = create a new file, or replace a small file completely.
- `nano file` = edit part of an existing file.
- `echo ... >> file` = add to the end only.

For a real test script with 200 lines, you would never rewrite it to change one line.

## Reading a file with Python

**Why do you need it?** Test work is mostly reading files: a log from a device, a test result, a config. Python can open a file, read it line by line, and check each line. That is the same idea as `cat` and `grep`, but now you can make decisions in code.

```bash
cat > read-file.py << 'EOF'
#!/usr/bin/env python3
with open("hello.txt") as f:
    for line in f:
        print(line.strip())
EOF
python3 read-file.py
```

- `open("hello.txt")` opens the file.
- `with` closes it automatically when you finish, even if there is an error.
- `for line in f` reads one line at a time.
- `line.strip()` removes the newline at the end, so you do not get blank lines.
- The spaces at the start are indentation. Python uses indentation to show what is inside the `with` and inside the `for`, instead of `{ }` like C. Use 4 spaces.

### Indentation error

The first try had no indentation, and Python gave:

```text
  File "/home/zalan/linux-practice/read-file.py", line 3
    for line in f:
    ^^^
IndentationError: expected an indented block after 'with' statement on line 2
```

Python was saying: after `with open(...) as f:` on line 2, it expected the next line to be indented, but `for line in f:` started at the left edge.

Fixed by editing in `nano`, not rewriting:

- `for` line: 4 spaces at the start, because it is inside `with`.
- `print` line: 8 spaces at the start, because it is inside `for`.

Then:

```bash
cat read-file.py
python3 read-file.py
```

```text
#!/usr/bin/env python3
with open("hello.txt") as f:
    for line in f:
        print(line.strip())
Hello Linux
I am learning Linux
Linux is working
```

## Checking a log for PASS and FAIL

**Why do you need it?** A device or test program writes a log. Instead of reading it yourself, Python counts how many tests passed and failed, and tells you the result. That is what the BME280 Python test did, just with serial lines instead of a file.

First make a small test log:

```bash
cat > test.log << 'EOF'
Test 1 PASS
Test 2 PASS
Test 3 FAIL
Test 4 PASS
EOF
```

Then `check-log.py`:

```python
#!/usr/bin/env python3
passed = 0
failed = 0
with open("test.log") as f:
    for line in f:
        if "PASS" in line:
            passed = passed + 1
        if "FAIL" in line:
            failed = failed + 1
print(f"Passed: {passed}")
print(f"Failed: {failed}")
```

Indentation: `for` is 4 spaces, `if` is 8 spaces, `passed = ...` is 12 spaces. The last two `print` lines have no spaces, because they are outside the `with` and the `for`.

- `"PASS" in line` checks if the word PASS is inside that line, like `grep PASS`.
- `passed = passed + 1` adds one to the count each time.

The same indentation error happened again, and was fixed in `nano` without help this time:

```bash
python3 check-log.py
```

```text
Passed: 3
Failed: 1
```

## Arguments with `sys.argv`

**Why do you need it?** The script only checked `test.log`. With an argument, the same script can check any log file, without editing it each time. This is like `./check-file.sh hello.txt` in Bash.

In Python, arguments come from `sys.argv`:

- `sys.argv[0]` is the script name, `check-log.py`
- `sys.argv[1]` is the first argument after it, the file name

Edited in `nano`, not rewritten:

1. Add a new line after the shebang: `import sys`
2. Change `with open("test.log") as f:` to `with open(sys.argv[1]) as f:`

Then:

```bash
python3 check-log.py test.log
```

```text
Passed: 3
Failed: 1
```

## `pip` and virtual environments — December 13, 2026

**What is `pip`?** `pip` is Python's package installer. Python itself comes with basic tools, but extra libraries, like `pyserial` for talking to a serial port, are installed with `pip`. `pip` was used on Windows to install pyserial for the BME280 test.

**What is a virtual environment, or venv?** It is a private folder for one project's Python packages. Without it, every project shares the same packages, and one project can break another by installing a different version. With a venv, each project has its own clean set.

**Why do you need it?** Test jobs often have a project folder with its own venv, so the test runs the same on every machine. You will see instructions like "activate the venv, then run the test."

Reopen Ubuntu and check:

```bash
wsl
cd ~/linux-practice
pip3 --version
python3 -m venv --help | head -5
```

```text
Command 'pip3' not found, but can be installed with:
sudo apt install python3-pip
```

`pip3` is not installed for the system Python, but `venv` is available. That is fine, because a venv brings its own `pip` inside it. That is the clean way on Linux, you do not install packages into the system Python.

Create a venv:

```bash
python3 -m venv .venv
```

It makes a hidden folder called `.venv` in `linux-practice`, with its own Python and its own `pip`. The dot at the start means it is hidden in a normal `ls`.

The first try failed:

```text
The virtual environment was not created successfully because ensurepip is not
available.  On Debian/Ubuntu systems, you need to install the python3-venv
package using the following command.

    apt install python3.14-venv
```

Ubuntu splits Python into pieces, and the venv piece was not installed yet, same as `stdio.h` was missing for gcc at first.

Install it, delete the failed folder, and create it again:

```bash
sudo apt install python3.14-venv -y
rm -rf .venv
python3 -m venv .venv
ls -a
```

`-rf` on `rm` means delete the folder and everything inside it, without asking. Be careful with `rm -rf` in real work, check the folder name first, because there is no recycle bin in Linux.

```text
.   .venv           Makefile  check-file.sh  first-script.sh  greet.h  hello.c   hello.txt     test.log
..  CMakeLists.txt  build     check-log.py   greet.c          hello    hello.py  read-file.py
```

### `ls -a` means?

`ls` lists files in a folder. `-a` means "all", including hidden files.

In Linux, a file or folder whose name starts with a dot is hidden, like `.venv`. A normal `ls` does not show it. `ls -a` shows everything, hidden and normal, including:

- `.venv` — the virtual environment, hidden because it starts with a dot
- `.` — this folder itself
- `..` — the folder above this one. `cd ..` goes up one level.

Other hidden files in real projects are `.git` for Git, and `.env` for settings. They are hidden so you do not delete or change them by mistake, but `ls -a` lets you check they are there.

## Activating the venv

**What does activating mean?** It tells this terminal, "use the Python and pip inside `.venv`, not the system ones." The prompt changes to show `(.venv)` at the start, so you always know it is active. You activate it once each time you open a new terminal for this project.

```bash
source .venv/bin/activate
which python
which pip
pip --version
```

`which` shows the full path of a command.

```text
(.venv) zalan@Zalan-Asus:~/linux-practice$ which python
/home/zalan/linux-practice/.venv/bin/python
(.venv) zalan@Zalan-Asus:~/linux-practice$ which pip
/home/zalan/linux-practice/.venv/bin/pip
(.venv) zalan@Zalan-Asus:~/linux-practice$ pip --version
pip 25.1.1 from /home/zalan/linux-practice/.venv/lib/python3.14/site-packages/pip (python 3.14)
```

Both paths start with `/home/zalan/linux-practice/.venv/`, so the venv Python and pip are being used.

## Installing pyserial

**Why pyserial?** It lets Python open a serial port and read lines from a board. On Windows that was COM3. On Linux a serial device has a name like `/dev/ttyUSB0` or `/dev/ttyACM0`. The Python code is almost the same, only the port name changes.

```bash
pip install pyserial
pip list
python -c "import serial; print(serial.__version__)"
```

`-c` means run this small piece of Python code directly, without making a file.

```text
Successfully installed pyserial-3.5
Package  Version
-------- -------
pip      25.1.1
pyserial 3.5
3.5
```

pyserial 3.5, the same version used on Windows, and Python can import it.

## `requirements.txt`

**What is `requirements.txt`?** It is a small file listing the packages a project needs, with versions. In a real job, you clone a project, make a venv, run `pip install -r requirements.txt`, and you get exactly the same packages. Interviewers like to see this file in a repo.

```bash
pip freeze > requirements.txt
cat requirements.txt
deactivate
```

`pip freeze` prints the installed packages in the format `name==version`. The `>` saves it into the file.

```text
pyserial==3.5
```

`deactivate` leaves the venv. The prompt loses the `(.venv)` part, which means you are back to the system Python.

That finished Module 8: Python scripts, shebang, reading files, checking a log, arguments, `pip`, venv, and `requirements.txt`.

## Commands learned

| Command | What it does |
|---|---|
| `python3 --version` | Check the Python version |
| `python3 hello.py` | Run a Python script |
| `./hello.py` | Run a script directly, with shebang and `chmod +x` |
| `nano file` | Edit part of an existing file |
| `python3 check-log.py test.log` | Run a script with a file name argument |
| `ls -a` | List all files, including hidden dot files |
| `python3 -m venv .venv` | Create a virtual environment |
| `source .venv/bin/activate` | Activate the venv in this terminal |
| `which python` / `which pip` | Show which Python / pip is being used |
| `pip install pyserial` | Install a package into the venv |
| `pip list` | List installed packages |
| `pip freeze > requirements.txt` | Save the package list with versions |
| `deactivate` | Leave the venv |

## Why this matters for test and firmware work

- Python on Linux is the main test automation tool: read logs, count PASS/FAIL, talk to serial devices.
- A venv plus `requirements.txt` makes a test project run the same on every machine.
- Indentation is part of Python syntax. An `IndentationError` means a block is not indented correctly, and the error tells you the line.
- Editing in `nano` or VS Code is the normal way to change code. Rewriting a whole file is only for creating a small new file.

## What is next

- Module 9: Networking and remote machines — `ping`, `ssh`, `scp`.
