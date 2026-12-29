#!/usr/bin/env bash
# Usage: tests/run_all.sh <godot console exe> <temp dir>   (all parts run in parallel, isolated saves)
G="$1"; T="$2"; mkdir -p "$T/shots"; rm -f "$T"/e2e_*
timeout 100 "$G" --headless --path . -s res://tests/run_tests.gd > "$T/unit.log" 2>&1 & pids=($!)
for p in flow org1 org2 org3 org4 find1 find2; do
  res=360x640; [ $p = flow ] && res=540x960
  timeout 100 "$G" --path . --resolution $res res://tests/e2e.tscn -- --save="$T/e2e_$p.json" --shots="$T/shots" --part=$p > "$T/e2e_$p.log" 2>&1 & pids+=($!)
done
rc=0; for x in "${pids[@]}"; do wait $x || rc=1; done
grep -hE 'FAIL|ERROR|failures' "$T"/unit.log "$T"/e2e_*.log; echo "passed touch checks: $(cat "$T"/e2e_*.log | grep -c '^ok')  exit=$rc"; exit $rc
