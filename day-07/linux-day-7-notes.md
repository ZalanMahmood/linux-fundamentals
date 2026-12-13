# Linux Day 7 Notes

Seventh Linux session: December 13, 2026, morning.
This session was Module 10 of the 12-module course: Git on Linux. Module 10 is now done.

Each topic starts with what it is and why you need it, then the command. That was Zalan's request on December 8.

## What is Git?

**What it is:** Git is a version control system. It records every change to your files, with a message saying what changed, so you can see history, undo mistakes, and share code with other people through GitHub. The embedded-sprint and linux-fundamentals repos were used before through the website and VS Code. Now Git is used from the Linux terminal, which is how it works in a lab or on a remote machine.

**Why do you need it?** Every embedded and test job uses Git daily. The commands are the same on Windows, Linux, and a remote server. If you can use Git in a terminal, you can work anywhere, including over `ssh` with no desktop.

## Checking Git and identity

The name and email are stamped on every commit you make. On Windows the Git identity is "Zalan Mahmood" and zalan.mhz@gmail.com, so commits link to the GitHub account. Linux has its own settings, separate from Windows.

```bash
git --version
git config --global user.name
git config --global user.email
```

```text
git version 2.53.0
```

Git 2.53.0 is installed, but the name and email were not set in Linux yet. The commands gave no output, which means empty.

Set them to the same identity as Windows:

```bash
git config --global user.name "Zalan Mahmood"
git config --global user.email "zalan.mhz@gmail.com"
git config --global user.name
git config --global user.email
```

```text
Zalan Mahmood
zalan.mhz@gmail.com
```

**What does `--global` mean?** It means this setting applies to all Git projects for your Linux user, not just one folder. It is saved in a hidden file, `~/.gitconfig`. You set it once, and every commit after that is stamped with this name and email.

## Cloning a repo

**What is `git clone`?** It downloads a copy of a repo from GitHub to your machine, including all its history. After cloning, you have a local folder you can work in, commit changes, and push them back to GitHub. This is how you start work on any project in a job: clone, work, commit, push.

```bash
cd ~
git clone https://github.com/ZalanMahmood/linux-fundamentals.git
cd linux-fundamentals
ls
git status
git log --oneline -5
```

```text
day-01  day-02  day-03  day-04  day-05  day-06
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
5678858 (HEAD -> main, origin/main, origin/HEAD) Add Day 6 Linux notes
f2e596a Add Day 5 Linux notes
f23433f Add Day 4 Linux notes
c6a9b92 Add Day 3 Linux notes
29881cd Add Day 2 Linux notes
```

- `git status` shows the state of your local copy: which branch you are on, and whether any files changed since the last commit.
- `git log --oneline -5` shows the last 5 commits, one line each.
- `On branch main` — a branch is a line of work. `main` is the main line.
- `Your branch is up to date with 'origin/main'` — `origin` is GitHub, the remote copy. Your local copy matches it.
- `nothing to commit, working tree clean` — no files changed since the last commit.
- `HEAD` in the log means the commit you are currently on, the latest one.

## Creating a README

The repo had no README yet. A README is the front page of a repo on GitHub, it explains what the project is. Interviewers read it first.

Copy-paste the whole block into the terminal with **Ctrl+Shift+V**. Ctrl+V alone does not paste in a Linux terminal.

```bash
cat > README.md << 'EOF'
# Linux Fundamentals
Learning Linux one step at a time — commands, notes, scripts and exercises.
## Progress
- Day 1: Linux basics, files, searching
- Day 2: Scripts, permissions, processes
- Day 3: Bash variables, if, loops
- Day 4: Building C with make and CMake, header files
- Day 5: Python on Linux, pip and venv
- Day 6: Networking, ssh and scp
EOF
git status
```

```text
On branch main
Your branch is up to date with 'origin/main'.

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        README.md

nothing added to commit but untracked files present (use "git add" to track)
```

Untracked means Git sees a new file, but it is not part of the repo history yet, until you add and commit it.

## `git add` and `git commit`

**What is `git add`?** It puts a file into the staging area, which is a waiting area for the next commit. You choose which changes go into a commit by adding them. Changes you do not add stay out of that commit.

**What is `git commit`?** It saves the staged changes into history, with a message. A commit is a snapshot you can go back to. The message should say what changed and why, in a short line.

```bash
git add README.md
git status
git commit -m "Add README with course progress"
git log --oneline -3
git status
```

`-m` means the commit message follows, in quotes.

```text
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
        new file:   README.md

[main a4aca4f] Add README with course progress
 1 file changed, 9 insertions(+)
 create mode 100644 README.md
a4aca4f (HEAD -> main) Add README with course progress
5678858 (origin/main, origin/HEAD) Add Day 6 Linux notes
f2e596a Add Day 5 Linux notes
On branch main
Your branch is ahead of 'origin/main' by 1 commit.
  (use "git push" to publish your local commits)

nothing to commit, working tree clean
```

Ahead by 1 commit means you have a commit locally that GitHub does not have yet. That is what `git push` uploads.

## `git push` and SSH keys for GitHub

**What is `git push`?** It sends your local commits to the remote repo on GitHub, so other people, and you on another machine, can see them. The opposite is `git pull`, which downloads new commits from GitHub to your machine.

To push, GitHub must know it is really you. Cloning a public repo needs no login, anyone can read it. Pushing needs proof. GitHub does not accept your account password for this anymore.

This is where the SSH key from Module 9 comes in. You add the public key to your GitHub account once, then Git over SSH proves it is you with the private key, no password each time. Same idea as logging into a lab machine, GitHub is just another remote machine.

The public key, the `.pub` file, is safe to share. The private key stays on your machine and is never sent.

The public key was added to the GitHub account ZalanMahmood with the name "Zalan-Asus WSL", in Settings, SSH and GPG keys. GitHub asked to confirm with the account password, sudo mode, before adding it.

Check where the repo pushes to:

```bash
git remote -v
```

`remote` means the GitHub copy. `-v` means verbose, show the addresses.

```text
origin  https://github.com/ZalanMahmood/linux-fundamentals.git (fetch)
origin  https://github.com/ZalanMahmood/linux-fundamentals.git (push)
```

Change the address from HTTPS to SSH, test the key, and push:

```bash
git remote set-url origin git@github.com:ZalanMahmood/linux-fundamentals.git
git remote -v
ssh -T git@github.com
git push
```

```text
origin  git@github.com:ZalanMahmood/linux-fundamentals.git (fetch)
origin  git@github.com:ZalanMahmood/linux-fundamentals.git (push)
The authenticity of host 'github.com (140.82.114.4)' can't be established.
ED25519 key fingerprint is: SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'github.com' (ED25519) to the list of known hosts.
Hi ZalanMahmood! You've successfully authenticated, but GitHub does not provide shell access.
Enumerating objects: 4, done.
Counting objects: 100% (4/4), done.
Writing objects: 100% (3/3), 525 bytes | 525.00 KiB/s, done.
To github.com:ZalanMahmood/linux-fundamentals.git
   5678858..a4aca4f  main -> main
```

- `ssh -T git@github.com` greeted the account as ZalanMahmood. The key works. "GitHub does not provide shell access" is normal, GitHub only allows Git commands over SSH, not a login shell.
- `git push` uploaded commit `a4aca4f`. The README is now on GitHub, pushed from the Linux terminal, not through the website.

## `git diff` and `git restore`

**What is `git diff`?** It shows exactly what changed in a file since the last commit, line by line. Lines removed start with `-`, lines added start with `+`. You check the diff before committing, so you do not commit a mistake or a password by accident.

**What is `git restore`?** It throws away changes to a file and brings back the last committed version. It is the undo button for a file you edited by mistake. Careful: restored changes are gone, Git cannot bring them back, because they were never committed.

Try it safely on the README:

```bash
echo "- Module 10: Git on Linux" >> README.md
git status
git diff
```

```text
Changes not staged for commit:
        modified:   README.md

diff --git a/README.md b/README.md
index 7650ecb..afc14f4 100644
--- a/README.md
+++ b/README.md
@@ -7,3 +7,4 @@ Learning Linux one step at a time — commands, notes, scripts and exercises.
 - Day 4: Building C with make and CMake, header files
 - Day 5: Python on Linux, pip and venv
 - Day 6: Networking, ssh and scp
+- Module 10: Git on Linux
```

`git diff` shows exactly one added line, with `+` at the start. The `@@ -7,3 +7,4 @@` line means: starting at line 7, the old file had 3 lines in this section, the new file has 4. You do not need to memorise that, just read the `+` and `-` lines.

Undo it:

```bash
git restore README.md
git status
cat README.md
```

```text
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
```

The change is gone, working tree clean, README back to the committed version.

## `git pull`

**What is `git pull`?** It downloads new commits from GitHub and updates your local copy. You run it before starting work, in case you, or a teammate, pushed changes from another machine. Push sends your commits up, pull brings their commits down.

```bash
git pull
```

```text
Already up to date.
```

## `.gitignore`

**What is `.gitignore`?** It is a file listing files Git should ignore and never commit. Build folders, virtual environments, and compiled programs should not go into Git, because they are generated, large, and different on each machine. Only source code and notes belong in the repo.

The practice folder has exactly those: the `build` folder, `.venv`, and the compiled `hello` program.

Copy-paste the whole block into the terminal with **Ctrl+Shift+V**:

```bash
cat > .gitignore << 'EOF'
.venv/
build/
__pycache__/
*.o
hello
EOF
```

- `.venv/` and `build/` ignore those folders.
- `__pycache__/` is Python's generated cache folder.
- `*.o` ignores all object files from C builds.
- `hello` ignores the compiled program.

Then commit and push it, the full workflow again. Copy-paste with **Ctrl+Shift+V**:

```bash
git pull
cat .gitignore
git status
git add .gitignore
git commit -m "Add .gitignore for build and venv folders"
git push
```

```text
Already up to date.
.venv/
build/
__pycache__/
*.o
hello
[main 58d008b] Add .gitignore for build and venv folders
 1 file changed, 5 insertions(+)
 create mode 100644 .gitignore
To github.com:ZalanMahmood/linux-fundamentals.git
   a4aca4f..58d008b  main -> main
```

That finished Module 10: clone, status, log, add, commit, push over SSH, diff, restore, pull, and `.gitignore`.

## Copy-pasting into the terminal

Question from the session: an easy way to create a file, copy-pasting the text all at once instead of typing each line.

- Select the whole code block, copy with Ctrl+C.
- Click in the Linux terminal.
- Paste with **Ctrl+Shift+V**, or right-click in the terminal. Ctrl+V alone does not paste in a Linux terminal.
- The terminal accepts many lines at once. A pasted heredoc block runs line by line by itself, and finishes at `EOF`.
- The other easy way is VS Code: open the folder, make a new file, paste the text, save. For a big file that is easier to see.

From now on, file contents are given in one code block, with a reminder that they can be copy-pasted with Ctrl+Shift+V.

## Commands learned

| Command | What it does |
|---|---|
| `git --version` | Check the Git version |
| `git config --global user.name "..."` | Set the name stamped on commits |
| `git config --global user.email "..."` | Set the email stamped on commits |
| `git clone <address>` | Download a repo with its history |
| `git status` | Show branch and changed files |
| `git log --oneline -5` | Show the last 5 commits, one line each |
| `git add <file>` | Stage a file for the next commit |
| `git commit -m "message"` | Save staged changes into history |
| `git remote -v` | Show the GitHub addresses for fetch and push |
| `git remote set-url origin <address>` | Change the remote address, e.g. HTTPS to SSH |
| `ssh -T git@github.com` | Test that GitHub recognises your SSH key |
| `git push` | Upload local commits to GitHub |
| `git pull` | Download new commits from GitHub |
| `git diff` | Show exactly what changed, line by line |
| `git restore <file>` | Throw away changes, back to last commit |

## Why this matters for test and firmware work

- Clone, work, add, commit, push is the daily workflow in every engineering job.
- SSH keys are how you push to GitHub and log into lab machines without a password each time.
- `git diff` before committing stops mistakes and secrets going into history.
- `.gitignore` keeps generated files, build folders and venvs out of the repo. Only source and notes belong there.
- A README is the front page of a repo. Interviewers read it first.

## What is next

- Module 11: System checks and troubleshooting — `df`, `free`, `uname`, `dmesg`, USB and serial devices.
