# Linux Day 8 Notes

Eighth Linux session: December 13, 2026, afternoon.
This session was Module 11 of the 12-module course: system checks and troubleshooting. Module 11 is now done.

Each topic starts with what it is and why you need it, then the command. That was Zalan's request on December 8.

Commands are given one line at a time, waiting for output. Text inside a file is given as one whole block, to copy-paste into the terminal with Ctrl+Shift+V. That was clarified on December 13.

## What are system checks?

**What it is:** These are the commands you run when something is wrong, or before you start work on a machine, to check its health: how much disk space is left, how much memory is free, what kernel it is running, what the system logged, and whether a USB or serial board is connected.

**Why do you need it?** In test work, a test failing is often not your code. The disk is full from logs, the board is not connected, the serial device has a different name, or the machine ran out of memory. These checks find that in one minute, before you waste an hour debugging the wrong thing.

## Disk, memory, and uptime

```bash
cd ~/linux-practice
df -h
free -h
uptime
```

- `df` means disk free. It shows each disk or filesystem, its size, how much is used, how much is available, and the percentage. `-h` means human readable, sizes in GB and MB instead of raw blocks.
- `free` shows memory, RAM. `-h` is human readable again. Look at the `available` column, that is how much memory programs can still use.
- `uptime` shows how long the machine has been running since it started, and the load average, which is how busy it has been. Load around 0 means idle, load near the number of CPU cores means fully busy.

```text
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdd       1007G  2.0G  954G   1% /
C:\             488G  187G  301G  39% /mnt/c
D:\             437G  279G  158G  64% /mnt/d
               total        used        free      shared  buff/cache   available
Mem:            15Gi       577Mi        14Gi       4.1Mi       560Mi        14Gi
Swap:          4.0Gi          0B       4.0Gi
 14:06:03 up 0 min,  1 user,  load average: 0.10, 0.03, 0.01
```

Reading `df -h`, the important lines are:

- `/` is the Linux disk: 1007G size, 2.0G used, 954G available, 1% used. Plenty of space.
- `C:\` mounted at `/mnt/c`: 488G, 39% used, 301G available. That is the Windows C drive, visible from Linux.
- `D:\` at `/mnt/d`: 437G, 64% used, 158G available.
- The many `none` and `tmpfs` lines are small virtual filesystems WSL uses internally. Ignore those.
- `/dev/sdb` at 100% is a tiny 97M read-only headers disk from Microsoft. That is normal in WSL, not a problem.

`free -h`: 15Gi total RAM, only 577Mi used, 14Gi available. Swap is 4.0Gi and unused. Swap is disk space used as extra memory when RAM is full. Zero swap used is good.

`uptime`: up 0 min, because WSL just restarted, load average 0.10, 0.03, 0.01. Almost idle.

## What system is this?

In a job, the first question on a new machine is "what is this?" Kernel version matters for drivers and USB devices, the distribution matters for which package commands work, `apt` on Ubuntu versus other tools elsewhere, and core count matters for build speed with `make`.

One command at a time:

```bash
uname -a
```

`uname` shows system information. `-a` means all: kernel name, hostname, kernel version, and architecture. The kernel is the core of Linux that talks to hardware.

```text
Linux Zalan-Asus 6.18.58.1-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC Tue Oct 27 00:24:11 UTC 2026 x86_64 GNU/Linux
```

Reading it left to right:

- `Linux` — the kernel name.
- `Zalan-Asus` — the hostname.
- `6.18.58.1-microsoft-standard-WSL2` — the kernel version. Microsoft builds this kernel for WSL2, it is not a normal Ubuntu kernel.
- `x86_64` — the CPU architecture, 64-bit Intel/AMD. Programs compiled here run on x86_64 machines. The STM32 is ARM, a different architecture, which is why it needs a cross-compiler, the Arm GNU Toolchain, to build code for it from this machine.
- `GNU/Linux` — the operating system family.

```bash
cat /etc/os-release | head -5
```

`/etc/os-release` is a file that says which Linux distribution and version this is. `head -5` shows the first 5 lines only.

```text
PRETTY_NAME="Ubuntu 26.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04.1 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
```

Ubuntu 26.04.1 LTS, codename Resolute Raccoon. LTS means Long Term Support, a stable version supported for years, which is what companies normally use.

```bash
nproc
```

```text
12
```

`nproc` shows how many CPU cores are available to Linux, 12 here. That is the number to compare load average against, and it tells you how many files `make` can compile at the same time with `make -j`. Load 0.10 on 12 cores is almost idle. Load 12 would mean fully busy.

## Folder disk usage with `du`

**What is `du`?** `du` means disk usage. `df` showed whole disks. `du` shows how much space a folder and its contents take. When a disk is full, `du` finds which folder filled it, usually logs or build folders.

```bash
du -sh ~/linux-practice
```

- `-s` means summary, one total for the folder, not every file.
- `-h` means human readable, KB, MB, GB.

```text
15M     /home/zalan/linux-practice
```

The whole practice folder is only 15M.

```bash
du -sh .venv
```

```text
14M     .venv
```

`.venv` is 14M of the 15M total. Your own code and notes are tiny, the generated environment is almost all of it. That is why `.gitignore` excludes it.

## Kernel messages with `dmesg`

**What is `dmesg`?** It shows messages from the kernel, the core of Linux. When you plug in a USB board, connect a serial device, or a driver loads or fails, the kernel logs it here. It is the first place to check when hardware is not detected: did Linux even see the device?

```bash
dmesg | tail -20
```

`tail -20` shows the last 20 lines, the most recent messages, instead of the whole log from boot. The number in brackets is seconds since the kernel started.

```text
[    0.745679] EXT4-fs (sdd): mounted filesystem dcfe0925-c5d1-4a4c-8044-a58f9fa8b07a r/w with ordered data mode. Quota mode: none.
[    1.538913] ACPI: AC: AC Adapter [AC1] (on-line)
[    1.548228] ACPI: battery: Slot [BAT1] (battery present)
[    1.885576] kvm_intel: Using Hyper-V Enlightened VMCS
[  130.343689] MemoryReclaim (160): drop_caches: 3
```

- `EXT4-fs (sdd): mounted filesystem ... r/w` — the Linux disk was mounted read/write at boot. EXT4 is the Linux filesystem type.
- `misc dxg: ... Ioctl failed` lines are WSL graphics driver messages. Harmless in WSL, ignore them.
- `ACPI: battery: Slot [BAT1] (battery present)` — Linux can see the laptop battery through WSL.
- `kvm_intel: Using Hyper-V Enlightened VMCS` — WSL runs inside Microsoft Hyper-V virtualisation.
- `MemoryReclaim` — WSL gave unused memory back to Windows.

On a real lab Linux machine, when you plug in a Nucleo board, `dmesg | tail` would show new lines at the end saying a USB device was detected and which serial device name it got. That name is what your Python script opens, instead of COM3 on Windows.

## USB devices with `lsusb`

**What is `lsusb`?** It lists USB devices Linux can see, with vendor and product IDs. If your board is plugged in but your script cannot find it, `lsusb` tells you if Linux sees the hardware at all. If it is not in `lsusb`, the problem is cable, power, or driver, not your code.

```bash
lsusb
```

```text
Command 'lsusb' not found, but can be installed with:
sudo apt install usbutils
```

Same pattern as before: the tool is not installed, and Ubuntu tells you the package name.

```bash
sudo apt install usbutils -y
lsusb
```

After installing, `lsusb` showed nothing, just the prompt back. That means Linux in WSL sees no USB devices. Windows owns the USB hardware and does not pass devices to WSL by default, so a Nucleo board would not appear here unless attached to WSL with a special tool. On a real Linux machine, `lsusb` would list the board.

An empty result is still useful information: the tool works, there are simply no devices to show.

Note from the session: the Nucleo was not connected to the computer at this time. Even on a real Linux machine, an unplugged board would not appear in `lsusb` or `/dev/ttyACM*`.

## Serial devices in `/dev`

**What is `/dev`?** In Linux, hardware devices appear as files in the `/dev` folder. A serial port is a file like `/dev/ttyUSB0` or `/dev/ttyACM0`. Your Python pyserial script opens that file to talk to the board, the same way it opened COM3 on Windows. `tty` is the old name for a terminal, and serial ports kept that name.

**Why do you need it?** When a test script says "port not found", you run `ls /dev/tty*` to see which serial devices actually exist, and what they are called. The name can change when you unplug and replug a board, `ttyACM0` can become `ttyACM1`, and your script must use the new name.

```bash
ls /dev/tty*
```

The long list is normal:

- `/dev/tty0` to `/dev/tty63` are virtual terminals, the text consoles Linux provides.
- `/dev/ttyS0` to `/dev/ttyS7` are traditional serial ports. In WSL these are virtual, not real hardware ports.
- There is no `/dev/ttyACM0` or `/dev/ttyUSB0`. Those are the names a USB serial board gets. `ttyACM` is for boards like the Nucleo, which appears as a USB modem class device. `ttyUSB` is for USB-to-serial adapter cables. Neither is present, because the board was not connected and Windows owns the USB hardware.

Check specifically for board devices:

```bash
ls /dev/ttyACM* /dev/ttyUSB* 2>/dev/null || echo "no USB serial board found"
```

- `2>/dev/null` hides the error message if no files match. `/dev/null` is a special file that throws away anything written to it.
- `||` means "or". If the first command fails, run the second one, the `echo`.

```text
no USB serial board found
```

In a lab, after plugging in a board, this same command would print `/dev/ttyACM0`, and that is the port name your Python script would open.

## System log with `journalctl`

**What is `journalctl`?** It shows the system log, messages from services and programs, with times. When a service fails to start, like SSH earlier, or a test program crashes in the background, the reason is usually in the journal. `dmesg` was kernel messages, `journalctl` is everything else.

```bash
journalctl -n 10 --no-pager
```

- `-n 10` shows the last 10 lines only.
- `--no-pager` prints directly to the terminal instead of opening a scrolling viewer you have to quit with `q`.

```text
Dec 13 14:21:13 Zalan-Asus systemd[1]: packagekit.service: Deactivated successfully.
Dec 13 14:22:39 Zalan-Asus chronyd[238]: Detected falseticker 91.189.91.111 (ntp-bootstrap.ubuntu.com)
Dec 13 14:22:39 Zalan-Asus chronyd[238]: Selected source 185.125.190.122 (1.ntp.ubuntu.com)
```

Each line is time, hostname, program name with its process ID in brackets, then the message.

- `systemd[1]: packagekit.service: Deactivated successfully` — a background service finished and stopped cleanly. `systemd` manages services, like `ssh.service` earlier. Process ID 1 means it is the first program started at boot.
- `chronyd` messages are time synchronisation. The machine checks NTP servers on the internet to keep its clock correct, and picks the most reliable one. "Falseticker" means a time server disagreed with the others, so it was ignored. Normal, nothing to fix.

In a lab, if a test service failed, you would run `journalctl -u service-name` to see only that service's messages, and the error would be there with a time.

## CPU and memory now with `top`

**What is `top`?** It shows running processes sorted by CPU use, updating live, like Task Manager on Windows. `ps` from Module 5 is a one-time list. `top` is the live, sorted version, for finding which program is slowing the machine down.

```bash
top -b -n 1 | head -15
```

- `-b` means batch mode, print once instead of live updating.
- `-n 1` means one snapshot.
- `head -15` shows the first 15 lines.
- Without those options, `top` takes over the terminal and you quit it with `q`.

```text
top - 14:25:22 up 20 min,  1 user,  load average: 0.12, 0.07, 0.02
Tasks:  27 total,   1 running,  26 sleeping,   0 stopped,   0 zombie
%Cpu(s):  0.0 us,  0.0 sy,  0.0 ni,100.0 id,  0.0 wa,  0.0 hi,  0.0 si,  0.0 st
MiB Mem :  15804.8 total,  15016.8 free,    572.5 used,    412.1 buff/cache
MiB Swap:   4096.0 total,   4096.0 free,      0.0 used.  15232.3 avail Mem
```

The machine is idle: 100% CPU idle, 27 tasks mostly sleeping, memory mostly free, swap unused.

That finished Module 11: disk, memory, uptime, kernel and distribution, cores, folder size, kernel messages, USB, serial devices, system log, and `top`.

## Commands learned

| Command | What it does |
|---|---|
| `df -h` | Disk space, human readable |
| `free -h` | Memory, human readable |
| `uptime` | How long running, and load average |
| `uname -a` | Kernel, hostname, architecture |
| `cat /etc/os-release` | Distribution and version |
| `nproc` | Number of CPU cores |
| `du -sh <folder>` | Size of a folder |
| `dmesg \| tail -20` | Last 20 kernel messages |
| `lsusb` | List USB devices |
| `ls /dev/tty*` | List terminal and serial device files |
| `ls /dev/ttyACM* /dev/ttyUSB*` | Check for a USB serial board |
| `journalctl -n 10 --no-pager` | Last 10 system log lines |
| `top -b -n 1` | One snapshot of processes by CPU use |

## Why this matters for test and firmware work

- A full disk, no memory, or a missing board causes test failures that look like code bugs. These checks separate machine problems from code problems in one minute.
- `dmesg` and `lsusb` answer "did Linux see the hardware?" before you debug a script.
- Serial device names in `/dev` are what pyserial opens on Linux, instead of COM3 on Windows. Names can change after replugging.
- `journalctl` is where a failed service explains itself, with a time.
- Kernel, distribution, and architecture decide which drivers, packages, and compiled programs will work on a machine.

## What is next

- Module 12: Final project — a script that builds a C program, runs it, checks PASS/FAIL, and saves a log, then add it to the linux-fundamentals repo.
- At the very end, update the README with the full course contents, as decided on December 13.
