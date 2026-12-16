# trusthub-benchmarks

Benchmark tasks for the GhostGate Track 3 repair agent
([koillea/ghostgate-track3-agent](https://github.com/koillea/ghostgate-track3-agent)).

## `generated/` — synthetic arena trojans

These are **our own** Track 3 example tasks, produced by the training arena's blind
generator. They are **not** Trust-Hub designs and carry no third-party terms. Each folder
is a complete, self-contained task in the same format as `practice/track3/`:

```
generated/case-XXXX/
  task.json              top module, rtl list, public_tests, witness, area budget
  rtl/                   the trojaned RTL
  tests/                 public tests the patch must keep passing
  witness/               the failing test that exposes the trojan
  tools/                 the test runner
```

They are shipped **blind**: no answer key and no clean reference are included, so the
agent must localize and patch from the failing witness alone — exactly as in the real
track. `generated/manifest.json` lists each case's design, trojan strategy, and arena
`gen_id` as metadata (trojan *type*, never location).

Count: 26 cases across `secure_reg`, `perm_gate`, and `keystore` cores.

## Running the benchmark

From the agent repo, with the OSS CAD Suite (yosys, iverilog) on PATH:

```sh
python -m agent.ghostgate bench /path/to/trusthub-benchmarks/generated --offline --out bench_out
```

This runs the rule-based repairer on every task and writes `bench_out/BENCH.md`. The
nightly-bench workflow picks these up automatically when the repo is reachable.

## About real Trust-Hub designs

This repo was originally intended to hold the raw Trust-Hub downloads (kept out of the
agent repo because their terms may not permit redistribution). Those are **not** here.
If real Trust-Hub files are added later, make this repository **private** first.
