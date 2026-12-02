// MBC5 mapper with automatic MBC1 compatibility (merged with insideGadgets
// R1 hybrid detection ideas, Alex / insideGadgets, CC-BY)
// for "Gameboy Cart MBC5 Compatible CPLD 2MB ROM 32KB SRAM"
// Target: Altera EPM3032ATC44 (same pinout as gb_mbc5.v / gb_mbc5.qsf)
//
// Based on gb_mbc5.v. All reliability measures are unchanged:
//  * All registers async-reset by cart /RST (TPS3613 also pulls it low at ~4.15V).
//  * RAM_CS gated combinationally by /RST.
//  * RAM_CS decoded from console /CS + A15/A14/A13, never A-lines alone.
//  * RAM enable only on exactly $0A (D6..D0).
//  * Registers latch on rising edge of /WR (address + data stable).
//  * SRAM A13 driven straight from a register.
//  The detection logic below is only extra flags updated on the same /WR edge.
//
// MBC1 compatibility (always on, no switch). All flags cleared by /RST.
//  1. Bank 0 -> bank 1: writing $00 to the ROM bank register selects bank 1.
//  2. mbc1_3x: makes 3000-3FFF act as the ROM bank register (as on MBC1).
//     Set by a $00 write to 2000-3FFF (Alex's trigger), or by any NONZERO
//     write to 3000-3FFF (a 2MB MBC5 game only ever writes $00 there).
//     Nonzero writes to 3000-3FFF are always accepted.
//     $00 writes to 3000-3FFF are accepted only if mbc1_3x && !locked,
//     so MBC5 games writing $00 to $3000 (bank bit 8) keep working.
//  3. locked: any bank write >= $20 (32) marks the game as MBC3/MBC5
//     (a <=512KB MBC1 game never needs it). Blocks rule 2's $00 handling
//     and rule 4.
//  4. mbc1_6x: set by any write to 6000-7FFF (MBC1 mode register).
//     If mbc1_3x && mbc1_6x && !locked, writes to 4000-5FFF are ignored,
//     so a <=512KB / 8KB-RAM MBC1 game can't move its save into another bank.
//
// Cost (MBC5 behaviour lost):
//  * Games that deliberately map bank 0 at 4000-7FFF get bank 1.
//  * An MBC5 game under 512KB that writes $00 to 2000-3FFF and later $00 to
//    $3000 will be pushed to bank 1.
//  * An MBC5 game that writes $00 to 2000-3FFF and to 6000-7FFF before any
//    bank >= 32 loses RAM banking.
//  * The cart test ROM's "bank 0 at 4000" check will report a fault (expected).
// Not covered: MBC1 games over 512KB (4000-5FFF as ROM bits 5-6).
module gb_mbc_hybrid (
    input  wire       wr_n,     // pin 2
    input  wire       rd_n,     // pin 3  (unused, kept for pin reservation)
    input  wire       cs_n,     // pin 5  cart /CS (MREQ)
    input  wire       rst_n,    // pin 44 cart /RST
    input  wire       a12,      // pin 6
    input  wire       a13,      // pin 8
    input  wire       a14,      // pin 10
    input  wire       a15,      // pin 12
    input  wire [6:0] d,        // D0..D6

    output wire       aa13,     // SRAM A13
    output wire       rra14,    // flash A14 AND SRAM A14 (shared net)
    output wire       rra15,    // flash A15
    output wire       rra16,    // flash A16
    output wire       ra17,     // flash A17
    output wire       ra18,     // flash A18
    output wire       ra19,     // flash A19
    output wire       ra20,     // flash A20
    output wire       ram_cs_n  // to TPS3613 /CEIN
);

    reg [6:0] rom_bank;   // 7 bits = 128 banks = 2MB
    reg [1:0] ram_bank;   // 2 bits = 4 banks = 32KB
    reg       ram_en;
    reg       mbc1_3x;    // 3000-3FFF acts as ROM bank register
    reg       mbc1_6x;    // 6000-7FFF has been written
    reg       locked;     // bank >= 32 seen: MBC3/MBC5 game

    // Fit note: the write enables are each forced into ONE macrocell
    // ("synthesis keep"). Without this Quartus expands every enable into each
    // register's D input (hold = ~en & q), the product terms explode and the
    // design fails to fit 32 macrocells. With it, each register uses the
    // macrocell's single-product-term clock enable and D = data.
    // Extra delay is only on the D/enable path, sampled at /WR rising edge,
    // so the latching reliability is unchanged.
    wire d_zero   /* synthesis keep */;
    wire bank_we  /* synthesis keep */;
    wire ram_we   /* synthesis keep */;

    assign d_zero = ~(d[6] | d[5] | d[4] | d[3] | d[2] | d[1] | d[0]);
    wire   d_big  = d[6] | d[5];                         // >= $20
    wire [6:0] bank_val = {d[6:1], d[0] | d_zero};       // $00 -> $01

    // ROM bank write: 2000-2FFF always; 3000-3FFF if nonzero, or $00 once
    // MBC1 is detected and not locked.
    assign bank_we = ~a15 & ~a14 & a13 & (~a12 | ~d_zero | (mbc1_3x & ~locked));
    // RAM bank write: 4000-5FFF unless MBC1 RAM lock is active.
    assign ram_we  = ~a15 & a14 & ~a13 & ~(mbc1_3x & mbc1_6x & ~locked);

    wire ren_we = ~a15 & ~a14 & ~a13;                    // 0000-1FFF
    wire m6x_we = ~a15 &  a14 &  a13;                    // 6000-7FFF

    // Register writes, latched at end of write cycle (rising edge of /WR).
    always @(posedge wr_n or negedge rst_n) begin
        if (!rst_n) begin
            rom_bank <= 7'd1;
            ram_bank <= 2'd0;
            ram_en   <= 1'b0;
            mbc1_3x  <= 1'b0;
            mbc1_6x  <= 1'b0;
            locked   <= 1'b0;
        end else begin
            if (ren_we)  ram_en   <= (d == 7'h0A);
            if (bank_we) rom_bank <= bank_val;
            if (bank_we & (d_zero | a12)) mbc1_3x <= 1'b1;
            if (bank_we & d_big)          locked  <= 1'b1;
            if (ram_we)  ram_bank <= d[1:0];
            if (m6x_we)  mbc1_6x  <= 1'b1;
        end
    end

    // ROM: 0000-3FFF -> bank 0, 4000-7FFF -> rom_bank.
    wire [6:0] rom_hi = a14 ? rom_bank : 7'd0;

    // RRA14 is shared with SRAM A14: RAM bank bit when A15=1 (flash /CE = A15).
    assign rra14 = a15 ? ram_bank[1] : rom_hi[0];
    assign {ra20, ra19, ra18, ra17, rra16, rra15} = rom_hi[6:1];
    assign aa13  = ram_bank[0];

    // SRAM select: A000-BFFF, enabled, not in reset.
    assign ram_cs_n = ~(ram_en & rst_n & ~cs_n & a15 & ~a14 & a13);

endmodule
