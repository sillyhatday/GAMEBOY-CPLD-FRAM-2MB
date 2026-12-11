module gb_mbc_hybrid #(
    parameter INTERNAL_CLK_GATE = 1
) (
    input  wire wr_n,      // 37  GCLK1
    input  wire rst_n,     // 39  GCLR
    input  wire clk,       // 40  cart CLK (PHI)
    input  wire cs_n,      // 3   cart /CS (MREQ)
    input  wire a12,       // 5
    input  wire a13,       // 6
    input  wire a14,       // 8
    input  wire a15,       // 10
    input  wire d0,        // 12
    input  wire d1,        // 13
    input  wire d2,        // 14
    input  wire d3,        // 15
    input  wire d4,        // 18
    input  wire d5,        // 19
    input  wire d6,        // 20
    input  wire d7,        // 21

    output wire aa13,      // 22  FRAM A13
    output wire rra14,     // 23  flash A14 + FRAM A14
    output wire rra15,     // 25
    output wire rra16,     // 27
    output wire ra17,      // 28
    output wire ra18,      // 31
    output wire ra19,      // 33
    output wire ra20,      // 34
    output wire ra21,      // 35  (29F032 only)
    output wire ram_cs_n   // 43
);

    wire [7:0] d = {d7, d6, d5, d4, d3, d2, d1, d0};

    reg [7:1] rom_hi_bits;  // ROM bank bits 7..1
    reg       rom_b0_n;     // ROM bank bit 0, inverted (power-up 0 = bank 1)
    reg [1:0] ram_bank;
    reg       ram_en;
    reg       mbc1_3x;      // 3000-3FFF acts as ROM bank register
    reg       mbc1_6x;      // 6000-7FFF has been written
    reg       mbc1_mode;    // MBC1 mode bit (6000-7FFF D0)
    reg       locked;       // bank >= 32 seen: MBC5 game

    wire [7:0] rom_bank = {rom_hi_bits, ~rom_b0_n};

    // Fit note: each write enable is forced into one macrocell ("synthesis keep") so
    // Quartus uses the macrocell clock enable instead of expanding hold terms into every
    // register (otherwise the design may not fit 32 macrocells). Delay is only on the
    // D/enable path, sampled at /WR rising edge, so latching is unchanged.
    wire d_zero   /* synthesis keep */;
    wire bank_we  /* synthesis keep */;
    wire ram_we   /* synthesis keep */;

    assign d_zero = ~(d[7] | d[6] | d[5] | d[4] | d[3] | d[2] | d[1] | d[0]);
    wire   d_big  = d[7] | d[6] | d[5];                  // >= $20

    // ROM bank write: 2000-2FFF always; 3000-3FFF if nonzero, or $00 once MBC1 is
    // detected and not locked.
    assign bank_we = ~a15 & ~a14 & a13 & (~a12 | ~d_zero | (mbc1_3x & ~locked));
    // RAM bank write: 4000-5FFF, always latched (MBC1 mode decides if it is used).
    assign ram_we  = ~a15 & a14 & ~a13;

    wire ren_we = ~a15 & ~a14 & ~a13;                    // 0000-1FFF
    wire m6x_we = ~a15 &  a14 &  a13;                    // 6000-7FFF

    always @(posedge wr_n or negedge rst_n) begin
        if (!rst_n) begin
            rom_hi_bits <= 7'd0;
            rom_b0_n    <= 1'b0;                         // bank 1
            ram_bank    <= 2'd0;
            ram_en      <= 1'b0;
            mbc1_3x     <= 1'b0;
            mbc1_6x     <= 1'b0;
            mbc1_mode   <= 1'b0;
            locked      <= 1'b0;
        end else begin
            if (ren_we)  ram_en <= (d == 8'h0A);
            if (bank_we) begin
                rom_hi_bits <= d[7:1];
                rom_b0_n    <= ~(d[0] | d_zero);         // $00 -> bank 1, stored inverted
            end
            if (bank_we & (d_zero | a12)) mbc1_3x <= 1'b1;
            if (bank_we & d_big)          locked  <= 1'b1;
            if (ram_we)  ram_bank <= d[1:0];
            if (m6x_we)  begin mbc1_6x <= 1'b1; mbc1_mode <= d[0]; end
        end
    end

    // 0000-3FFF -> bank 0, 4000-7FFF -> rom_bank
    wire [7:0] rom_hi = a14 ? rom_bank : 8'd0;

    // RAM bank: MBC1 detected and in mode 0 -> bank 0, otherwise the 4000-5FFF value.
    wire       mbc1_ram0 = mbc1_3x & mbc1_6x & ~locked & ~mbc1_mode;
    wire [1:0] ram_bk    = mbc1_ram0 ? 2'd0 : ram_bank;

    assign rra14 = a15 ? ram_bk[1] : rom_hi[0];
    assign {ra21, ra20, ra19, ra18, ra17, rra16, rra15} = rom_hi[7:1];
    assign aa13  = ram_bk[0];

    wire ram_sel = ram_en & rst_n & ~cs_n & a15 & ~a14 & a13;

    generate
        if (INTERNAL_CLK_GATE) begin : g_gate
            assign ram_cs_n = ~(ram_sel & ~clk);
        end else begin : g_nogate
            assign ram_cs_n = ~ram_sel;
        end
    endgenerate

endmodule
