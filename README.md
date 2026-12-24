# soanpapdi — Ubuntu RDP + SSH

Ephemeral Ubuntu (24.04) desktop with XFCE GUI, XRDP (3389) and SSH (22),
exposed through Pinggy TCP tunnels from a GitHub Actions runner.
Pinggy free tunnels expire after 60 minutes, so the workflow restarts
them every 50 minutes and updates `CONNECTION.txt` with new endpoints.

## Use

1. Actions → **Ubuntu RDP + SSH (soanpapdi)** → Run workflow
   (username input, default `ubuntu`). The password comes from the
   `RDP_PASSWORD` Actions secret and is never printed or committed.
2. When the "Start SSH and RDP tunnels" step finishes, `CONNECTION.txt`
   is committed to this repo with the live `*.run.pinggy-free.link:<port>` endpoints.
3. **Microsoft Remote Desktop (Android):** PC name = `RDP_HOSTPORT`,
   Username/Password = the workflow inputs.
4. **SSH:** `ssh ubuntu@<SSH_HOST> -p <SSH_PORT>`

The runner stays alive for up to 6 hours, then GitHub terminates it.

> This uses a free GitHub Actions runner as a temporary remote desktop.
> Change the password input before running, and rotate any tokens you
> paste into chats.
