#!/bin/bash
set -Eeuo pipefail

# ================== COLORS ==================
PINK='\033[38;5;213m'
PURPLE='\033[38;5;141m'
CYAN='\033[38;5;51m'
GREEN='\033[38;5;46m'
RED='\033[38;5;196m'
GRAY='\033[38;5;245m'
RESET='\033[0m'

AUTHOR="Vivekkk_a"
TAGLINE="NO LIMITS • NO MERCY • JUST RECON"

# ================== CTRL+C SAFE ==================
cleanup() {
  echo -e "\n${RED}✖ BEAST interrupted. Exiting cleanly.${RESET}"
  exit 130
}
trap cleanup INT TERM

# ================== START LOADING (ONLY ONCE) ==================
beast_start_loading() {
  local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  echo
  for i in {1..25}; do
    printf "\r${PINK}${spin:i%10:1} BEAST IS LOADING${RESET}"
    sleep 0.12
  done
  echo -e "\r${GREEN}✔ BEAST LOADED${RESET}\n"
  sleep 0.4
}

# ================== BANNER ==================
banner() {
  echo -e "${PURPLE}"
  cat << "EOF"
██████╗ ███████╗ █████╗ ███████╗████████╗
██╔══██╗██╔════╝██╔══██╗██╔════╝╚══██╔══╝
██████╔╝█████╗  ███████║███████╗   ██║
██╔══██╗██╔══╝  ██╔══██║╚════██║   ██║
██████╔╝███████╗██║  ██║███████║   ██║
╚═════╝ ╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝
EOF
  echo -e "${RESET}"
}

# ================== CINEMATIC TEXT ==================
glitch_text() {
  local t="$1"
  local colors=("$CYAN" "$PURPLE" "$PINK" "$RED")
  for _ in {1..10}; do
    printf "\r${colors[RANDOM%${#colors[@]}]}${t}${RESET}"
    sleep 0.08
  done
  printf "\r${GREEN}${t}${RESET}\n"
}

type_text() {
  local t="$1"
  for ((i=0;i<${#t};i++)); do
    printf "%s" "${t:$i:1}"
    sleep 0.03
  done
  echo
}

boot_countdown() {
  for i in 3 2 1; do
    printf "\r${RED}ARMING BEAST CORE IN %s...${RESET}" "$i"
    sleep 0.6
  done
  echo -e "\r${GREEN}BEAST CORE ARMED${RESET}        "
}

# ================== SPINNER ==================
spinner() {
  local pid="$1" label="$2"
  local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  local i=0
  while kill -0 "$pid" 2>/dev/null; do
    i=$(( (i+1) % 10 ))
    printf "\r${CYAN}${spin:$i:1} ${label}${RESET}"
    sleep 0.25
  done
  printf "\r${GREEN}✔ ${label} completed${RESET}\n"
}

tool_intro() {
  local name="$1"
  echo -e "\n${PURPLE}▶ ${name}${RESET}"
  for s in "arming modules" "syncing intel" "calibrating sensors"; do
    printf "${GRAY}   %s...${RESET}\r" "$s"
    sleep 0.3
  done
  printf "${GRAY}   ready.\n${RESET}"
}

# ================== RUNNER ==================
run() {
  local name="$1" cmd="$2" out="$3"
  tool_intro "$name"
  ( eval "$cmd" > "$out" 2>/dev/null ) &
  spinner "$!" "$name"
}

retry() { for _ in 1 2; do eval "$1" && break; sleep 1; done; }

# ================== EXECUTION START ==================
clear
beast_start_loading

banner
glitch_text "$TAGLINE"
type_text "Built & Weaponized by ${AUTHOR} ☠️"
boot_countdown
echo

# ================== TOOL CHECK (CLEAN) ==================
REQUIRED=(subfinder amass assetfinder findomain chaos github-subdomains knockpy sudomy httpx curl jq)
echo -e "${CYAN}[+] Checking tools...${RESET}"
for t in "${REQUIRED[@]}"; do
  command -v "$t" &>/dev/null || { echo -e "${RED}Missing dependency. Abort.${RESET}"; exit 1; }
done
echo -e "${GREEN}[✓] All required tools found${RESET}"
echo -e "${PINK}🔥 LET THE BEAST START 🔥${RESET}\n"

# ================== TARGET ==================
read -p $'\033[38;5;51mEnter Target Domain → \033[0m' TARGET
TARGET=$(echo "$TARGET" | tr 'A-Z' 'a-z')

BASE="$HOME/results/$TARGET"
TDIR="$BASE/tools"
mkdir -p "$TDIR"

# ================== ENUMERATION ==================
run "Subfinder"         "subfinder -d $TARGET -silent"                          "$TDIR/subfinder.txt"
run "Amass (15m)"       "timeout 900 amass enum -passive -d $TARGET"             "$TDIR/amass.txt"
run "Assetfinder"       "assetfinder --subs-only $TARGET"                        "$TDIR/assetfinder.txt"
run "Findomain"         "findomain -t $TARGET -q"                                "$TDIR/findomain.txt"
run "Chaos"             "chaos -d $TARGET -silent"                               "$TDIR/chaos.txt"
run "GitHub Subdomains" "github-subdomains -d $TARGET -t \$GITHUB_TOKEN"         "$TDIR/github.txt"
run "Knockpy"           "knockpy $TARGET | grep '\\.'"                           "$TDIR/knockpy.txt"
run "Sudomy"            "sudomy -d $TARGET"                                      "$TDIR/sudomy.txt"

# ================== THIRD PARTY ==================
run "crt.sh"       "retry \"curl -s 'https://crt.sh/?q=%25.$TARGET&output=json' | jq -r '.[].name_value' | sed 's/\\*\\.//g'\"" "$TDIR/crtsh.txt"
run "CertSpotter"  "retry \"curl -s 'https://api.certspotter.com/v1/issuances?domain=$TARGET&include_subdomains=true&expand=dns_names' | jq -r '.[].dns_names[]?'\"" "$TDIR/certspotter.txt"
run "BufferOver"   "retry \"curl -s 'https://dns.bufferover.run/dns?q=.$TARGET' | jq -r '.FDNS_A[]?' | cut -d, -f2\"" "$TDIR/bufferover.txt"
run "HackerTarget" "retry \"curl -s 'https://api.hackertarget.com/hostsearch/?q=$TARGET' | cut -d, -f1\"" "$TDIR/hackertarget.txt"
run "RapidDNS"     "retry \"curl -s 'https://rapiddns.io/subdomain/$TARGET?full=1' | grep -oP '(?<=<td>).*?(?=</td>)'\"" "$TDIR/rapiddns.txt"
run "Anubis"       "retry \"curl -s 'https://jldc.me/anubis/subdomains/$TARGET' | jq -r '.[]'\"" "$TDIR/anubis.txt"
run "ThreatCrowd"  "retry \"curl -s 'https://www.threatcrowd.org/searchApi/v2/domain/report/?domain=$TARGET' | jq -r '.subdomains[]?'\"" "$TDIR/threatcrowd.txt"

# ================== SCOPE-SAFE MERGE (FINAL FIX) ==================
echo -e "\n${CYAN}[+] Applying STRICT scope filter for ${TARGET}...${RESET}"

cat "$TDIR"/*.txt 2>/dev/null \
| sed 's|^https\?://||I' \
| sed 's|/.*||' \
| sed 's|:.*||' \
| tr 'A-Z' 'a-z' \
| grep -E "(^|\\.)${TARGET}$" \
| sort -u \
> "$BASE/all_subdomains.txt"

# ================== LIVE CHECK (SAFE) ==================
echo -e "${CYAN}[+] Probing live hosts (scope-safe)...${RESET}"
httpx -silent -l "$BASE/all_subdomains.txt" > "$BASE/live.txt"

# ================== END ==================
echo -e "\n${GREEN}✔ BEAST FINAL SCOPE-SAFE RUN COMPLETED${RESET}"
echo -e "${GRAY}Results → $BASE${RESET}"
echo -e "${RED}Happy Hunting ☠️ — ${AUTHOR}${RESET}"
