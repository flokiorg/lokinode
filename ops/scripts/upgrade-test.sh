#!/bin/bash
# Upgrades a node that holds an open channel, on a private test network (regtest).
#
#   upgrade-test.sh <lokid> <old flnd> <old flncli> <new flnd> <new flncli>
#
# alice and bob run the old node, as neutrino light nodes like Lokinode's. They open
# a channel and pay both ways. alice restarts with the new node on the same folder,
# goes back to the old one on that folder, as a user may who is stuck, and takes the
# new one again. Then bob follows. Balances, the channel and payments must survive,
# and the channel must close. Nothing here touches a real network or a real wallet.
set -Eeuo pipefail

LOKID=$1 OLD=$2 OLDCLI=$3 NEW=$4 NEWCLI=$5
D=$(mktemp -d)
FIRST_ADDR=fcrt1qqurswpc8qurswpc8qurswpc8qurswpc8twzy0z # nobody's: only there to mine block 1
declare -A PID CLI
say() { echo "::notice title=Upgrade test::$*"; }
die() {
  trap - ERR
  echo "::error title=Upgrade test::$*"
  for f in alice bob lokid; do
    [ -f "$D/$f.out" ] && echo "::error title=$f, last lines::$(grep -E 'ERR|CRT|panic|rror' "$D/$f.out" | tail -n 8 | cut -c1-300 | tr '\n' '|')"
  done
  exit 1
}
trap 'die "line $LINENO: $BASH_COMMAND"' ERR
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
# wait_for <seconds> <what> <command...>
wait_for() {
  local end=$((SECONDS + $1)) what=$2; shift 2
  until "$@" >/dev/null 2>&1; do
    [ $SECONDS -lt $end ] || die "no $what in time"
    sleep 1
  done
}

rpc() { curl -sS -m 120 -u t:t -H 'content-type: application/json' -d "{\"jsonrpc\":\"1.0\",\"id\":1,\"method\":\"$1\",\"params\":[${2:-}]}" http://127.0.0.1:25999/; }
rpc_ok() { rpc getblockcount | jq -e '.error == null'; }
chain() { # chain <address the blocks pay>
  if [ -n "${PID[lokid]:-}" ]; then kill "${PID[lokid]}"; wait "${PID[lokid]}" || true; fi
  "$LOKID" --regtest --keepregtestdb --datadir="$D/lokid" --logdir="$D/lokid-log" --listen=127.0.0.1:25212 \
    --rpclisten=127.0.0.1:25999 --rpcuser=t --rpcpass=t --notls --nodnsseed --nobanning --txindex \
    --miningaddr="$1" >> "$D/lokid.out" 2>&1 &
  PID[lokid]=$!
  wait_for 60 "answer from lokid" rpc_ok
}
mine() { rpc generate "$1" | jq -e '.error == null' > /dev/null || die "could not mine $1 blocks"; }

declare -A P2P=([alice]=27001 [bob]=27002) RPC=([alice]=27011 [bob]=27012)
start() { # start <name> <flnd> <flncli>
  CLI[$1]=$3
  "$2" --lnddir="$D/$1" --flokicoin.active --flokicoin.regtest --flokicoin.node=neutrino \
    --neutrino.connect=127.0.0.1:25212 --noseedbackup --no-macaroons --nobootstrap --norest --alias="$1" \
    --listen=127.0.0.1:"${P2P[$1]}" --rpclisten=127.0.0.1:"${RPC[$1]}" >> "$D/$1.out" 2>&1 &
  PID[$1]=$!
  wait_for 120 "answer from $1" cli "$1" getinfo
}
stop() { cli "$1" stop > /dev/null; wait "${PID[$1]}" || die "$1 did not stop cleanly"; }
cli() { local n=$1; shift; "${CLI[$n]}" --lnddir="$D/$n" --network=regtest --no-macaroons --rpcserver=127.0.0.1:"${RPC[$n]}" "$@"; }
synced() { [ "$(cli "$1" getinfo | jq -r '.synced_to_chain and .block_height == '"$(rpc getblockcount | jq .result)")" = true ]; }
active() { [ "$(cli "$1" listchannels | jq -r '[.channels[] | select(.active)] | length')" = 1 ]; }
chan() { cli "$1" listchannels | jq -r ".channels[0].$2"; }
pay() { # pay <from> <to> <amount>
  local inv st out
  inv=$(cli "$2" addinvoice --amt "$3" | jq -r .payment_request)
  st=""
  for _ in $(seq 30); do
    if out=$(cli "$1" payinvoice --force --json --timeout 10s "$inv" 2>/dev/null) && st=$(echo "$out" | jq -rs 'last | .status' 2>/dev/null); then
      break
    fi
    sleep 2
  done
  [ "$st" = SUCCEEDED ] || die "$1 could not pay $2: $st"
}
both_ways() { pay alice bob 100000; pay bob alice 30000; }
coins() { cli "$1" walletbalance | jq -r .confirmed_balance; }

# --- the old version: coins, a channel, payments
chain "$FIRST_ADDR"; mine 1
start alice "$OLD" "$OLDCLI"; start bob "$OLD" "$OLDCLI"
OLDV=$(cli alice getinfo | jq -r .version)
chain "$(cli alice newaddress p2wkh | jq -r .address)"; mine 120
wait_for 180 "sync of alice" synced alice; wait_for 180 "sync of bob" synced bob
BOB=$(cli bob getinfo | jq -r .identity_pubkey)
cli alice openchannel --node_key "$BOB" --connect 127.0.0.1:"${P2P[bob]}" \
  --local_amt 50000000 --push_amt 20000000 --sat_per_vbyte 50 > /dev/null
# The funding transaction goes from alice to lokid's pool first.
wait_for 60 "funding transaction in the pool" sh -c "curl -sS -u t:t -H 'content-type: application/json' -d '{\"jsonrpc\":\"1.0\",\"id\":1,\"method\":\"getrawmempool\",\"params\":[]}' http://127.0.0.1:25999/ | jq -e '.result | length > 0'"
mine 8
wait_for 120 "channel at alice" active alice; wait_for 120 "channel at bob" active bob
both_ways
# Every payment is settled before the restart.
wait_for 30 "settled channel" sh -c "[ \"\$('$OLDCLI' --lnddir='$D/alice' --network=regtest --no-macaroons --rpcserver=127.0.0.1:${RPC[alice]} listchannels | jq '.channels[0].pending_htlcs | length')\" = 0 ]"
POINT=$(chan alice channel_point); LOCAL=$(chan alice local_balance); COINS=$(coins alice); ID=$(cli alice getinfo | jq -r .identity_pubkey)
say "$OLDV: channel open, paid both ways, alice has $LOCAL in the channel and $COINS in the wallet"

# same_node <after what>: alice still has her identity, coins and channel, and it works
same_node() {
  wait_for 180 "sync after $1" synced alice
  [ "$(cli alice getinfo | jq -r .identity_pubkey)" = "$ID" ] || die "after $1 the node has another identity"
  [ "$(coins alice)" = "$COINS" ] || die "wallet after $1: $(coins alice) instead of $COINS"
  [ "$(chan alice channel_point)" = "$POINT" ] || die "the channel is gone after $1"
  [ "$(chan alice local_balance)" = "$LOCAL" ] || die "channel after $1: $(chan alice local_balance) instead of $LOCAL"
  wait_for 120 "channel after $1" active alice
}
settle() { # every payment is through at alice; remembers her part of the channel
  for _ in $(seq 30); do [ "$(cli alice listchannels | jq '.channels[0].pending_htlcs | length')" = 0 ] && break; sleep 1; done
  LOCAL=$(chan alice local_balance)
}

# --- alice takes the new version, bob stays on the old one
stop alice; start alice "$NEW" "$NEWCLI"
NEWV=$(cli alice getinfo | jq -r .version)
[ "$OLDV" != "$NEWV" ] || die "both versions say $OLDV"
same_node "the upgrade"
both_ways
say "$NEWV: alice upgraded, same identity, coins and channel; paid both ways with bob on the old version"

# --- alice goes back on the same folder, which now holds what the new version wrote,
#     and then takes the new version again
settle; stop alice; start alice "$OLD" "$OLDCLI"
[ "$(cli alice getinfo | jq -r .version)" = "$OLDV" ] || die "alice did not go back to $OLDV"
same_node "going back"; both_ways
say "$OLDV: alice went back from $NEWV on the same folder, same identity, coins and channel; paid both ways"
settle; stop alice; start alice "$NEW" "$NEWCLI"
same_node "the second upgrade"; both_ways
say "$NEWV: alice upgraded again, same identity, coins and channel; paid both ways"

# --- bob follows, then the channel closes
stop bob; start bob "$NEW" "$NEWCLI"
wait_for 180 "sync of bob after the upgrade" synced bob
wait_for 120 "channel, both upgraded" active alice; wait_for 60 "channel at bob, both upgraded" active bob
both_ways
cli alice closechannel --funding_txid "${POINT%%:*}" --output_index "${POINT##*:}" > /dev/null
sleep 5; mine 8
wait_for 120 "closed channel" sh -c "[ \"\$('$NEWCLI' --lnddir='$D/alice' --network=regtest --no-macaroons --rpcserver=127.0.0.1:${RPC[alice]} closedchannels | jq '.channels | length')\" = 1 ]"
BACK=$(cli alice closedchannels | jq -r '.channels[0] | select(.close_type == "COOPERATIVE_CLOSE") | .settled_balance')
[ "${BACK:-0}" -gt 0 ] || die "the closed channel paid alice nothing"
say "$NEWV: both upgraded, paid both ways, channel closed together, $BACK of it paid out to alice"
