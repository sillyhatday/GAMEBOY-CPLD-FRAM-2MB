// MBC5-compatible mapper for "Gameboy Cart MBC5 Compatible CPLD 2MB ROM 32KB SRAM/FRAM" 
// ROM : 29F016, 2MB = 128 x 16KB banks (flash /CE = A15, /OE = RD, /WE = WR direct)
// RAM : FM1808 FRAM, 32KB = 4 x 8KB banks
//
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

	// Everything setup as a 'wire'. Literal wire. on when on, off when off. No memory 
	// that a reg can be set as.

    reg [6:1] rom_hi_bits;  // ROM bank bits 6..1
    reg       rom_b0_n;     // ROM bank bit 0, inverted (0 = bit set)
    reg [1:0] ram_bank;     // 4 x 8KB
    reg       ram_en;		// RAM enable bit
	
	// Registers for remembering stuff.
		// rom_hi_bits 	= Selected ROM bank stored here D1 to D6
		// rom_b0_n 	= Rom bank bit D0 stored here inverted. Bank 1 is selectable without a clean reset/powerup
		// ram_bank		= Selected RAM bank stored here
		// ram_en		= Storage for if RAM is enabled or not
		
    wire [6:0] rom_bank = {rom_hi_bits, ~rom_b0_n};
	
	// Assigns to two registers into an internal data bus called rom_bank. A normal data bus of 7 bits.
	// Comma used to slap data onto the end of other data.
	// ~ is for data inversion. rom_b0_n flip flop has an inverted out. Free hardware cost.

    // Register writes: 0000-7FFF, latched at end of write cycle.
    always @(posedge wr_n or negedge rst_n) begin
        if (!rst_n) begin							// If in reset clear registers
            rom_hi_bits <= 6'd0;
            rom_b0_n    <= 1'b0;   // bank 1
            ram_bank    <= 2'd0;
            ram_en      <= 1'b0;
        end else if (!a15) begin					// If not in reset and A15 is low 0x0000 - 0x7FFF
            case ({a14, a13})						// Reference values on A13 and A14 later
                2'b00: ram_en <= (d == 7'h0A);      // 0000-1FFF - Case runs when A14 & A13 are low. Compares data bits d with 0x0A. If a match it is true which is 1 put in ram_en
                2'b01: if (!a12) begin              // 2000-2FFF - ROM bank - Case runs when A14 is low & A13 is high. If A12 is low...
                           rom_hi_bits <= d[6:1];	// Store D1 to D6
                           rom_b0_n    <= ~d[0];	// Store D0 in its inverted state
                       end                          // 3000-3FFF - Extended ROM bank - bit 8, n/a for 2MB
                2'b10: ram_bank <= d[1:0];          // 4000-5FFF - RAM bank - Case runs when A14 is high & A13 is low. Store data bits D0 & D1
                default: ;                          // 6000-7FFF unused on MBC5
            endcase
        end
    end

    // ROM: 0000-3FFF -> bank 0, 4000-7FFF -> rom_bank (MBC5 allows bank 0 here).
    wire [6:0] rom_hi = a14 ? rom_bank : 7'd0;		// Declare internal 7 bit bus - If A14 is high use ROM bank value else 0

    // RRA14 is shared with FRAM A14: RAM bank bit whenever A15=1. Set the two RAM bank bits here.
    assign rra14 = a15 ? ram_bank[1] : rom_hi[0];	// Decide if rra14 is controlling ROM or RAM. A15 high = RAM
    assign {ra20, ra19, ra18, ra17, rra16, rra15} = rom_hi[6:1]; // Set various wires to value on rom_hi bus
    assign aa13  = ram_bank[0];						// aa13 is not shared so just holds it's value all the time. Causes no problems

    // FRAM select: A000-BFFF, enabled, not in reset. Single product term (glitch-free).
    assign ram_cs_n = ~(ram_en & rst_n & ~cs_n & a15 & ~a14 & a13);
	// All 6 conditions must be true for RAM to be selected. Result is inverted.
	// ram_en - game has selected RAM
	// rst_n - not in reset
	// ~cs_n - console CS is active
	// a15 - A15 is high
	// ~a14 - A14 is low
	// a13 - A13 is high

endmodule
