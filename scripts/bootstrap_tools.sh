#!/usr/bin/env bash
# Optional tool bootstrap for a debian-ish or fedora attack host.
# Installs only what the skills reference; safe to re-run.
set -uo pipefail

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

say() { printf '\n== %s\n' "$*"; }
# shellcheck disable=SC2294
run() { if [ "$DRY" = 1 ]; then echo "  + $*"; else eval "$@"; fi; }

SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

if command -v apt-get >/dev/null; then PM="apt-get"; PY="python3-pip"
elif command -v dnf >/dev/null; then PM="dnf"; PY="python3-pip"
else echo "unsupported package manager"; exit 1; fi

say "system packages"
run "$SUDO $PM update -y"
run "$SUDO $PM install -y git curl wget jq nmap masscan netcat-openbsd socat \
  tcpdump dnsutils whois golang python3 python3-venv $PY build-essential \
  gdb file binutils patchelf shellcheck"

say "python tooling"
run "python3 -m pip install --user --upgrade pwntools requests dnspython shodan"

say "go tooling"
if command -v go >/dev/null; then
  PATH="$PATH:$(go env GOPATH)/bin"
  export PATH
  run "go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
  run "go install github.com/projectdiscovery/httpx/cmd/httpx@latest"
  run "go install github.com/projectdiscovery/dnsx/cmd/dnsx@latest"
  run "go install github.com/projectdiscovery/katana/cmd/katana@latest"
  run "go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
  run "go install github.com/ffuf/ffuf/v2@latest"
  run "go install github.com/tomnomnom/gau/v2/cmd/gau@latest"
else
  echo "go missing, skipping projectdiscovery tools"
fi

say "optional heavy hitters (install by hand)"
cat <<'EOF'
  impacket          pipx install impacket
  netexec           pipx install netexec
  certipy           pipx install certipy-ad
  bloodhound-python pipx install bloodhound
  sliver            curl -sSL https://sliver.sh/install | sudo bash
  chisel            go install github.com/jpillora/chisel@latest
  ligolo-ng         https://github.com/nicocha30/ligolo-ng/releases
  evilginx          https://github.com/kgretzky/evilginx2
  gobuster/ferox    go install / releases
  ROPgadget         pipx install ROPgadget
  one_gadget        gem install one_gadget
EOF

say "verify"
for t in nmap masscan subfinder httpx dnsx ffuf; do
  if command -v "$t" >/dev/null; then echo "ok   $t"; else echo "MISS $t"; fi
done
