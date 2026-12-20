# wb_mailbox register map

32-bit Wishbone B4 classic slave. Word address is `adr_i[4:2]`.

## SCRATCH (0x10)

| Bits | Name | Access | Reset | Behavior |
|---|---|---|---|---|
| 31:0 | SCRATCH | R/W | 32'h0000_0000 | Write: for each byte n where `sel_i[n] = 1`, store byte n of `dat_i` into byte n of SCRATCH. Bytes where `sel_i[n] = 0` keep their old value. Read: returns all 32 bits. |

## CTRL (0x00)

| Bits | Name | Access | Reset | Behavior |
|---|---|---|---|---|
| 0 | enable | R/W | 0 | 0 = pushes into the FIFO are ignored. 1 = mailbox on. Starts off. |
| 1 | clear | W, reads 0 | 0 | Write 1: empties the FIFO. Self-clears the next cycle. Always reads 0. a CTRL write only takes effect if sel_i[0] = 1 |
| 2 | irq_en | R/W | 0 | 1 = `irq_o` can go high. Starts off. |
| 3 | reserved | none | 0 | Reads 0. Writes ignored. |
| 7:4 | thresh | R/W | 4'hF | `irq_o` goes high when the FIFO count reaches thresh (if irq_en = 1). Max is 15, so it can't mean "exactly full" (16). |
| 31:8 | reserved | none | 0 | Reads 0. Writes ignored. |

- clear empties the FIFO and nothing else. overflow/underflow stay until W1C.
- irq_o = irq_en && (count >= thresh). Level, not a pulse. thresh = 0 means irq_o is high whenever irq_en = 1.

## STATUS (0x04)

| Bits | Name | Access | Reset | Behavior |
|---|---|---|---|---|
| 4:0 | count | R | 0 | Number of words in the FIFO (0 to 16). Writes ignored. |
| 5 | empty | R | 1 | 1 when count = 0. Writes ignored. |
| 6 | full | R | 0 | 1 when count = 16. Writes ignored. |
| 7 | reserved | none | 0 | Reads 0. Writes ignored. |
| 8 | overflow | R/W1C | 0 | Set to 1 when a push arrives while full. Stays 1 until the CPU writes 1 to this bit. Writing 0 leaves it alone. |
| 9 | underflow | R/W1C | 0 | Set to 1 when a pop arrives while empty. Stays 1 until the CPU writes 1 to this bit. Writing 0 leaves it alone. |
| 31:10 | reserved | none | 0 | Reads 0. Writes ignored. |

- W1C only takes effect if sel_i[1] = 1

## TXDATA (0x08)

| Bits | Name | Access | Reset | Behavior |
|---|---|---|---|---|
| 31:0 | TXDATA | W | n/a | Write: pushes all 32 bits of `dat_i` into the FIFO (`sel_i` ignored: if the CPU wants to push, we push). Checked in this order: (1) enable = 0: ignored completely, no push, no flag. (2) FIFO full: data dropped, overflow set. (3) Otherwise: push, count + 1. A read of TXDATA gets `err_o`. |

## RXDATA (0x0C)

| Bits | Name | Access | Reset | Behavior |
|---|---|---|---|---|
| 31:0 | RXDATA | R | n/a | Read: pops the oldest word and returns it on `dat_o`. Checked in this order: (1) enable = 0: closed, no pop, no flag, returns 0. (2) FIFO empty: returns 0, underflow set. (3) Otherwise: pop, count - 1. A write to RXDATA gets `err_o`. |

## Bus rules

- Every transfer to a valid address gets `ack_o`. A bad address gets `err_o`. Never both.
- `sel_i` is ignored on reads, for every register. A read always returns the full 32 bits.
- ack_o/err_o are registered. They come 1 + WAIT_STATES cycles after cyc_i && stb_i go high, and last exactly 1 cycle.
- Side effects (push, pop, W1C, register writes) happen once, on the same clock edge that raises ack_o. Error transfers have no side effects.
- err_o also waits WAIT_STATES cycles, like ack_o.