#!/bin/bash
# hacker-install.sh — efek "installing" chaos
# STOP: Tekan Ctrl + O

GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
MAGENTA='\033[0;35m'
BLUE='\033[0;34m'
WHITE='\033[1;37m'
DIM='\033[2m'
NC='\033[0m'

# ── Deteksi Ctrl+O ─────────────────────────────
STOP=0
stty -echo -icanon min 1 time 0 2>/dev/null
exec 3<&0
(
  while true; do
    read -rsn1 key <&3
    if [[ "$key" == $'\x0f' ]]; then
      echo -e "\n${RED}[!] PROSES DIHENTIKAN (Ctrl+O)${NC}"
      stty echo icanon
      kill -TERM $$ 2>/dev/null
      exit 0
    fi
  done
) &
LISTENER=$!

cleanup() { stty echo icanon 2>/dev/null; kill $LISTENER 2>/dev/null; }
trap cleanup EXIT

# ── Helper random ──────────────────────────────
rip()  { echo "$((RANDOM%255)).$((RANDOM%255)).$((RANDOM%255)).$((RANDOM%255))"; }
rhex() { printf "%04X%04X" $((RANDOM%65535)) $((RANDOM%65535)); }
rport(){ echo $((RANDOM%65535+1)); }
rpkg() {
  local a=(libssl crypto net-utils kernel-mod python3-bin node-core gcc-clang
           openssh-daemon mysql-client redis-server nginx-core docker-engine
           curl-wget git-core rust-toolchain go-runtime java-jdk php-fpm
           perl-mod ruby-gem lua-lib tcpdump nmap-tool hydra-core)
  local b=(dev build bin lib core utils tools mod patch pkg src)
  echo "${a[$((RANDOM%${#a[@]}))]}-${b[$((RANDOM%${#b[@]}))]}-$((RANDOM%9+1)).$((RANDOM%9)).$((RANDOM%9))"
}
rmsg() {
  local m=("Downloading package" "Extracting archive" "Verifying checksum"
           "Compiling module" "Linking libraries" "Resolving dependencies"
           "Configuring environment" "Installing binaries" "Patching kernel"
           "Updating repository" "Fetching metadata" "Building cache"
           "Optimizing build" "Generating keys" "Mounting filesystem"
           "Decrypting payload" "Bypassing firewall" "Injecting module"
           "Scanning ports" "Handshaking TLS" "Cloning repo" "Running tests")
  echo "${m[$((RANDOM%${#m[@]}))]}"
}

bar() {
  local pct=$1 w=30
  local fill=$((pct*w/100))
  local empty=$((w-fill))
  printf "%s" "$(printf '█%.0s' $(seq 1 $fill 2>/dev/null))"
  printf "%s" "$(printf '░%.0s' $(seq 1 $empty 2>/dev/null))"
}

# ── Header ─────────────────────────────────────
clear
echo -e "${GREEN}"
cat <<'EOF'
╔══════════════════════════════════════════════════════════╗
║   ██╗  ██╗ █████╗  ██████╗██╗  ██╗    ██╗███╗   ██╗███████╗
║   ██║  ██║██╔══██╗██╔════╝██║ ██╔╝    ██║████╗  ██║██╔════╝
║   ███████║███████║██║     █████╔╝     ██║██╔██╗ ██║███████╗
║   ██╔══██║██╔══██║██║     ██╔═██╗     ██║██║╚██╗██║╚════██║
║   ██║  ██║██║  ██║╚██████╗██║  ██╗    ██║██║ ╚████║███████║
║   ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝    ╚═╝╚═╝  ╚═══╝╚══════╝
║                                                          ║
║        [ SYSTEM INSTALLER v3.7.1 — HACK MODE ]           ║
║              Tekan  Ctrl + O  untuk berhenti             ║
╚══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
sleep 1

# ── Tahap awal ─────────────────────────────────
echo -e "${CYAN}[*]${NC} Memulai instalasi sistem... ${GREEN}OK${NC}"
echo -e "${CYAN}[*]${NC} Root access: ${GREEN}granted${NC} (uid=0)"
echo -e "${CYAN}[*]${NC} Kernel: ${YELLOW}$(uname -r)${NC} | Arch: ${YELLOW}$(uname -m)${NC}"
echo -e "${DIM}──────────────────────────────────────────────────────────${NC}"
sleep 0.5

# ── Loop utama chaos ───────────────────────────
i=0
while [ "$STOP" -eq 0 ]; do
    i=$((i+1))

    # Baris paket + progress
    pkg=$(rpkg)
    pct=$((RANDOM%101))
    printf "${BLUE}[%04d]${NC} ${WHITE}%-34s${NC} ${CYAN}[%s]${NC} %3d%%\n" \
        "$i" "$pkg" "$(bar $pct)" "$pct"

    # Baris aktivitas acak
    case $((RANDOM%10)) in
        0) echo -e "      ${CYAN}→${NC} $(rmsg) ${YELLOW}$(rip):$(rport)${NC}" ;;
        1) echo -e "      ${GREEN}✓${NC} checksum ${DIM}sha256:$(rhex)$(rhex)${NC}" ;;
        2) echo -e "      ${MAGENTA}⚡${NC} (${RANDOM}%) $(rmsg) ${DIM}0x$(rhex)${NC}" ;;
        3) echo -e "      ${YELLOW}!${NC} warning: $(rmsg) ${DIM}retry ${RANDOM:0:2}${NC}" ;;
        4) echo -e "      ${RED}✗${NC} failed → ${GREEN}recovered${NC} $(rmsg)" ;;
        5) echo -e "      ${CYAN}·${NC} ${DIM}syscall=$((RANDOM%999)) fd=$((RANDOM%64)) pid=$((RANDOM%32768))${NC}" ;;
        6) echo -e "      ${GREEN}+${NC} installed: ${WHITE}$(rpkg)${NC} → ${DIM}/usr/lib/$(rhex | tr 'A-F' 'a-f')/${NC}" ;;
        7) echo -e "      ${BLUE}~${NC} $(rmsg) ${DIM}[$((RANDOM%255)).$((RANDOM%255))]${NC}" ;;
        8) echo -e "      ${CYAN}*${NC} $(rmsg) ${GREEN}done${NC} (${RANDOM:0:1}.${RANDOM:0:2}s)" ;;
        9) echo -e "      ${MAGENTA}#${NC} ${DIM}$(rhex):$(rhex):$(rhex):$(rhex)${NC}" ;;
    esac

    # Kadang-kadang error dramatis
    if [ $((RANDOM%40)) -eq 0 ]; then
        echo -e "${RED}[ERROR]${NC} ${YELLOW}$(rpkg)${NC} ${RED}exit code $((RANDOM%255))${NC}"
        echo -e "      ${DIM}└─ rollback... ${NC}${GREEN}OK${NC}"
    fi

    # Kadang progress besar
    if [ $((RANDOM%60)) -eq 0 ]; then
        echo -e "${GREEN}▸${NC} ${WHITE}Menyelesaikan tahap $((RANDOM%99+1))/100...${NC}"
    fi

    sleep 0.03
done
