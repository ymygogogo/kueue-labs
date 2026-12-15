ARCHIVE
chmod +x "$root/lab"
ln -sf "$root/lab" /usr/local/bin/lab
for tool in jq curl kubectl sha256sum flock; do command -v "$tool"; done
lab preflight
touch "$root/ready"
