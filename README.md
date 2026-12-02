# RISC-V CPU

A single-cycle RV32I processor in SystemVerilog, written from scratch. It follows the
single-cycle datapath from Harris & Harris, *Digital Design and Computer Architecture:
RISC-V Edition*, chapter 7. The book gives the block diagram; every module, wire, and
testbench here is mine. The target is the iCEBreaker FPGA (iCE40UP5K).

## Where it's at

This is a work in progress. Right now the datapath fetches instructions and executes
`addi` end to end: it reads a register, adds the immediate, and writes the result back.
The control signals are hardwired to what `addi` needs, because the control unit
doesn't exist yet. That's the next piece.

Done:

- Fetch: PC register, PC + 4 adder, next-PC mux, instruction memory
- Register file (32 x 32-bit, two read ports, one write port, x0 hardwired to zero)
- Immediate extend unit, all five formats (I, S, B, U, J)
- ALU with every RV32I base operation: add, sub, and, or, xor, sll, srl, sra, slt, sltu
- `addi` running through the whole datapath

Next, roughly in order:

- Control unit, which unlocks every R-type and I-type ALU instruction with no new datapath hardware
- Data memory, for `lw` and `sw`
- Branch target adder and branch logic, for `beq`/`bne` and `jal`
- Running a real program (Fibonacci) in simulation
- A top module and pin file to put it on the iCEBreaker
- A memory-mapped UART so it can print to my laptop (the UART is from an earlier project in
  [fpga-projects](https://github.com/adam-arebi/fpga-projects))

It's single-cycle on purpose. A pipelined version comes after this one works.

## Layout

```
rtl/          the design
  riscv_pkg.sv     shared enums for every control signal
  datapath.sv      wires all the pieces together
  pc.sv, pcplus4_adder.sv, pc_mux.sv, imem.sv          fetch
  regfile.sv, imm_ext.sv                               decode
  alu_mux.sv, alu.sv                                   execute
  wb_mux.sv                                            write back
tb/           one self-checking testbench per module, plus addi_tb for the datapath
program.hex   the program the instruction memory loads
```

## Running it

You need [Icarus Verilog](https://github.com/steveicarus/iverilog) to simulate. [Surfer](https://surfer-project.org/)
is for looking at waveforms and [Yosys](https://github.com/YosysHQ/yosys) is for synthesis. Run
everything from the repo root, because the instruction memory loads `program.hex` from
whatever folder you're in.

```
make test               # run every testbench
make sim TB=alu_tb      # run one testbench
make wave TB=addi_tb    # run one and open the waveform
make synth              # check that it synthesizes for the iCE40
```

## Testing

Every module has a testbench that checks its own results and prints PASS or FAIL for each
case, so I'm not eyeballing waveforms to decide whether something works. Comparisons use
`!==` instead of `!=`, so a signal that comes out as X fails instead of slipping through.

A few things the tests go after on purpose:

- **ALU:** signed vs. unsigned. `slt` has to say -1 < 1 and `sltu` has to say it isn't.
  `sra` on a negative number has to copy the sign bit in, and a shift by 33 has to shift
  by 1, since only the low 5 bits of the shift amount count.
- **Extend unit:** every format is tested with a negative and a positive immediate. The
  negative one checks the sign extension. The positive one catches bit-ordering mistakes
  that a negative immediate can hide, because its bits are mostly 1s anyway.
- **Register file:** writing to x0 and reading back 0, write enable actually blocking a
  write, and writing all 31 registers then reading them back to catch address bugs.
- **Datapath:** `addi_tb` runs the program below and checks the registers afterward.

| Instruction        | Result         |
|--------------------|----------------|
| `addi x1, x0, 5`   | x1 = 5         |
| `addi x2, x1, 3`   | x2 = 8         |
| `addi x3, x2, -1`  | x3 = 7         |
| `addi x4, x0, -4`  | x4 = 0xfffffffc |

The second instruction reads the x1 that the first one just wrote, and the last one
pushes a negative number through the whole path.

## Things that bit me

- I wrote the PC register with its ports backwards at first. It took the current PC in
  and put the next one out, which is a delay stage, not a PC.
- I connected a mux select to a signal I never declared. Verilog quietly made it a 1-bit
  wire, and nothing complained. Every file now starts with `` `default_nettype none ``,
  which turns that into a compile error.
- I first wrote `import riscv_pkg::*` in each module header. Icarus accepted it, but Yosys
  can't parse it, so the design simulated fine and wouldn't synthesize. The modules now
  write the package name out in full, like `riscv_pkg::ALU_ADD`. `make synth` exists now
  so that can't sneak back in.

## References

- Harris & Harris, *Digital Design and Computer Architecture: RISC-V Edition*
- [The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA](https://riscv.org/technical/specifications/)

## License

MIT
