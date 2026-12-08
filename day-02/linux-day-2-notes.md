# Linux Day 2 Notes

Second Linux session: December 8, 2026, evening.
Day 1 was the same day, earlier: WSL and Ubuntu install, first commands, and the first C program.

From this session on, each topic starts with what it is and why you need it, then the command. That was Zalan's request at the end of this session: he knows how to run commands in a terminal, he wants to know what they are, what they are used for, and why he needs them.

## Getting back into Linux

**What it is:** after restarting PowerShell, Ubuntu is still there. `wsl` opens it again. Your files are not deleted by restarting PowerShell.

**Why you need it:** you will open and close the terminal many times in test work. You need to get back to the same folder and the same files quickly.

```bash
wsl
cd ~/linux-practice
pwd
ls
```

What it showed:

```text
/home/zalan/linux-practice
hello  hello.c  hello.txt
```

All three files from Day 1 were still there.

## What is the `hello` file?

**What it is:** `hello` with no extension is the compiled program. `hello.c` is the source code you wrote, the text you can read and edit. `hello.txt` is just a text file with lines in it.

**Why it matters:** in a job you will see both kinds of files side by side: source code you can read, and the program built from it that you run. Do not open or edit the compiled program. It is machine code, not text.

It was made from `hello.c` by:

```bash
gcc hello.c -o hello
```

You run it with `./hello`, and it prints `Hello from Linux`. If you delete it by mistake, make it again from `hello.c` with the same `gcc` command.

## Scripts: `first-script.sh`

**What it is:** a script is commands saved in a file, so you can run them again with one command instead of typing them every time.

**Why you need it:** this is how you automate a test. Run the build, run the test, save the result to a file, all in one script, instead of typing each step by hand every time.

Create it with a heredoc:

```bash
cat > first-script.sh << 'EOF'
#!/bin/bash
echo "My first Linux script"
EOF
```

- `#!/bin/bash` is the first line of a script. It tells Linux to run the file with bash.
- `echo "My first Linux script"` prints that line.

Check it:

```bash
cat first-script.sh
```

```text
#!/bin/bash
echo "My first Linux script"
```

## Permissions: `ls -l` and `chmod +x`

**What they are:** Linux decides who can read, write, or run a file. Those are the file's permissions.

**Why you need them:** a script will not run until you give it execute, run, permission. In test work you will often get a script or a test program and need to make it runnable, or check why it says "permission denied".

Check the permissions first:

```bash
ls -l first-script.sh
```

```text
-rw-r--r-- 1 zalan zalan 41 Dec  8 16:23 first-script.sh
```

`-rw-r--r--` means you can read and write it, but there is no `x`, so you cannot run it yet.

Add run permission:

```bash
chmod +x first-script.sh
```

`chmod` changes permissions. `+x` adds execute, run, permission.

Check the change:

```bash
ls -l first-script.sh
```

```text
-rwxr-xr-x 1 zalan zalan 41 Dec  8 16:23 first-script.sh
```

The `x` is there now, so it can run.

Run it:

```bash
./first-script.sh
```

```text
My first Linux script
```

## Making the script do more

**What it is:** editing the script in `nano`, the same editor used for `hello.txt` on Day 1.

**Why you need it:** a test script grows one step at a time. You add a command, run it again, and check the output.

Add these two lines after the first `echo` line, so the file looks like this:

```bash
#!/bin/bash
echo "My first Linux script"
date
pwd
```

- `date` shows the current date and time.
- `pwd` shows the folder you are in.

Save with Ctrl+O, press Enter, exit with Ctrl+X, then run it again:

```bash
./first-script.sh
```

```text
My first Linux script
Tue Dec  8 16:30:50 EST 2026
/home/zalan/linux-practice
```

## Processes: `ps`

**What it is:** a process is a program that is running right now. Every running program has a PID, a process number, which is how Linux identifies it.

**Why you need it:** when a test program freezes, or a serial program is still holding a port, you need to see what is running and stop the right one. This is the same kind of problem as the COM3 "access denied" in the sprint, where an old terminal was still holding the port.

Show the processes in this terminal:

```bash
ps
```

```text
    PID TTY          TIME CMD
    317 pts/0    00:00:00 bash
    686 pts/0    00:00:00 ps
```

- PID 317 is `bash`, your terminal shell.
- PID 686 is `ps`, the command you just ran.

Show all processes on the system, not just yours:

```bash
ps aux | head -10
```

```text
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.0  24596 15564 ?        Ss   16:21   0:00 /sbin/init
root           2  0.0  0.0   3820  2524 hvc0     Sl+  16:21   0:00 /init
root           3  0.0  0.0   3680  2224 hvc0     S+   16:21   0:00 init-watcher
root           8  0.0  0.0   3820  2296 hvc0     Sl+  16:21   0:00 plan9 --control-socket 7 --log-level 4 --server-fd 8 --pipe-fd 10 --log-truncate
root          45  0.0  0.1  50652 17260 ?        S<s  16:21   0:00 /usr/lib/systemd/systemd-journald
systemd+      80  0.0  0.0  22416 14484 ?        Ss   16:21   0:00 /usr/lib/systemd/systemd-resolved
root          88  0.0  0.0  34932 12196 ?        Ss   16:21   0:00 /usr/lib/systemd/systemd-udevd
root         107  0.0  0.0   2888  2012 ?        Ss   16:21   0:00 /bin/sh /usr/lib/systemd/scripts/chronyd-starter.sh -n -F 1
root         108  0.0  0.0   4472  3136 ?        Ss   16:21   0:00 /usr/sbin/cron -f -P
```

The columns are USER, who is running it, PID, its number, %CPU and %MEM, how much it is using, and COMMAND, the program. PID 1 is `/sbin/init`, the first process Linux starts. `head -10` shows only the first 10 lines, so it does not fill the screen.

## Background processes, `jobs`, and `kill`

**What they are:** `&` at the end of a command runs it in the background, so you get your prompt back while it keeps running. `jobs` shows your background jobs. `kill %1` stops job number 1.

**Why you need them:** a long test runs in the background so your terminal stays free. `kill` stops a test that is stuck.

First try:

```bash
sleep 60 &
jobs
```

```text
[1] 730
[1]+  Done                       sleep 60
```

It already said Done, because 60 seconds had passed before `jobs` was run. It finished on its own.

Second try, run these quickly one after the other:

```bash
sleep 60 &
jobs
kill %1
jobs
```

```text
[1] 774
[1]+  Running                    sleep 60 &
[1]+  Terminated                 sleep 60
```

This time it was still Running, and `kill %1` stopped it, so it said Terminated.

## Commands learned

| Command | What it does |
|---|---|
| `wsl` | Open Ubuntu again from PowerShell |
| `cat > first-script.sh << 'EOF'` | Make a script file with a heredoc |
| `ls -l first-script.sh` | Show a file with its permissions |
| `chmod +x first-script.sh` | Add run permission to a file |
| `./first-script.sh` | Run a script in this folder |
| `date` | Show the current date and time |
| `ps` | Show processes in this terminal |
| `ps aux \| head -10` | Show all processes, first 10 lines |
| `sleep 60 &` | Run a command in the background |
| `jobs` | Show background jobs |
| `kill %1` | Stop background job number 1 |

## Why these commands matter for test work

The point is not the commands themselves. The point is: find files, read logs, find errors, build code, run tests automatically, and stop stuck programs. That is what a test and validation engineer does on Linux every day.

- Finding and organising files: go to a folder, copy a file, clean old builds, without a mouse.
- Reading files: `cat` for a quick look at a log or config, `nano` for changing a small file on a test machine where VS Code is not there.
- Searching logs: a serial log can have 10,000 lines. You do not read all of it. `grep` finds only the lines with `ERROR` or `FAIL`, like the Python serial test did, and `wc` tells you how many there are. The pipe `|` joins them, so `cat log.txt | grep ERROR | wc -l` means "show me how many error lines are in this log".
- Building C: `gcc` turns C code into a program that runs. Most embedded build systems call it behind the scenes.
- Scripts: save the steps once, run them again with one command.
- Processes: start a long test in the background, see what is running, stop a stuck test or a program still holding a serial port.

## What is next

- Variables and `if` in a script.
- Add these Day 2 notes to the `linux-fundamentals` repo, as `day-02/linux-day-2-notes.md`.
- From now on, each topic starts with what it is and why you need it, then the command.
