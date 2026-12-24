# soanpapdi — Ubuntu RDP + SSH

Ephemeral Ubuntu (24.04) desktop with XFCE GUI, XRDP (3389) and SSH (22),
exposed through bore.pub TCP tunnels from a GitHub Actions runner.

## Use

1. Actions → **Ubuntu RDP + SSH (soanpapdi)** → Run workflow
   (username/password inputs, defaults `ubuntu` / `SoanPapdi@2026`).
2. When the "Start SSH and RDP tunnels" step finishes, `CONNECTION.txt`
   is committed to this repo with the live `bore.pub:<port>` endpoints.
3. **Microsoft Remote Desktop (Android):** PC name = `RDP_HOSTPORT`,
   Username/Password = the workflow inputs.
4. **SSH:** `ssh ubuntu@bore.pub -p <SSH_PORT>`

The runner stays alive for up to 6 hours, then GitHub terminates it.

> This uses a free GitHub Actions runner as a temporary remote desktop.
> Change the password input before running, and rotate any tokens you
> paste into chats.
