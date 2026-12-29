# Asynchronous FIFO Microarchitecture Specification

| Document Information | Details |
|---|---|
| Project | Asynchronous FIFO |
| Document Type | Microarchitecture Specification |
| Version | 1.0 |
| Status | Draft |
| Design Language | SystemVerilog |
| Architecture | Dual-clock asynchronous FIFO |

## 1. Overview

The asynchronous FIFO transfers data between two independent clock domains while preserving First-In, First-Out ordering.

The design uses dual-port memory, binary pointers for memory addressing, Gray-coded pointers for clock domain crossing (CDC), and independently synchronized reset release.

The architecture supports simultaneous read and write operations without requiring a fixed frequency or phase relationship between the clocks.

## 2. Design Features

- Parameterized data width and FIFO depth.
- Independent read and write clocks.
- Common asynchronous active-low reset.
- Independently synchronized reset deassertion.
- Gray-coded pointer synchronization.
- Two-stage CDC synchronizers.
- Registered full and empty flags.
- Overflow and underflow protection.
- Registered read data output.
- Support for consecutive read and write operations.

## 3. RTL Module Hierarchy

```text
async_fifo
├── u_reset_sync_wr     (reset_sync)
├── u_reset_sync_rd     (reset_sync)
├── u_wr_ptr_full       (wr_ptr_full)
├── u_rd_ptr_empty      (rd_ptr_empty)
├── u_sync_2ff_wr       (sync_2ff)
├── u_sync_2ff_rd       (sync_2ff)
└── u_fifo_mem          (fifo_mem)
```

### 3.1 RTL File Description

| File | Responsibility |
|---|---|
| `async_fifo_pkg.sv` | Design parameters |
| `async_fifo_intf.sv` | Interface signals and modports |
| `async_fifo.sv` | Top-level integration |
| `reset_sync.sv` | Reset synchronization |
| `sync_2ff.sv` | Gray pointer synchronization |
| `wr_ptr_full.sv` | Write pointer and full flag generation |
| `rd_ptr_empty.sv` | Read pointer and empty flag generation |
| `fifo_mem.sv` | Dual-port memory and registered read output |

## 4. Design Parameters

| Parameter | Default | Description |
|---|---:|---|
| `DATA_WIDTH` | 32 | Number of bits per FIFO entry |
| `FIFO_DEPTH` | 16 | Number of FIFO entries |
| `ADDR_WIDTH` | 4 | Memory address width |
| `PTR_WIDTH` | 5 | Binary and Gray pointer width |

### 4.1 Derived Parameters

```systemverilog
ADDR_WIDTH = $clog2(FIFO_DEPTH);
PTR_WIDTH  = ADDR_WIDTH + 1;
```

The additional pointer bit distinguishes a full FIFO from an empty FIFO when both memory addresses are identical.

### 4.2 Parameter Restrictions

- `DATA_WIDTH` must be greater than zero.
- `FIFO_DEPTH` must be a power of two.
- The minimum supported depth is four entries for the current pointer comparison implementation.

## 5. Clock Domain Partitioning

The design consists of two independent clock domains.

| Write Clock Domain | Read Clock Domain |
|---|---|
| `clk_wr` | `clk_rd` |
| `wr_rst_n` | `rd_rst_n` |
| `wr_en` | `rd_en` |
| `data_in` | `data_out` |
| `wr_ptr_bin` | `rd_ptr_bin` |
| `wr_ptr_gray` | `rd_ptr_gray` |
| `rd_ptr_gray_sync` | `wr_ptr_gray_sync` |
| `full` | `empty` |

Each clock domain independently manages its local pointer and status flag.

Information about the remote pointer is obtained through synchronization.

## 6. Internal Signals

| Signal | Width | Description |
|---|---:|---|
| `wr_ptr_bin` | PTR_WIDTH | Binary write pointer |
| `rd_ptr_bin` | PTR_WIDTH | Binary read pointer |
| `wr_ptr_gray` | PTR_WIDTH | Registered Gray write pointer |
| `rd_ptr_gray` | PTR_WIDTH | Registered Gray read pointer |
| `wr_ptr_gray_sync` | PTR_WIDTH | Write pointer synchronized into read domain |
| `rd_ptr_gray_sync` | PTR_WIDTH | Read pointer synchronized into write domain |
| `wr_addr` | ADDR_WIDTH | Write memory address |
| `rd_addr` | ADDR_WIDTH | Read memory address |
| `wr_rst_n` | 1 | Local write reset |
| `rd_rst_n` | 1 | Local read reset |
| `wr_accept` | 1 | Accepted write operation |
| `rd_accept` | 1 | Accepted read operation |

## 7. Memory Architecture

The FIFO implements dual-port memory with independent read and write clocks.

```systemverilog
logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];
```

The default configuration provides 16 entries of 32 bits each, resulting in 512 bits of storage.

### 7.1 Write Operation

A write operation is accepted on the rising edge of `clk_wr` when the following condition is satisfied.

```systemverilog
wr_accept = wr_rst_n && wr_en && !full;
```

An accepted write stores `data_in` at the current write address.

### 7.2 Read Operation

A read operation is accepted on the rising edge of `clk_rd` when the following condition is satisfied.

```systemverilog
rd_accept = rd_rst_n && rd_en && !empty;
```

An accepted read updates the registered `data_out` with the contents of the current read address.

### 7.3 Output Behavior

- `data_out` updates only after an accepted read.
- `data_out` retains its previous value during idle cycles and rejected reads.
- The FIFO does not implement First-Word Fall-Through (FWFT).
- Memory contents and `data_out` are not explicitly reset.
- Read data is considered invalid until the first successful read following reset.

## 8. Write Pointer Generation

The `wr_ptr_full` module manages the binary write pointer, Gray-coded write pointer and full flag.

### 8.1 Binary Pointer

```systemverilog
wr_ptr_bin_next = wr_ptr_bin + (wr_en && !full);
```

The pointer increments only when a write is accepted during normal operation.

### 8.2 Memory Address

```systemverilog
wr_addr = wr_ptr_bin[ADDR_WIDTH-1:0];
```

The lower bits select the memory location.

### 8.3 Pointer Wraparound

For a FIFO depth of 16, the memory address ranges from 0 to 15, while the five-bit binary pointer ranges from 0 to 31.

| Binary Pointer | Memory Address | Wrap Bit |
|---|---:|---:|
| 00000 | 0 | 0 |
| 01111 | 15 | 0 |
| 10000 | 0 | 1 |
| 11111 | 15 | 1 |
| 00000 | 0 | 0 |

## 9. Read Pointer Generation

The `rd_ptr_empty` module manages the binary read pointer, Gray-coded read pointer and empty flag.

### 9.1 Binary Pointer

```systemverilog
rd_ptr_bin_next = rd_ptr_bin + (rd_en && !empty);
```

The pointer increments only when a read is accepted during normal operation.

### 9.2 Memory Address

```systemverilog
rd_addr = rd_ptr_bin[ADDR_WIDTH-1:0];
```

Read pointer wraparound follows the same principle as write pointer wraparound.

## 10. Binary-to-Gray Code Conversion

Binary pointers are converted into Gray code before crossing clock domains.

```systemverilog
gray = binary ^ (binary >> 1);
```

Consecutive Gray code values differ by one bit, reducing the risk of incoherent pointer sampling during CDC.

| Decimal | Binary | Gray Code |
|---:|---|---|
| 0 | 0000 | 0000 |
| 1 | 0001 | 0001 |
| 2 | 0010 | 0011 |
| 3 | 0011 | 0010 |
| 4 | 0100 | 0110 |
| 5 | 0101 | 0111 |
| 6 | 0110 | 0101 |
| 7 | 0111 | 0100 |

Both Gray pointers are registered in their respective source clock domains before synchronization.

## 11. Clock Domain Crossing

The design implements two independent pointer synchronization paths.

| Source Signal | Destination Clock | Synchronized Signal |
|---|---|---|
| `wr_ptr_gray` | `clk_rd` | `wr_ptr_gray_sync` |
| `rd_ptr_gray` | `clk_wr` | `rd_ptr_gray_sync` |

### 11.1 Two-Stage Synchronizer

Each pointer passes through two sequential flip-flop stages operating on the destination clock.

```text
Source Gray Pointer
        │
        ▼
   First Stage FF
        │
        ▼
   Second Stage FF
        │
        ▼
Synchronized Gray Pointer
```

The first stage may experience metastability. The second stage provides additional resolution time before the pointer is consumed by destination-domain logic.

The synchronizer registers use the following synthesis attribute.

```systemverilog
(* ASYNC_REG = "TRUE" *)
```

Recognition and implementation of this attribute depend on the synthesis and physical design tools.

### 11.2 Data Crossing

FIFO payload data crosses clock domains through dual-port memory.

The synchronized pointers control access to stored data. Individual payload bits do not pass through two-stage synchronizers.

## 12. Full Flag Generation

The full flag is generated and registered in the write clock domain.

The next Gray-coded write pointer is compared against the synchronized Gray-coded read pointer.

The FIFO becomes full when the upper two Gray pointer bits are inverted and all remaining bits are identical.

```systemverilog
full_next =
    (wr_ptr_gray_next[PTR_WIDTH-1:PTR_WIDTH-2]
        == ~rd_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2])
    &&
    (wr_ptr_gray_next[PTR_WIDTH-3:0]
        == rd_gray_sync[PTR_WIDTH-3:0]);
```

Using the next write pointer allows the full flag to assert immediately after the last available entry is written.

While `full` is asserted, further writes are rejected.

## 13. Empty Flag Generation

The empty flag is generated and registered in the read clock domain.

```systemverilog
empty_next = (rd_ptr_gray_next == wr_gray_sync);
```

The empty flag asserts when the next read pointer matches the synchronized write pointer.

Using the next read pointer allows the empty flag to assert immediately after the last available entry is read.

While `empty` is asserted, further reads are rejected.

## 14. Status Flag Synchronization Latency

Full and empty flags depend on synchronized remote pointers.

Consequently, changes in FIFO availability take time to propagate between clock domains.

| Operation | Flag Behavior |
|---|---|
| Write fills the final available location | `full` asserts after the accepting write edge |
| Read removes the final available entry | `empty` asserts after the accepting read edge |
| Write into an empty FIFO | `empty` deasserts after write pointer synchronization and flag registration |
| Read from a full FIFO | `full` deasserts after read pointer synchronization and flag registration |

For an isolated remote pointer change, the nominal RTL propagation requires two destination clock edges for synchronization and one additional destination clock edge for flag registration.

Clock alignment affects elapsed time.

The design implements conservative status flags. A delayed flag deassertion may temporarily prevent an otherwise safe operation.

Both `full` and `empty` may be asserted simultaneously because they represent independent local views of FIFO availability.

## 15. Reset Architecture

The design uses a common asynchronous active-low reset, `rst_n`.

Each clock domain contains an independent reset synchronizer.

| Reset Synchronizer | Clock | Output |
|---|---|---|
| `u_reset_sync_wr` | `clk_wr` | `wr_rst_n` |
| `u_reset_sync_rd` | `clk_rd` | `rd_rst_n` |

### 15.1 Reset Assertion

When `rst_n` is asserted low, both reset synchronizers asynchronously clear their outputs.

| Signal | Reset Value |
|---|---|
| Write binary pointer | 0 |
| Read binary pointer | 0 |
| Write Gray pointer | 0 |
| Read Gray pointer | 0 |
| Synchronized pointers | 0 |
| `full` | 0 |
| `empty` | 1 |
| `wr_accept` | 0 |
| `rd_accept` | 0 |
| `data_out` | Retained or initially unknown |
| Memory contents | Retained |

Reset logically discards all previously stored FIFO entries.

### 15.2 Reset Deassertion

Following external reset deassertion, each local synchronizer shifts a logic one through its two flip-flop stages.

| Local Clock Event | FF1 | FF2 | Local Reset |
|---|---:|---:|---|
| External reset asserted | 0 | 0 | Active |
| First rising edge after release | 1 | 0 | Active |
| Second rising edge after release | 1 | 1 | Released after edge |
| Third rising edge after release | 1 | 1 | Normal operation permitted |

This table describes nominal RTL behavior with reset released away from the sampling edge.

Each clock domain completes reset recovery independently. A stopped clock prevents synchronous reset release in that domain.

### 15.3 Reset During Traffic

Reset assertion during normal operation clears the FIFO's logical state.

Previously accepted but unread entries are discarded. Normal transactions resume after local reset recovery.

## 16. Simultaneous Read and Write Operations

Read and write operations are evaluated independently using their respective local status flags.

| Write Condition | Read Condition | Result |
|---|---|---|
| `wr_en && !full` | `rd_en && !empty` | Both operations accepted |
| `wr_en && full` | `rd_en && !empty` | Read accepted |
| `wr_en && !full` | `rd_en && empty` | Write accepted |
| `wr_en && full` | `rd_en && empty` | Both operations rejected |

The table assumes both local resets have been released and the corresponding clock edges occur.

The design does not provide immediate data bypass from an accepted write to a simultaneous read on an empty FIFO.

## 17. CDC and Physical Design Requirements

The physical implementation must address the following requirements.

- Define read and write clocks as asynchronous.
- Identify and preserve synchronizer registers.
- Minimize delay between synchronizer stages.
- Apply appropriate Gray pointer bus skew and maximum delay constraints.
- Verify reset recovery and removal timing.
- Perform structural CDC and reset domain crossing analysis.
- Confirm dual-clock memory inference or memory macro implementation.
- Evaluate synchronizer reliability against the target MTBF requirement.

RTL simulation alone cannot establish metastability immunity.

## 18. Design Limitations

- FIFO depth is restricted to supported power-of-two values.
- No almost-full or almost-empty flags.
- No externally visible occupancy counter.
- No overflow or underflow error indicators.
- No First-Word Fall-Through mode.
- No independent external resets for individual clock domains.
- No external reset-completion indicators.
- Maximum operating frequencies depend on implementation and timing closure.

## 19. References

- `docs/specification/async_fifo_functional_spec.md`
- `rtl/async_fifo_pkg.sv`
- `rtl/async_fifo_intf.sv`
- `rtl/async_fifo.sv`
- `rtl/fifo_mem.sv`
- `rtl/wr_ptr_full.sv`
- `rtl/rd_ptr_empty.sv`
- `rtl/reset_sync.sv`
- `rtl/sync_2ff.sv`