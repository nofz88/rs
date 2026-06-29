#!/bin/bash
set -e

echo "=== [1/7] Install dependencies system ==="
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
apt-get update -y
apt-get install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" \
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
rustc --version
cargo --version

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

echo "=== [4/7] Tulis file .rs ==="

cat > /root/polybot/src/bin/realtime_updown_next.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("btc-updown-5m-{}", rounded);
    let slug_next = format!("btc-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now.txt", up_token.to_string())?;
                fs::write("token_down_now.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next.txt", up_token.to_string())?;
                fs::write("token_down_next.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

cat > /root/polybot/src/bin/realtime_updown_next_eth.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("eth-updown-5m-{}", rounded);
    let slug_next = format!("eth-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now_eth.txt", up_token.to_string())?;
                fs::write("token_down_now_eth.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next_eth.txt", up_token.to_string())?;
                fs::write("token_down_next_eth.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

cat > /root/polybot/src/bin/realtime_updown_next_sol.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("sol-updown-5m-{}", rounded);
    let slug_next = format!("sol-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now_sol.txt", up_token.to_string())?;
                fs::write("token_down_now_sol.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next_sol.txt", up_token.to_string())?;
                fs::write("token_down_next_sol.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

cat > /root/polybot/src/bin/realtime_updown_next_xrp.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("xrp-updown-5m-{}", rounded);
    let slug_next = format!("xrp-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now_xrp.txt", up_token.to_string())?;
                fs::write("token_down_now_xrp.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next_xrp.txt", up_token.to_string())?;
                fs::write("token_down_next_xrp.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

cat > /root/polybot/src/bin/realtime_updown_next_bnb.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("bnb-updown-5m-{}", rounded);
    let slug_next = format!("bnb-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now_bnb.txt", up_token.to_string())?;
                fs::write("token_down_now_bnb.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next_bnb.txt", up_token.to_string())?;
                fs::write("token_down_next_bnb.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

cat > /root/polybot/src/bin/realtime_updown_next_doge.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("doge-updown-5m-{}", rounded);
    let slug_next = format!("doge-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now_doge.txt", up_token.to_string())?;
                fs::write("token_down_now_doge.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next_doge.txt", up_token.to_string())?;
                fs::write("token_down_next_doge.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

cat > /root/polybot/src/bin/realtime_updown_next_hype.rs << 'EOF'
use anyhow::Result;
use std::fs;
use chrono::Local;
use polymarket_client_sdk::{
    gamma::{Client as GammaClient, types::request::MarketsRequest},
};
#[tokio::main]
async fn main() -> Result<()> {
    println!("START TOKEN FETCHER");
    let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH)?.as_secs();
    let rounded = now - (now % 300);
    let slug_now = format!("hype-updown-5m-{}", rounded);
    let slug_next = format!("hype-updown-5m-{}", rounded + 300);
    println!("SLUG NOW  : {}", slug_now);
    println!("SLUG NEXT : {}", slug_next);
    let gamma = GammaClient::new("https://gamma-api.polymarket.com")?;
    let mut req = MarketsRequest::default();
    req.slug = vec![slug_now.clone(), slug_next.clone()];
    let markets = gamma.markets(&req).await?;
    if markets.is_empty() {
        println!("MARKET NOT FOUND");
    } else {
        for m in markets {
            let tokens = m.clob_token_ids.as_ref().expect("NO TOKENS");
            let up_token = tokens[0];
            let down_token = tokens[1];
            println!("---------------------------");
            println!("SLUG: {:?}", m.slug);
            println!("UP TOKEN: {}", up_token);
            println!("DOWN TOKEN: {}", down_token);
            if m.slug == Some(slug_now.clone()) {
                fs::write("token_up_now_hype.txt", up_token.to_string())?;
                fs::write("token_down_now_hype.txt", down_token.to_string())?;
            }
            if m.slug == Some(slug_next.clone()) {
                fs::write("token_up_next_hype.txt", up_token.to_string())?;
                fs::write("token_down_next_hype.txt", down_token.to_string())?;
            }
        }
        println!("TOKENS SAVED");
        println!("TIME: {}", Local::now().format("%Y-%m-%d %H:%M:%S"));
    }
    Ok(())
}
EOF

echo "=== [5/7] Build Rust ==="
cd /root/polybot
cargo build --release

echo "=== [6/7] Install Node.js & npm packages ==="
cd /root
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

npm install @polymarket/clob-client-v2 viem
npm install @polymarket/builder-relayer-client
npm install node-telegram-bot-api@latest
npm install ethers@5.8.0
npm install dotenv
npm install -g pm2

echo "=== [7/7] Setup crontab ==="
crontab -l > /tmp/crontab_backup 2>/dev/null || true

cat > /tmp/crontab_new << 'CRON'
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next >> token_next.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_eth >> token_next_eth.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_sol >> token_next_sol.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_xrp >> token_next_xrp.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_bnb >> token_next_bnb.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_doge >> token_next_doge.log 2>&1
4,9,14,19,24,29,34,39,44,49,54,59 * * * * cd /root/polybot && sleep 55 && ./target/release/realtime_updown_next_hype >> token_next_hype.log 2>&1
CRON

crontab /tmp/crontab_new
rm /tmp/crontab_new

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
