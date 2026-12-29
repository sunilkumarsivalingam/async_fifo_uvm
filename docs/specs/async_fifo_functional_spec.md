# Asynchronous FIFO — Functional Specification

## 1. Document Control

| Field | Description |
|---|---|
| Project | Asynchronous FIFO |
| Document Type | Functional Specification |
| Version | 1.0 |
| Status | Draft |
| Design Language | SystemVerilog |
| Verification Methodology | UVM |

## 2. Introduction

The Asynchronous First-In First-Out (FIFO) is a parameterized
storage component designed to transfer data safely between two
independent clock domains.

The FIFO maintains the order of accepted write transactions and
provides independent read and write operations.

## 3. Scope

The design supports a single logical FIFO queue operating across
independent write and read clock domains.

The design shall provide:

- Data transfer across asynchronous clock domains.
- Preservation of data ordering.
- Overflow and underflow protection.
- Independent read and write operations.
- Common asynchronous reset.
- Configurable data width and FIFO depth.

## 4. Functional Block Diagram

```mermaid
flowchart LR
    A[Write Domain] -->|wr_en, data_in| B[Asynchronous FIFO]
    B -->|full| A
    C[Read Domain] -->|rd_en| B
    B -->|data_out, empty| C
    D[Write Clock] --> B
    E[Read Clock] --> B
    F[Common Reset] --> B
```

## 5. Features

- Single-queue asynchronous FIFO.
- Independent read and write clocks.
- Active-low asynchronous reset.
- Independent reset recovery in each clock domain.
- Parameterized data width and depth.
- Registered read data output.
- Write-domain full indication.
- Read-domain empty indication.
- Overflow and underflow protection.
- Support for back-to-back transactions.

## 6. Design Parameters

| Parameter | Default | Description |
|---|---:|---|
| DATA_WIDTH | 32 | Number of bits per FIFO entry |
| DEPTH | 32 | Maximum number of stored entries |

### 6.1 Parameter Restrictions

- DATA_WIDTH shall be a positive integer.
- DEPTH shall be a power of two.
- Minimum supported DEPTH shall be 4.
- Parameters shall remain constant during simulation.

Example supported FIFO depths include 4, 8, 16, 32, 64 and 128.

## 7. Interface Specification

All signal directions are defined relative to the DUT.

### 7.1 Common Signals

| Signal | Direction | Width | Description |
|---|---|---:|---|
| rst_n | Input | 1 | Active-low asynchronous reset |

### 7.2 Write Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk_wr | Input | 1 | Write clock |
| wr_en | Input | 1 | Write request |
| data_in | Input | DATA_WIDTH | Input data |
| full | Output | 1 | Write-side full indication |

### 7.3 Read Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk_rd | Input | 1 | Read clock |
| rd_en | Input | 1 | Read request |
| data_out | Output | DATA_WIDTH | Registered output data |
| empty | Output | 1 | Read-side empty indication |

## 8. Clock Requirements

### 8.1 Write Clock

- Write operations shall be sampled on the rising edge of clk_wr.
- Write input signals shall satisfy applicable setup and hold
  requirements relative to clk_wr.
- The full flag shall belong to the write clock domain.

### 8.2 Read Clock

- Read operations shall be sampled on the rising edge of clk_rd.
- Read input signals shall satisfy applicable setup and hold
  requirements relative to clk_rd.
- The empty flag and data_out shall belong to the read clock domain.

### 8.3 Clock Relationship

The write and read clocks shall operate independently.

The design shall support:

- Write clock faster than read clock.
- Read clock faster than write clock.
- Equal clock frequencies with independent phases.
- Non-integer frequency ratios.
- Arbitrary phase relationships.

No fixed frequency or phase relationship shall be required.

Both clock frequencies shall remain within the implementation's
supported timing limits.

## 9. Reset Requirements

### 9.1 Reset Assertion

Reset shall be asynchronous and active low.

When rst_n is asserted, the FIFO shall discard all stored data
logically and restore its externally visible reset state.

| Signal | Reset Value |
|---|---|
| full | 0 |
| empty | 1 |
| data_out | 0 |

Reset shall take priority over all write and read requests.

Physical memory contents are unspecified during reset.
Previously stored data shall not be returned as valid data
following reset.

### 9.2 Reset Deassertion

Reset recovery shall occur independently in each clock domain.

Following deassertion of rst_n:

- wr_en shall remain inactive for at least two rising edges of clk_wr.
- rd_en shall remain inactive for at least two rising edges of clk_rd.
- The first permitted operation is on the third rising edge of
  the corresponding clock domain.
- Requests during the recovery interval are outside the supported
  operating protocol.

The reset recovery interval shall restart whenever rst_n is
asserted again.

### 9.3 Reset During Operation

Reset may be asserted during:

- Idle operation.
- Write operation.
- Read operation.
- Concurrent read and write operations.
- Full FIFO condition.
- Empty FIFO condition.
- Partially occupied FIFO condition.

All previously accepted but unread entries shall be discarded.

## 10. Write Operation

A write transaction shall be accepted on the rising edge of
clk_wr when reset recovery is complete and:

```systemverilog
wr_en && !full
```

The full flag used for acceptance shall be the value immediately
before the rising edge.

| wr_en | full | Expected Behavior |
|---|---|---|
| 0 | 0 | No write |
| 0 | 1 | No write |
| 1 | 0 | Accept write |
| 1 | 1 | Reject write |

### 10.1 Successful Write

- The FIFO shall store data_in.
- The accepted data shall be appended after all previously
  accepted unread data.
- At most one word shall be accepted per write clock cycle.

### 10.2 Back-to-Back Writes

The FIFO shall support consecutive write requests on successive
rising edges of clk_wr whenever full is deasserted.

## 11. Read Operation

A read transaction shall be accepted on the rising edge of
clk_rd when reset recovery is complete and:

```systemverilog
rd_en && !empty
```

The empty flag used for acceptance shall be the value immediately
before the rising edge.

| rd_en | empty | Expected Behavior |
|---|---|---|
| 0 | 0 | No read |
| 0 | 1 | No read |
| 1 | 0 | Accept read |
| 1 | 1 | Reject read |

### 11.1 Successful Read

- The oldest unread FIFO entry shall be returned.
- data_out shall update after the accepting rising edge of clk_rd.
- The returned entry shall be removed from the FIFO.
- At most one word shall be returned per read clock cycle.

### 11.2 Output Data Retention

The data_out signal shall retain its previous value when:

- rd_en is deasserted.
- A read request is rejected because empty is asserted.

Reset shall override data retention.

### 11.3 Back-to-Back Reads

The FIFO shall support consecutive read requests on successive
rising edges of clk_rd whenever empty is deasserted.

## 12. Concurrent Read and Write Operations

Read and write operations may occur independently or concurrently.

Each operation shall be evaluated using its corresponding local
clock and status flag.

| Write-side Condition | Read-side Condition | Expected Behavior |
|---|---|---|
| !full && wr_en | !empty && rd_en | Accept both |
| full && wr_en | !empty && rd_en | Reject write, accept read |
| !full && wr_en | empty && rd_en | Accept write, reject read |
| full && wr_en | empty && rd_en | Reject both |

The fourth condition is permitted because the status flags
represent independent clock-domain views of FIFO availability.

Coincident rising edges shall not provide an immediate bypass
between write and read operations.

## 13. Status Flag Behavior

### 13.1 Full Flag

The full flag shall indicate that the write domain cannot
currently accept additional data.

- full shall be generated in the write clock domain.
- A write that consumes the last available entry shall cause
  full to assert.
- Writes shall be rejected while full is asserted.
- Following a successful read, full may remain asserted until
  the write domain recognizes the newly available space.

### 13.2 Empty Flag

The empty flag shall indicate that the read domain cannot
currently return additional data.

- empty shall be generated in the read clock domain.
- A read that consumes the last available entry shall cause
  empty to assert.
- Reads shall be rejected while empty is asserted.
- Following a successful write, empty may remain asserted until
  the read domain recognizes the newly available data.

### 13.3 Flag Latency

Cross-domain status information may require multiple destination
clock cycles to become visible.

The FIFO shall permit conservative flag behavior while cross-domain
information propagates.

- full may remain asserted after space becomes available.
- empty may remain asserted after data becomes available.
- full shall never permit a write that exceeds FIFO capacity.
- empty shall never permit a read of unavailable data.

Both flags may temporarily be asserted simultaneously.

The maximum supported flag recovery latency shall be finalized
during architecture review.

## 14. Overflow and Underflow Protection

### 14.1 Overflow

An overflow attempt occurs when wr_en and full are both asserted
at a rising edge of clk_wr.

The FIFO shall:

- Reject the write request.
- Preserve all previously accepted unread data.
- Preserve FIFO ordering.
- Resume accepting writes when full is deasserted.

### 14.2 Underflow

An underflow attempt occurs when rd_en and empty are both asserted
at a rising edge of clk_rd.

The FIFO shall:

- Reject the read request.
- Retain the previous data_out value.
- Preserve FIFO integrity.
- Resume accepting reads when empty is deasserted.

## 15. Data Integrity and Ordering

The FIFO shall guarantee the following properties between resets:

- First-In First-Out ordering.
- No loss of accepted data.
- No duplication of accepted data.
- No unintended modification of stored data.
- No valid read of unwritten data.
- Correct operation across repeated fill and drain cycles.
- Correct operation across memory address wraparound.

Repeated identical data values shall be supported.

## 16. Timing Requirements

| Operation | Timing Requirement |
|---|---|
| Write acceptance | Rising edge of clk_wr |
| Read acceptance | Rising edge of clk_rd |
| Read data availability | After accepting read edge |
| Reset assertion | Asynchronous |
| Write reset recovery | Two complete write clock sampling edges |
| Read reset recovery | Two complete read clock sampling edges |
| Maximum write throughput | One word per write clock |
| Maximum read throughput | One word per read clock |

## 17. Operating Restrictions

- Input control signals shall contain valid binary values during
  normal operation.
- data_in shall contain valid binary data during accepted writes.
- Both clock domains shall observe the common reset.
- The FIFO does not support independent domain resets.
- The FIFO does not support first-word fall-through operation.
- Almost-full and almost-empty indications are outside the
  current design scope.
- Separate overflow and underflow indication signals are outside
  the current design scope.
- FIFO occupancy counters are not exposed externally.

## 18. Functional Requirements and Acceptance Criteria

| Requirement ID | Requirement |
|---|---|
| AFIFO-REQ-001 | Support independent read and write clocks |
| AFIFO-REQ-002 | Support parameterized data width and depth |
| AFIFO-REQ-003 | Support asynchronous active-low reset |
| AFIFO-REQ-004 | Support independent local reset recovery |
| AFIFO-REQ-005 | Accept valid write requests |
| AFIFO-REQ-006 | Accept valid read requests |
| AFIFO-REQ-007 | Preserve FIFO data ordering |
| AFIFO-REQ-008 | Prevent data corruption |
| AFIFO-REQ-009 | Prevent overflow |
| AFIFO-REQ-010 | Prevent underflow |
| AFIFO-REQ-011 | Generate write-domain full indication |
| AFIFO-REQ-012 | Generate read-domain empty indication |
| AFIFO-REQ-013 | Support concurrent read and write operations |
| AFIFO-REQ-014 | Support back-to-back write operations |
| AFIFO-REQ-015 | Support back-to-back read operations |
| AFIFO-REQ-016 | Retain output data when no read is accepted |
| AFIFO-REQ-017 | Support reset during active traffic |
| AFIFO-REQ-018 | Support repeated FIFO wraparound |
| AFIFO-REQ-019 | Prevent data duplication |
| AFIFO-REQ-020 | Support recovery following rejected operations |

## 19. References

- Asynchronous FIFO Microarchitecture Specification
- Asynchronous FIFO Design Verification Architecture
- Asynchronous FIFO Verification Test Plan