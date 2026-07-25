# RISC-V Control Flow Integrity (CFI) Finite State Machine

A synthesizable SystemVerilog implementation of a 3-state Finite State Machine (FSM) for a simplified RISC-V Control Flow Integrity (CFI) mechanism.

---

## Overview

The FSM processes one 32-bit packet per clock cycle and validates control flow using a stored security label.

Each packet consists of:

| Bits | Field |
|------|-------|
| 31:24 | Command |
| 23:0 | Data |

Supported commands:

| Command | Value | Description |
|---------|-------|-------------|
| SET | `8'h01` | Store the incoming label |
| JUMP | `8'h02` | Begin control-flow validation |
| LPAD | `8'h03` | Validate the stored label |

---

## FSM Behavior

### IDLE

- Accepts `SET` commands and stores the label.
- Accepts `JUMP` commands and transitions to `CHECK`.

### CHECK

- Waits for an `LPAD` packet.
- If the received label matches the stored label:
  - Return to `IDLE`
- Otherwise:
  - Transition to `ERROR`

### ERROR

- Terminal state.
- Once entered, the FSM never leaves this state.

---

## State Diagram

```
                 +----------------------+
                 |                      |
                 |  SET (Store Label)   |
                 |                      |
                 v                      |
           +------------+               |
           |    IDLE    |---------------+
           +------------+
                 |
                 | JUMP
                 v
           +------------+
           |   CHECK    |
           +------------+
             |        |
     LPAD Match   LPAD Mismatch
             |        |
             v        v
          +------+ +--------+
          | IDLE | | ERROR  |
          +------+ +--------+
                       |
                       |
                  Terminal State
```

---

## Repository Structure

```
.
├── rtl
│   └── cfi_fsm.sv
├── tb
│   └── tb_cfi_fsm.sv
├── .github
│   └── workflows
│       └── ci.yml
├── README.md
└── .gitignore
```

---

## Verification

The design is verified using a self-checking SystemVerilog testbench.

The following scenarios are tested:

- Reset initializes the FSM to `IDLE`
- `SET` stores the label
- `JUMP` transitions to `CHECK`
- Matching `LPAD` returns to `IDLE`
- Mismatched `LPAD` transitions to `ERROR`
- `ERROR` behaves as a terminal state

All test cases pass successfully.

---

## Running the Simulation

Compile:

```bash
iverilog -g2012 -o sim rtl/cfi_fsm.sv tb/tb_cfi_fsm.sv
```

Run:

```bash
vvp sim
```

View the waveform:

```bash
gtkwave cfi_fsm.vcd
```

---

## Continuous Integration

A GitHub Actions workflow automatically:

- Compiles the RTL
- Runs the testbench
- Verifies successful simulation on every push and pull request

---

## Author

**Mansha Agarwal**

Linux Foundation LFX Mentorship Coding Challenge