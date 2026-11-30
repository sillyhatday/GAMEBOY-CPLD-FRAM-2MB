// MBC5-compatible mapper for "Gameboy Cart MBC5 Compatible CPLD 2MB ROM 32KB FRAM" (rev 2.00)
// Target: Altera EPM3032ATC44 (pinout in gb_mbc5_fram.qsf). Same CPLD pinout as the SRAM board.
//
// ROM : 29F016, 2MB = 128 x 16KB banks (flash /CE = A15, /OE = RD, /WE = WR direct)
// RAM : FM1808 FRAM, 32KB = 4 x 8KB banks
//       FRAM /CE = CLK | RAM_CS  (74LVC1G332, U5)  -> fresh /CE edge every bus cycle
//       FRAM /OE = RD, /WE = WR, A13 = AA13, A14 = RRA14 (shared with flash A14)
//
// Differences from the SRAM build:
//  * No TPS3613 supervisor: /RST (pin 44) now comes straight from the cart edge and
//    there is no battery switch-over. Registers must come up in a safe state on their
//    own, without relying on /RST being low at power-on:
//      - ram_en powers up 0 (CPLD registers clear at power-up) -> FRAM disabled.
//      - ROM bank bit 0 is stored INVERTED (rom_b0_n), so the all-zero power-up state
//        already means "bank 1". No preset / NOT-gate push-back needed. This also makes
//        the code portable to ATF15xx, which likewise powers up with registers cleared.
//  * RAM_CS must be glitch-free: FRAM starts a (destructive-read + restore) cycle on any
//    /CE falling edge, and a runt pulse can corrupt a row. RAM_CS is a single AND
//    product term gated by the console's /CS, so address-line skew cannot glitch it.
//  * FM1808 latches the address on /CE falling. AA13 comes straight from a register and
//    RRA14 switches to the RAM bank bit as soon as A15=1, both well before /CS falls.
//
// Kept from the (hardware-tested) SRAM build:
//  * All registers async-reset by cart /RST; RAM_CS also gated by /RST.
//  * RAM enable only on exactly $0A (D6..D0; D7 not routed to CPLD).
//  * Registers latch on the rising edge of /WR (address + data stable).
//  * CLK (pin 35) is not used by the CPLD; the CLK gating is done by U5.
module gb_mbc5_fram (
    input  wire       wr_n,     // pin 2
    input  wire       rd_n,     // pin 3  (unused, kept for pin reservation)
    input  wire       cs_n,     // pin 5  cart /CS (MREQ)
    input  wire       rst_n,    // pin 44 cart /RST (direct from edge connector)
    input  wire       a12,      // pin 6
    input  wire       a13,      // pin 8
    input  wire       a14,      // pin 10
    input  wire       a15,      // pin 12
    input  wire [6:0] d,        // D0..D6

    output wire       aa13,     // FRAM A13
    output wire       rra14,    // flash A14 AND FRAM A14 (shared net)
    output wire       rra15,    // flash A15
    output wire       rra16,    // flash A16
    output wire       ra17,     // flash A17
    output wire       ra18,     // flash A18
    output wire       ra19,     // flash A19
    output wire       ra20,     // flash A20
    output wire       ram_cs_n  // to 74LVC1G332 -> FRAM /CE
);

    reg [6:1] rom_hi_bits;  // ROM bank bits 6..1
    reg       rom_b0_n;     // ROM bank bit 0, inverted (0 = bit set)
    reg [1:0] ram_bank;     // 4 x 8KB
    reg       ram_en;

    wire [6:0] rom_bank = {rom_hi_bits, ~rom_b0_n};

    // Register writes: 0000-7FFF, latched at end of write cycle.
    always @(posedge wr_n or negedge rst_n) begin
        if (!rst_n) begin
            rom_hi_bits <= 6'd0;
            rom_b0_n    <= 1'b0;   // bank 1
            ram_bank    <= 2'd0;
            ram_en      <= 1'b0;
        end else if (!a15) begin
            case ({a14, a13})
                2'b00: ram_en <= (d == 7'h0A);                    // 0000-1FFF
                2'b01: if (!a12) begin                            // 2000-2FFF
                           rom_hi_bits <= d[6:1];
                           rom_b0_n    <= ~d[0];
                       end                                        // 3000-3FFF = bit 8, n/a for 2MB
                2'b10: ram_bank <= d[1:0];                        // 4000-5FFF
                default: ;                                        // 6000-7FFF unused on MBC5
            endcase
        end
    end

    // ROM: 0000-3FFF -> bank 0, 4000-7FFF -> rom_bank (MBC5 allows bank 0 here).
    wire [6:0] rom_hi = a14 ? rom_bank : 7'd0;

    // RRA14 is shared with FRAM A14: RAM bank bit whenever A15=1 (flash deselected then).
    assign rra14 = a15 ? ram_bank[1] : rom_hi[0];
    assign {ra20, ra19, ra18, ra17, rra16, rra15} = rom_hi[6:1];
    assign aa13  = ram_bank[0];

    // FRAM select: A000-BFFF, enabled, not in reset. Single product term (glitch-free).
    assign ram_cs_n = ~(ram_en & rst_n & ~cs_n & a15 & ~a14 & a13);

endmodule
