# open-la500

Loongson's [openLA500](https://gitee.com/loongson-edu/open-la500), a five-stage LoongArch32 Reduced core with two-way caches and a 32-entry TLB, taken as a black box. The submodule tracks the [GitHub mirror](https://github.com/loongson-community/open-la500).

![maturity](https://img.shields.io/badge/maturity-planned-lightgrey) ![license](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0%20OR%20MulanPSL--2.0-blue) ![upstream](https://img.shields.io/badge/upstream-MulanPSL--2.0-lightgrey)

Part of the [Tape-Out](https://github.com/Tape-Out) IP library, wired up by [`xirang`](https://github.com/Tape-Out/xirang). One submodule, not modified: `third_party/open-la500`.

## What this repository adds

The top is `core_top`, with an AXI3 manager port, eight interrupt lines and the write-back trace that chiplab's difftest reads. Three things the manifest has to say for it to elaborate:

- The cache SRAMs are Vivado IP (`IP/*.xcix`); under `SIMU` the core brings behavioural models at the end of `dcache.v`, so the manifest defines it.
- `mycpu_top.v` uses the bus-width macros of `mycpu.h` without including it, so the files form one compilation unit.
- `id_stage.v` and `if_stage.v` use three signals before declaring them; the manifest allows `slang:UsedBeforeDeclared`.

```console
$ ran test open-la500
```

## Limits

`TLBNUM` looks like a knob but is not one: the random index used by `tlbfill` is five bits wide (`rand_index` in `csr.v`), so only 32 entries are correct. It stays at 32. The SRAM models are flip-flops; a tape-out needs the ECOS SRAM macros in their place. Upstream ships no testbench, so the gate elaborates the design and checks the declaration; functional tests live in chiplab.

## License

This repository: 任选其一 [MIT](LICENSE-MIT) · [Apache 2.0](LICENSE-APACHE) · [木兰宽松许可证 第2版](LICENSE-MULAN).

`third_party/open-la500` stays under **MulanPSL-2.0**; see its licence file.
