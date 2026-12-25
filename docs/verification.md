# v1 verification

| ID | Stimulus | Check | Test |
|---|---|---|---|
| DEC | Walking bits and mixed fields | All six fields after combinational settling | instruction_decoder |
| CTRL | All 128 opcodes | Enables, format, intent and illegal flag | control_unit |
| FUNC | R/I functions, bit 30, forced operations | ALU selection including ADD fallback | alu_control |
| IMM | Every I/S/B offset | Signed 32-bit value and branch alignment | immediate_generator |
| EXEC | Dependency chain, branch loop, array sum | PC, instruction and architectural writes before each rising edge, final state at halt | tb_cpu_top |

## Running tests

Use Bash and Python 3 with Icarus 12+ (default) or Verilator 5 with a C++ toolchain.
From the repository root run:

```sh
SIM=verilator bash scripts/run_regression.sh decode
bash scripts/run_regression.sh
```

The first command runs four independent unit tests and validates the three
checked-in ROM images against the expected files in Python. After editing
assembly, regenerate images with `bash scripts/asm2hex.sh` before rerunning.
The second command runs all units and then checks each program on cpu_top.
Empty benches fail deliberately. Full regression depends on the remaining
datapath modules, their unit tests and top-level wiring.

## Integration contract

The model starts at PC 0 with cleared registers and memory. Each line in
`build/<program>.trace` contains PC, instruction, destination and result in
hex. Destination zero means no architectural write. Reset stays low over
two rising edges and releases on a falling edge. Debug outputs must describe
the current instruction before the rising edge updates state. A second
execution of the halt branch confirms that PC held. The model rejects
programs that fail to halt within 10,000 instructions.

Expected files constrain the model. The bench checks every visible write
and PC against its trace. For each expected memory location, load the word
into a nonzero register after its last store so the bench sees the value
through writeback. This cannot detect corruption of unobserved storage.
