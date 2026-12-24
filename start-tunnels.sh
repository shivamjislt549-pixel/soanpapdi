#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

for f in pinggy-ssh.pid pinggy-rdp.pid; do
  if [ -f "$f" ]; then kill "$(cat "$f")" 2>/dev/null || true; fi
done
sleep 1

mkdir -p ~/.ssh
if [ ! -f ~/.ssh/pinggy ]; then
  ssh-keygen -t ed25519 -f ~/.ssh/pinggy -N "" -q
fi

nohup ssh -p 443 -i ~/.ssh/pinggy -o IdentitiesOnly=yes -o BatchMode=yes \
  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  -o ServerAliveInterval=30 -R 0:127.0.0.1:22 tcp@free.pinggy.io \
  > pinggy-ssh.log 2>&1 < /dev/null &
echo $! > pinggy-ssh.pid

nohup ssh -p 443 -i ~/.ssh/pinggy -o IdentitiesOnly=yes -o BatchMode=yes \
  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  -o ServerAliveInterval=30 -R 0:127.0.0.1:3389 tcp@free.pinggy.io \
  > pinggy-rdp.log 2>&1 < /dev/null &
echo $! > pinggy-rdp.pid

for i in $(seq 1 30); do
  if grep -q 'tcp://' pinggy-ssh.log 2>/dev/null && grep -q 'tcp://' pinggy-rdp.log 2>/dev/null; then break; fi
  sleep 2
done

SSH_ADDR=$(grep -oE 'tcp://[^[:space:]]+' pinggy-ssh.log | head -n1 | sed 's#tcp://##')
RDP_ADDR=$(grep -oE 'tcp://[^[:space:]]+' pinggy-rdp.log | head -n1 | sed 's#tcp://##')
echo "SSH_ADDR=$SSH_ADDR"
echo "RDP_ADDR=$RDP_ADDR"
if [ -z "$SSH_ADDR" ] || [ -z "$RDP_ADDR" ]; then
  echo "--- pinggy-ssh.log ---"; cat pinggy-ssh.log || true
  echo "--- pinggy-rdp.log ---"; cat pinggy-rdp.log || true
  exit 1
fi

{
  echo "soanpapdi Ubuntu RDP + SSH"
  echo "=========================="
  echo "RDP_HOSTPORT=$RDP_ADDR"
  echo "SSH_HOSTPORT=$SSH_ADDR"
  echo "SSH_COMMAND=ssh $RDP_USER@${SSH_ADDR%%:*} -p ${SSH_ADDR##*:}"
  echo "USERNAME=$RDP_USER"
  echo "MICROSOFT_RDC_ANDROID_PCNAME=$RDP_ADDR"
  echo "STARTED_UTC=$(date -u '+%Y-%m-%d %H:%M:%S')"
  echo "NOTE=Pinggy free tunnels expire after 60 minutes; this workflow restarts them every 50 minutes and updates this file with new endpoints."
} | tee CONNECTION.txt

if [ -n "$GITHUB_STEP_SUMMARY" ]; then
  {
    echo "## soanpapdi connection"
    echo "- RDP (Microsoft Remote Desktop): \`$RDP_ADDR\`"
    echo "- SSH: \`ssh $RDP_USER@${SSH_ADDR%%:*} -p ${SSH_ADDR##*:}\`"
    echo "- Username: \`$RDP_USER\`"
    echo "- Password: stored in the RDP_PASSWORD Actions secret (never printed)"
  } >> "$GITHUB_STEP_SUMMARY"
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git pull --rebase origin main || true
git add CONNECTION.txt
git commit -m "connection info [skip ci]" || true
git push origin HEAD:main
