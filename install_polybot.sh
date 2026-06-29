#!/bin/bash
set -e

echo "=== [1/7] Install dependencies system ==="
apt update && apt install -y \
  build-essential \
  pkg-config \
  libssl-dev \
  ca-certificates \
  curl \
  unzip

echo "=== [2/7] Install Rust ==="
if ! command -v rustc &> /dev/null; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi
source "$HOME/.cargo/env"

echo "=== [3/7] Buat folder & tulis Cargo.toml ==="
mkdir -p /root/polybot/src/bin

cat > /root/polybot/Cargo.toml << 'EOF'
[package]
name = "polybot"
version = "0.1.0"
edition = "2021"

[dependencies]
anyhow = "1"
tokio = { version = "1", features = ["macros", "rt-multi-thread"] }
futures-util = "0.3"
chrono = "0.4"
dotenv = "0.15.0"

[dependencies.polymarket-client-sdk]
version = "0.4.3"
features = ["gamma", "clob", "ws"]
EOF

echo "=== [4/7] Download & extract file .rs ==="
curl -fsSL "https://github.com/nofz88/rs/raw/main/rs.zip" -o /tmp/polybot_src.zip
unzip -o /tmp/polybot_src.zip -d /root/polybot/src/bin
rm /tmp/polybot_src.zip

echo "=== [5/7] Build Rust ==="
cd /root/polybot
cargo build --release

echo "=== [6/7] Install Node.js & npm packages ==="
cd /root
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

npm install @polymarket/clob-client-v2 viem
npm install @polymarket/builder-relayer-client
npm install node-telegram-bot-api@latest
npm install ethers@5.8.0
npm install dotenv
npm install -g pm2

echo "=== [7/7] Setup crontab ==="
crontab -l > /tmp/crontab_backup 2>/dev/null || true

CRON_JOBS='4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next >> token_next.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_eth >> token_next_eth.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_sol >> token_next_sol.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_xrp >> token_next_xrp.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_bnb >> token_next_bnb.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_doge >> token_next_doge.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_hype >> token_next_hype.log 2>&1'

(crontab -l 2>/dev/null; echo "$CRON_JOBS") | crontab -

echo ""
echo "============================================"
echo "           INSTALL SELESAI"
echo "============================================"
rustc --version
cargo --version
node --version
npm --version
pm2 --version
echo ""
echo "--- npm packages ---"
npm list ethers 2>/dev/null | grep ethers | head -1
npm list @polymarket/clob-client-v2 2>/dev/null | grep clob | head -1
npm list viem 2>/dev/null | grep viem | head -1
npm list dotenv 2>/dev/null | grep dotenv | head -1
echo ""
echo "--- Crontab aktif ---"
crontab -l
echo ""
echo "--- Binary hasil build ---"
ls -lh /root/polybot/target/release/realtime_updown_next* 2>/dev/null || echo "WARNING: binary tidak ditemukan"
