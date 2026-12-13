# Linux Day 6 Notes

Sixth Linux session: December 13, 2026, morning.
This session was Module 9 of the 12-module course: networking and remote machines. Module 9 is now done.

Each topic starts with what it is and why you need it, then the command. That was Zalan's request on December 8.

## What is networking on Linux?

**What it is:** It is how your Linux machine talks to other machines: a test board on the network, a server in a lab, or the internet. Three tools cover most of it: `ping` to check a machine is reachable, `ssh` to log into another machine's terminal, and `scp` to copy files to or from it.

**Why do you need it?** Embedded test work is often remote. The board is in a lab, not on your desk. You `ssh` into the Linux machine connected to it, run tests there, and `scp` the log files back. If something does not connect, `ping` is the first check.

## `ping`

**What is `ping`?** It sends small packets to a machine and waits for replies. If replies come back, the machine is reachable and you can see how long each reply took. If nothing comes back, there is a network problem, or the machine is off.

Start with your own machine, called `localhost`, then a name on the internet:

```bash
ping -c 3 localhost
ping -c 3 google.com
```

`-c 3` means send 3 packets, then stop. Without it, `ping` runs forever until you press Ctrl+C.

```text
PING localhost (127.0.0.1) 56(84) bytes of data.
64 bytes from localhost (127.0.0.1): icmp_seq=1 ttl=64 time=0.027 ms
64 bytes from localhost (127.0.0.1): icmp_seq=2 ttl=64 time=0.029 ms
64 bytes from localhost (127.0.0.1): icmp_seq=3 ttl=64 time=0.042 ms

--- localhost ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2043ms
rtt min/avg/max/mdev = 0.027/0.032/0.042/0.006 ms
```

```text
PING google.com (142.250.139.113) 56(84) bytes of data.
64 bytes from lcyyzb-in-f113.1e100.net (142.250.139.113): icmp_seq=1 ttl=113 time=20.5 ms
64 bytes from lcyyzb-in-f113.1e100.net (142.250.139.113): icmp_seq=2 ttl=113 time=14.1 ms
64 bytes from lcyyzb-in-f113.1e100.net (142.250.139.113): icmp_seq=3 ttl=113 time=18.6 ms

--- google.com ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2004ms
rtt min/avg/max/mdev = 14.116/17.734/20.452/2.663 ms
```

Both worked with 0% packet loss.

- `localhost` is `127.0.0.1`, your own machine. Replies took about 0.03 ms, because the packet never left the computer.
- `google.com` was turned into the IP address `142.250.139.113` by DNS, and replies took about 14 to 20 ms, because they travelled over the internet and back.

DNS is the system that turns a name like `google.com` into an IP address, which is the numeric address machines actually use. Pinging a name tests DNS as well as the network.

## Your own IP address

**What is an IP address?** It is the numeric address of a machine on a network, like a house address. Other machines use it to send data to you. `127.0.0.1` is special, it always means "myself". Your real network address is different, and in WSL it is an address Windows gives to the Linux virtual machine.

```bash
hostname
hostname -I
ip addr | head -20
```

- `hostname` is your machine's name.
- `hostname -I` shows its IP address or addresses.
- `ip addr` shows all network interfaces, which are the connections, like Wi-Fi or Ethernet, and the address on each. `| head -20` shows only the first 20 lines.

```text
Zalan-Asus
172.21.242.198
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc mq state UP group default qlen 1000
    link/ether 00:15:5d:83:85:36 brd ff:ff:ff:ff:ff:ff
    inet 172.21.242.198/20 brd 172.21.255.255 scope global eth0
```

Two network interfaces:

- `lo` is loopback, address `127.0.0.1`. That is "myself", the one `ping localhost` used. It never leaves the computer.
- `eth0` is the real network connection, address `172.21.242.198`. In WSL, Windows gives Linux this private address, so Linux can reach the internet through Windows. `eth` is short for Ethernet, the wired network type, even though WSL is virtual.

Note: the WSL address can change when WSL restarts. It is not a fixed address for other machines to connect to.

## `ssh`

**What is `ssh`?** SSH means Secure Shell. It lets you log into another Linux machine's terminal over the network, encrypted, so nobody can read your password or commands. After you connect, your terminal is controlling that other machine, not your own. You type `exit` to come back.

**Why do you need it?** In a lab, the test board is connected to a Linux machine you cannot sit at. You `ssh` into that machine from your desk, run the test, and read the log. It is the main way engineers work on remote Linux machines.

The form is:

```bash
ssh username@machine-address
```

For example, `ssh zalan@192.168.1.50` would log in as user `zalan` on the machine at that address.

Check the tool, then try connecting to your own machine:

```bash
ssh -V
ssh localhost
```

```text
OpenSSH_10.2p1 Ubuntu-2ubuntu3.5, OpenSSL 3.5.5 27 Jan 2026
ssh: connect to host localhost port 22: Connection refused
```

- `ssh -V` shows OpenSSH 10.2, the SSH client is installed.
- `ssh localhost` says connection refused on port 22.

**What is a port?** An IP address gets data to the right machine. A port number gets it to the right program on that machine, like an apartment number in a building. SSH uses port 22. Web servers use port 80 for HTTP and 443 for HTTPS.

Connection refused on port 22 means the machine is reachable, `ping` proved that, but no SSH server program is listening on port 22. `ssh` is the client, the program you run. The other machine must be running an SSH server, called `sshd`, listening for connections.

## SSH keys

**What is an SSH key pair?** It is two files that work together:

- A private key, kept secret on your machine. Never share it, never put it in GitHub.
- A public key, which you copy to the remote machine, or to GitHub. It is safe to share.

When you connect, the remote machine checks that your private key matches the public key it has. If it matches, you are in, no password needed. It is more secure than a password, and it is what you will use for Git in Module 10 as well.

### Which password is which?

Question from the session: is the passphrase the same as the Linux password?

No. There are three different passwords:

1. **Your Linux password** — set when Ubuntu was installed, for user `zalan`. Used for `sudo`, like installing CMake and `python3.14-venv`. Only for this WSL machine.
2. **The remote machine's password** — when you `ssh zalan@192.168.1.50`, it asks for the password of user `zalan` on that other machine. That could be a different password, set by whoever runs that machine.
3. **The SSH key passphrase** — an extra password that locks your private key file itself. If someone steals the private key file, they still cannot use it without this passphrase.

For this practice key, no passphrase was set. That is fine for learning, and common for a personal key on your own computer. For a work key, companies often ask you to set a passphrase.

Generate a key pair:

```bash
ssh-keygen -t ed25519 -C "zalan.mhz@gmail.com"
```

- `-t ed25519` is the key type, a modern and secure one.
- `-C` is a comment, usually your email, so you know whose key it is.
- Press Enter to accept the default file, `~/.ssh/id_ed25519`.
- Press Enter twice for no passphrase.

```text
Generating public/private ed25519 key pair.
Enter file in which to save the key (/home/zalan/.ssh/id_ed25519):
Created directory '/home/zalan/.ssh'.
Enter passphrase for "/home/zalan/.ssh/id_ed25519" (empty for no passphrase):
Enter same passphrase again:
Your identification has been saved in /home/zalan/.ssh/id_ed25519
Your public key has been saved in /home/zalan/.ssh/id_ed25519.pub
```

Then look at the files, but do not print the private key:

```bash
ls -l ~/.ssh
cat ~/.ssh/id_ed25519.pub
```

```text
total 8
-rw------- 1 zalan zalan 411 Dec 13 10:13 id_ed25519
-rw-r--r-- 1 zalan zalan 101 Dec 13 10:13 id_ed25519.pub
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGRLKJ/U8iZcsRirzC9Pvo99tUJ+V6rWN2J6FLCmxwDG zalan.mhz@gmail.com
```

Look at the permissions:

- `id_ed25519` is `-rw-------`. Only you can read or write it. That is the private key, keep it secret. Do not `cat` it or send it anywhere.
- `id_ed25519.pub` is `-rw-r--r--`. Anyone can read it. That is the public key, safe to copy to a remote machine or GitHub.

The fingerprint and the randomart picture shown by `ssh-keygen` are just a short way to identify the key. You do not need to remember them.

## Practising with a real SSH server

To practise a real SSH login and a real `scp` file copy, turn on the SSH server on this same machine and log into yourself. That is how it would work in a lab, just with `localhost` instead of a lab address.

Check if the server program is installed:

```bash
which sshd
ls /usr/sbin/sshd
```

It was not installed, only the client. That is why `ssh localhost` was refused.

Install the server:

```bash
sudo apt install openssh-server -y
ls /usr/sbin/sshd
```

```text
/usr/sbin/sshd
```

In a lab job, the server would already be running on the lab machine, you would only use the client. Here both sides are needed on one machine to learn.

Start it:

```bash
sudo service ssh start
ss -tln | grep 22
```

**What is a service?** A service is a program that runs in the background, waiting to do work, like the SSH server waiting for logins on port 22. `service ssh start` starts it, `service ssh stop` stops it, and `service ssh status` checks if it is running. A service is the managed, proper version of a background process from Module 5.

- `ss` shows network connections and listening ports.
- `-t` means TCP, the main network protocol SSH uses.
- `-l` means listening, waiting for connections.
- `-n` means show numbers, port 22, not names.
- `| grep 22` filters to lines with 22.

```text
LISTEN 0      4096          0.0.0.0:22        0.0.0.0:*
LISTEN 0      4096             [::]:22           [::]:*
```

`LISTEN ... 0.0.0.0:22` means the SSH server is now waiting for connections on port 22. Before, nothing was listening, so the connection was refused.

## Logging in with the key

On a remote machine, your public key goes into a file called `~/.ssh/authorized_keys`. That file is the list of keys allowed to log in as that user.

Here the remote machine is yourself, so do it locally:

```bash
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
ssh localhost
```

- `>>` appends your public key to the authorized list, without deleting anything already there.
- `chmod 600` means only you can read and write it. SSH refuses to use the file if other users can change it, for security.

In a real job, there is a tool `ssh-copy-id user@machine` that does this copying for you over the network, after you log in once with a password. Here it was done by hand, to see what it does.

The first connection asks:

```text
The authenticity of host 'localhost (127.0.0.1)' can't be established.
ED25519 key fingerprint is: SHA256:W61CD7pgSkPbI/osTZEz5Ay+FPs4CouzWTDFJgozXrI
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'localhost' (ED25519) to the list of known hosts.
Welcome to Ubuntu 26.04.1 LTS (GNU/Linux 6.18.58.1-microsoft-standard-WSL2 x86_64)
```

Type `yes` and press Enter. That is SSH checking the remote machine's identity, so you do not connect to a fake machine by mistake. It saves that identity in `~/.ssh/known_hosts`. Next time it will not ask.

The key worked, with no password asked:

```bash
whoami
pwd
exit
```

```text
zalan
/home/zalan
logout
Connection to localhost closed.
```

- After login, `pwd` was `/home/zalan`, the home folder, not `linux-practice`. A remote login starts in the home folder of that user on that machine.
- `exit` closed the connection and brought the terminal back to `~/linux-practice`, where it started.

## `scp`

**What is `scp`?** `scp` means Secure Copy. It copies files between machines over SSH, with the same encryption and the same key login. If `ssh` is logging in to run commands, `scp` is copying a file without logging in.

**Why do you need it?** You run a test on a lab machine, then copy the log file back to your computer to read it. Or you copy a new firmware file to the lab machine before testing. That is `scp` work.

The form is:

```bash
scp source destination
```

A remote side is written as `user@machine:path`, or just `machine:path` if the username is the same.

Copy the test log out through SSH, as if to a remote machine, then copy it back:

```bash
scp test.log localhost:~/remote-test.log
ls -l ~/remote-test.log
cat ~/remote-test.log
scp localhost:~/remote-test.log ./copied-back.log
cat copied-back.log
```

```text
test.log          100%   48    57.9KB/s   00:00
-rw-r--r-- 1 zalan zalan 48 Dec 13 10:25 /home/zalan/remote-test.log
Test 1 PASS
Test 2 PASS
Test 3 FAIL
Test 4 PASS
remote-test.log   100%   48    94.8KB/s   00:00
Test 1 PASS
Test 2 PASS
Test 3 FAIL
Test 4 PASS
```

Both copies worked at 100%, with the key and no password.

## Stopping the SSH server

Stop the SSH server when you finish practising:

```bash
sudo service ssh stop
```

**Why stop it?** A listening server is a door into your machine. In WSL it is mostly protected by Windows, but the good habit is: only run a server when you need it. In a lab, the server stays on because people need to connect. On your own laptop, you turn it off when you finish.

It said:

```text
Stopping 'ssh.service', but its triggering units are still active:
ssh.socket
```

Ubuntu uses socket activation for SSH. The `ssh.socket` unit listens on port 22, and when a connection comes in, it starts `ssh.service` to handle it. Stopping only the service is not enough, the socket is still listening and would start it again on the next connection.

Check, then stop both:

```bash
ss -tln | grep 22
sudo systemctl stop ssh.socket
sudo systemctl stop ssh.service
ss -tln | grep 22
```

The first check still showed `LISTEN ... :22`. After stopping both units, the second check showed nothing, just the prompt back with no output. That means no program is listening on port 22, the SSH door is closed.

That finished Module 9: `ping`, IP addresses, `ssh`, SSH keys, and `scp`.

## Commands learned

| Command | What it does |
|---|---|
| `ping -c 3 localhost` | Check your own machine is reachable |
| `ping -c 3 google.com` | Check internet and DNS |
| `hostname` / `hostname -I` | Machine name / IP address |
| `ip addr` | Show network interfaces and addresses |
| `ssh -V` | Check the SSH client version |
| `ssh user@machine` | Log into a remote machine |
| `ssh-keygen -t ed25519` | Make an SSH key pair |
| `cat ~/.ssh/id_ed25519.pub` | Show the public key, safe to share |
| `sudo apt install openssh-server -y` | Install the SSH server |
| `sudo service ssh start` | Start the SSH server |
| `ss -tln \| grep 22` | Check if port 22 is listening |
| `scp file machine:path` | Copy a file to a remote machine |
| `scp machine:path ./file` | Copy a file back from a remote machine |
| `sudo systemctl stop ssh.socket` | Stop the SSH socket listener |
| `exit` | Log out of an SSH session |

## Why this matters for test and firmware work

- `ping` is the first check when a lab machine or board does not connect. It separates "machine unreachable" from "program not running".
- Connection refused means reachable, but nothing listening on that port. That points at the service, not the network.
- SSH keys are the normal login for lab machines and for GitHub. The private key never leaves your machine, the public key is copied to the other side.
- `scp` is how test logs come back and firmware files go out, over the same secure connection.

## What is next

- Module 10: Git on Linux — `git status`, `git add`, `git commit`, `git push`, from the Linux terminal.
