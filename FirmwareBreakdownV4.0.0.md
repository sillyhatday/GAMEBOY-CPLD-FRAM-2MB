## Firmware Explanation

I've done my best to understand what is going on in the firmware to better understand things for future projects. My explanations and comments are possibly not accurate, but I hope they will be of use to someone who is interested in learning more about this too.

You need to understand the hardware being dealt with. That's something I am fine with; it's the code side that has been a struggle to get right. There are a lot of references out there on how the Game Boy uses its address space, and that is the information needed to join this all together. Looking at it, it's clear the Game Boy can only directly access 32KB of ROM. That's why a memory mapper is needed: to give access to larger amounts of ROM. The mapper remained a custom part made for Nintendo only.

Aside from accessing ROM, the mapper also handles save data, or more specifically the SRAM on the cartridge. The Game Boy can directly access 8KB of SRAM on the cartridge, so the mapper also handles giving the console access to larger amounts of SRAM.

Nintendo allowed for a cartridge with 32KB of ROM and 8KB of SRAM, but no game ever used it. You might think it would need no mapper, and technically it doesn't. However, the mapper also controls when the SRAM can be selected, so such a cartridge would still need some basic logic in the mapper's place.

## What does a cartridge need to do?

To get anywhere with this, what needs to happen? What does a Game Boy do when running code from a cartridge?

- Read data from ROM
- Read data from SRAM
- Write data to SRAM

For a basic cartridge, that is all there is to it. As mentioned earlier, most carts use larger amounts of ROM, and the extra hardware to do so, the mapper, needs to be controlled by the system.

The system can only view the extra ROM through a small window, so the mapper needs to be told which part to show in that window.

Think of someone sat at a small reading desk. There is only space for two books on the desk, but the room holds many books. They can't all fit on the desk, so only two can be looked at at a time. To solve this, someone else, a librarian, takes one of the books on the desk and swaps it for any other book in the room. This way every book can be read.

To swap a book on the desk, the librarian needs instructions. They need to be told which book is wanted:

- Write to the mapper

For saving game data, like how many Bellsprout you caught, SRAM is needed.

To make notes, the librarian keeps a notepad for you in a locked drawer. To get the notepad, a password is needed. Only then can the notepad be read and written in. When it is not needed, it is locked back in the drawer for safekeeping.

For reading and writing to SRAM, the mapper needs a command:

- Write to the mapper

So for a typical game cartridge, what needs to be done is:

- Read data from ROM
- Read data from SRAM
- Write data to SRAM
- Write data to the mapper

This gives access to more ROM and to SRAM, and also keeps the data in SRAM safe (Bellsprout is safe).

## Address Values

It's beyond me to explain what address spaces are; there are other resources out there. We are going to get right into it.

The address spaces of main concern are:
```
0x0000 - 0x3FFF - Lower ROM Space
0x4000 - 0x7FFF - Upper ROM Space
0xA000 - 0xBFFF - External RAM Space
```
I find it helpful when dealing with hardware to break the hex values down into binary. It's more visual for me to see exactly which connections are doing what.
```
b00xx xxxx xxxx xxxx - Lower ROM Space. A15 & A14 must be low, everything else can be any value.
b01xx xxxx xxxx xxxx - Upper ROM Space. A15 must be low & A14 must be high, everything else can be any value.
b101x xxxx xxxx xxxx - External RAM Space. A15 & A13 must be high & A14 must be low, everything else can be any value.
```
In practice, when writing to the mapper, the bits that don't matter are usually left low.

On a simple 32KB ROM and 8KB RAM cartridge, you can read from all of those addresses and write to external RAM. This is dictated by the way it is wired; none of it can be changed.

To overcome the limitations, the mapper switches what data appears at the upper ROM space and external RAM space addresses. This is where writing data to the ROM space comes into play. As the ROM (on original carts) can't be written to, that space is free for the mapper to be written to. The mapper has its own set of addresses to be written to, but it cannot be read from, because the ROM answers all reads in that space. The mapper only ever takes data from the data bus and never puts data on it. The ROM address space for writing is broken down as follows (this project is for the MBC5 mapper and focuses only on that; on other mappers, 0x6000+ has its uses):
```
0x0000 - 0x1FFF - RAM Enable
0x2000 - 0x2FFF - Low ROM Bank Number
0x3000 - 0x3FFF - High ROM Bank Number
0x4000 - 0x5FFF - RAM Bank Number
0x6000 - 0x7FFF - Unused
```
To better understand how the hardware works, the binary is as follows:
```
b000x xxxx xxxx xxxx - RAM Enable - A15, A14 & A13 must be low, everything else can be any value.
b0010 xxxx xxxx xxxx - Low ROM Bank Number - A15, A14 & A12 must be low & A13 must be high, everything else can be any value.
b0011 xxxx xxxx xxxx - High ROM Bank Number - A15 & A14 must be low & A13 & A12 must be high, everything else can be any value.
b010x xxxx xxxx xxxx - RAM Bank Number - A15 & A13 must be low & A14 must be high, everything else can be any value.
```
>[!NOTE]
>A15 is never high, as that would put the address range at 0x8000+. The mapper only accepts writes in ROM space.

## Data Values

Once a component is addressed, you have to do something with it, which is to send it some data. Having the mapper's attention does nothing on its own; you need to hand it something.
The mapper expects the following data at its various address ranges:
```
RAM Enable       - Turns RAM on or off to prevent data loss. 0x0A (b0000 1010) enables it, any other value disables it.
Low Bank Number  - The lower 8 bits of the ROM bank shown in the upper ROM space. Accepts 0 to 255 (0x00 to 0xFF).
High Bank Number - The 9th bit of the ROM bank number. Accepts 0 or 1. (Not used here.)
RAM Bank Number  - Selects the bank of external RAM. Accepts 0 to 15 (0x00 to 0x0F).
```
This cart uses 2MB of ROM and 32KB of FRAM, so only 7 bits of the ROM bank (0 to 127) and 2 bits of the RAM bank (0 to 3) are stored.

## Select Logic

Along with addresses and data, the final part is three separate control signals. You can think of them as a kind of second address bus, but each one has its own special function and they are not numbered. They are:
```
RD - Read
WR - Write
CS - Chip Select
```
These are driven by the console and cannot be changed. They are used in combination with the address bus and data. They are active-low signals: a low value means active and a high value means inactive.

The best example of this is the ROM address space having two functions depending on whether it is being read or written:
```
0x0000 to 0x7FFF + RD = Read data from ROM (RD is low, WR and CS are high).
0x0000 to 0x7FFF + WR = Write to mapper (WR is low, RD and CS are high).
```
It's the same for reading and writing the RAM address space, but CS gets involved:
```
0xA000 to 0xBFFF + RD + CS = Read from external RAM (RD and CS are low, WR is high).
0xA000 to 0xBFFF + WR + CS = Write to external RAM (WR and CS are low, RD is high).
```
CS and A15 keep the ROM and RAM from both answering at once. Only A0 to A13 reach the ROM directly, so to the ROM, 0xA000 looks the same as 0x2000. The ROM is only enabled while A15 is low (0x0000 - 0x7FFF), so it stays quiet for RAM accesses. The RAM is only selected while CS is low and the address is in 0xA000 - 0xBFFF. Without this, the RAM and ROM would both output at the same time.

>[!NOTE]
>This is simplified; more detail is added later on.

## Firmware

### Declarations
```verilog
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
```

The first block of code sets up `wires`. These can be thought of as wires in the real world: they connect things to other things and have no memory. Declaring them here means they can be connected to other things, such as an external chip pin in the `Pin Planner` window. Declaring `input` or `output` tells the software which direction they go when assigned to an external pin. The comments on each line are a reference for where they connect later.

```verilog
    reg [6:1] rom_hi_bits;  // ROM bank bits 6..1
    reg       rom_b0_n;     // ROM bank bit 0, inverted (0 = bit set)
    reg [1:0] ram_bank;     // 4 x 8KB
    reg       ram_en;       // RAM enable bit
```

This block sets up registers. A `reg` can either store data or behave like a wire; it depends on how it is used. Here they are all used as memory (flip-flops). Using `[x:y]` creates a group of bits numbered from `x` down to `y`, so `rom_hi_bits` is bits 6 to 1. Grouping them this way means they can be referred to later as just `rom_hi_bits`, or individually as `rom_hi_bits[3]`.

```verilog
wire [6:0] rom_bank = {rom_hi_bits, ~rom_b0_n};
```

This line combines the two ROM registers into one 7-bit value. As stated, a wire holds no memory, but because this wire is connected directly to the two registers, it mirrors whatever state the registers are in.

These two registers were declared separately for a reason. `rom_b0_n` has `_n` at the end, which is a reminder that it is stored inverted (active low). When the registers are put together, it is inverted back with `~rom_b0_n`. This inversion is free, because a CPLD macrocell can output either polarity of its flip-flop. The point is the reset state: registers clear to 0 on reset, and a stored 0 in `rom_b0_n` means bank bit 0 is actually 1. This mimics the MBC5, which powers up with bank 1 selected. So at boot, the ROM address space 0x0000 to 0x7FFF covers banks 0 and 1, the first 32KB of ROM, instead of bank 0 repeated in the 0x4000 - 0x7FFF space.

### Console reset and writing data triggers
```verilog
// Register writes: 0000-7FFF, latched at end of write cycle.
    always @(posedge wr_n or negedge rst_n) begin
        if (!rst_n) begin                           // If in reset, clear registers
            rom_hi_bits <= 6'd0;
            rom_b0_n    <= 1'b0;   // bank 1
            ram_bank    <= 2'd0;
            ram_en      <= 1'b0;
        end else if (!a15) begin                    // If not in reset and A15 is low: 0x0000 - 0x7FFF
            case ({a14, a13})                       // Combine A14 and A13 into a 2-bit value
                2'b00: ram_en <= (d == 7'h0A);      // 0000-1FFF - A14 & A13 low. If data is 0x0A, ram_en = 1, else 0
                2'b01: if (!a12) begin              // 2000-2FFF - ROM bank - A14 low & A13 high. If A12 is low...
                           rom_hi_bits <= d[6:1];   // Store D1 to D6
                           rom_b0_n    <= ~d[0];    // Store D0 inverted
                       end                          // 3000-3FFF - Extended ROM bank - bit 8, n/a for 2MB
                2'b10: ram_bank <= d[1:0];          // 4000-5FFF - RAM bank - A14 high & A13 low. Store D0 & D1
                default: ;                          // 6000-7FFF unused on MBC5
            endcase
        end
    end
```

The next block of code is quite long, so it needs breaking down to follow what is going on. It looks complex (and to be honest it is), but it's not hard to follow.

```verilog
always @(posedge wr_n or negedge rst_n) begin
```

This says that when something happens, the block runs. It doesn't run whenever a signal is at a certain level, but at the exact moment a signal changes. Putting `posedge` or `negedge` before each signal picks which edge: `negedge rst_n` is the moment reset goes low (the console enters reset), and `posedge wr_n` is the moment WR goes high (a write cycle has finished). At the end of a write, we know the console's address and data are stable, so it's the right time to latch the data.

```verilog
        if (!rst_n) begin
            rom_hi_bits <= 6'd0;
            rom_b0_n    <= 1'b0;   // bank 1
            ram_bank    <= 2'd0;
            ram_en      <= 1'b0;
```

This is a nice simple block. `!` inverts a value, so `!rst_n` is true when `rst_n` is 0. The `_n` reminds us that in the real world reset is active low. So this statement really means: are we in reset?

If so, a 6-bit value of decimal 0 is put into the `rom_hi_bits` register, in other words six zeros, `000000`. The same applies to the next lines, which clears all the registers. Note that RAM is disabled on reset.

```verilog
end else if (!a15) begin                    // If not in reset and A15 is low: 0x0000 - 0x7FFF
            case ({a14, a13})                       // Combine A14 and A13 into a 2-bit value
```

`end` closes the previous `if` block, and `else if` means: if the previous check was false (not in reset), check this one instead. Here it checks whether A15 is low. If it is, we know the write is to the ROM address space 0x0000 - 0x7FFF, which is where the mapper listens. The `case` statement then decides what to do using A14 and A13, combined into a single 2-bit value.

If you look back at the section on writing to address spaces, you can see what this code is deciding. So far it has checked A15 to see if the write is in ROM space, and now it looks at A14 and A13 to see which part of ROM space. All that is missing so far is A12.

```verilog
               2'b00: ram_en <= (d == 7'h0A);      // 0000-1FFF
                2'b01: if (!a12) begin              // 2000-2FFF - ROM bank
                           rom_hi_bits <= d[6:1];   // Store D1 to D6
                           rom_b0_n    <= ~d[0];    // Store D0 inverted
                       end                          // 3000-3FFF - Extended ROM bank - n/a for 2MB
                2'b10: ram_bank <= d[1:0];          // 4000-5FFF - RAM bank
                default: ;                          // 6000-7FFF unused on MBC5
            endcase
        end
    end
```
Here comes A12! This is where the case picks which mapper register is being written: RAM enable, ROM bank or RAM bank. A12 only matters in one branch. 0x2000–0x3FFF covers both the ROM bank (0x2000–0x2FFF) and the extended ROM bank (0x3000–0x3FFF, not implemented here), and A12 is what tells them apart. Once more, stepping through each line:
```verilog
2'b00: ram_en <= (d == 7'h0A);
```
A14 and A13 are being treated as a 2-bit value. `2'b00` means: if that value is `00`, run the rest of the line.

The rest of the line puts a value into the `ram_en` register. The value comes from `(d == 7'h0A)`: take `d`, the data wires declared at the start, and compare them with the 7-bit hex value `0A`. `==` asks whether the two are equal, so the result is true or false, a 1 or a 0. That's what the code does, but why?

With A14 and A13 low, the address is in `0x0000 - 0x1FFF`. From earlier, this is either the RAM enable or ROM, depending on whether it's a write or a read. Since a WR edge got us here, we know data is being written, not read. So this enables or disables the SRAM: if the data is `0x0A`, RAM is enabled; anything else disables it. This is the password from the analogy earlier.

You may notice that `WR` runs the show for the mapper. The mapper is only ever told what to do; it never tells the system anything. Back when asking what a cartridge needs to do, every mapper function was the system telling the mapper what to do.
```verilog
2'b01: if (!a12) begin
```
If A14 is low and A13 is high, this line runs and checks whether A12 is low. If it is, the address is in `0x2000 - 0x2FFF`, which from earlier is the ROM bank register. If A12 is high (0x3000 - 0x3FFF, the extended ROM bank), nothing happens, because this 2MB cart doesn't need the 9th bit.

If this were a read, the mapper wouldn't be listening and the system would fetch data from the ROM.
```verilog
rom_hi_bits <= d[6:1];  // Store D1 to D6
rom_b0_n    <= ~d[0];   // Store D0 inverted
end
```
If A12 is low, the `rom_hi_bits` register is loaded from `d`. As declared at the start, `d` is a group of wires connected to external pins on the chip. So this stores the values on data pins D1 to D6 into the `rom_hi_bits` register.

Because the system needs to power up with bank 1 selected, `rom_b0_n` is stored inverted (see Declarations). So the value from D0 has to be inverted with `~d[0]` before it is stored, and it gets inverted back when it is read out into `rom_bank`.

Why is this done? It gives the mapper its instructions on which ROM bank to select. A write to `0x2000` tells the mapper: whatever data is on the bus right now, save it, that is the ROM bank required.

Note that this happens on the rising edge of `WR`, when the write cycle is over. By then everything should be stable. Data and address lines don't all switch at the same time, and they don't switch cleanly, so latching at this point is the correct thing to do. Older firmwares constantly updated the register while `WR` was low. That meant all the switching noise and random values got saved into the register as the bus changed state, and it was a game of chance whether the final correct data was saved properly.

At `end` the code leaves this `if` block and moves on.
```verilog
2'b10: ram_bank <= d[1:0];
```

Based on the previous lines, I bet you can figure out what this does. It saves the RAM bank number from D0 and D1.
```verilog
default: ;
```
If none of the previous cases matched (here, that's 0x6000 - 0x7FFF), do nothing. The registers keep their current values.
```verilog
wire [6:0] rom_hi = a14 ? rom_bank : 7'd0;  // If A14 is high use ROM bank value, else 0
```
This is a fairly simple statement: it declares a new wire and asks a true or false question in one line. It's a good example of a wire used internally and not assigned to an external pin.

The new wire `rom_hi` takes a value depending on A14. If A14 is high, `rom_hi` equals `rom_bank`. If A14 is low, `rom_hi` equals a 7-bit zero, `0000000`.

This line decides whether the system is addressing the lower or upper ROM space. The lower ROM space must always show bank 0, while the upper ROM space shows whichever bank is in the ROM bank register. The mapper drives the upper ROM address lines from the bank register, so it needs to release them (drive them to 0) when the lower ROM space is addressed. Otherwise, the selected bank would show up in the lower ROM space too.

`A14` is what tells the mapper whether the upper or lower ROM space is being addressed. The console's `A14` does not go directly to the ROM. The mapper creates an `RA14` that is connected to the ROM, and this is used to select ROM banks in 16KB chunks. If `RA14` never went low when the system's `A14` went low, ROM bank 0 would never be accessible. The same goes for all the address lines above it; they all need to be released.

As we know, the system has 16 address lines (A0 to A15), which allows for 64KB of addressable memory. Half of that is used for other things (VRAM, work RAM, cart RAM and so on), so A15 is only used to tell ROM from not-ROM. That leaves 32KB for ROM, split into two 16KB halves by A14. Banking works by swapping out the upper 16KB half. That leaves A0 to A13 connected directly to the ROM, so the system only directly controls a 16KB window within whichever bank is selected. The mapper is trusted to supply all the higher address lines, while still giving the system the first 16KB of ROM, bank 0, whenever it wants it.
```verilog
    // RRA14 is shared with FRAM A14: RAM bank bit whenever A15=1. Set the two RAM bank bits here.
    assign rra14 = a15 ? ram_bank[1] : rom_hi[0];  // Decide if rra14 is controlling ROM or RAM. A15 high = RAM
```
This part is not original mapper behaviour. It's needed because one output pin on the CPLD addresses both ROM and RAM. On original hardware, ROM and RAM have their own address lines from the mapper.

Sharing pins has no downside, because ROM and RAM are never accessed at the same time, and it saves I/O pins. Here it's only for 32KB of RAM; the MBC5 can address up to 128KB, and in that case more address pins could be shared. 32KB of SRAM only needs 15 address lines (A0 to A14), so only `RA14` needs to be shared. As it now does both ROM and RAM addressing, it's called `RRA14`.

The code breaks down like this. `assign` tells the compiler that this connection is always active: `rra14` always equals whatever is on the right-hand side, and updates the instant anything there changes. This is different from the `always @(posedge ...)` block earlier, which only acts at the exact moment of a signal edge and stores the result. An `assign` builds plain logic gates with no memory, much like a dedicated logic chip.

`rra14` is an output wire, so it is either high or low. Which one depends on `a15` and the stored registers. If `a15` is high, `rra14` equals `ram_bank[1]`. If `a15` is low, `rra14` equals `rom_hi[0]`.

In other words, it checks whether the system is addressing `0x0000 - 0x7FFF` or `0x8000 - 0xFFFF`. That's a large range, but it's enough to tell ROM from not-ROM, and in this case "not ROM" can be assumed to be RAM. If the system is addressing something internal, `rra14` switching to RAM addressing doesn't affect anything, because the select logic keeps the cartridge chips disabled.
```verilog
assign {ra20, ra19, ra18, ra17, rra16, rra15} = rom_hi[6:1];
```
Again, it starts with `assign`, so everything left of `=` is continuously updated. The output wires in curly brackets are joined to form a 6-bit value, which is driven by bits 6 to 1 of `rom_hi`. The least significant bit of `rom_hi` was already assigned to `rra14` above, depending on the state of A15.

This sets the high address line outputs of the mapper. They hold the selected ROM bank while the system addresses the upper ROM space. Since `rom_hi` changes with `a14`, these outputs drop to 0 whenever the system looks at the lower ROM space.
```verilog
assign aa13  = ram_bank[0];
```
Nice and simple: the output `aa13` equals the least significant bit of `ram_bank`. `aa13` only goes to the RAM, not the ROM; the cart bus A13 goes directly to the ROM. The RAM works in 8KB banks, so `aa13` does the same job for RAM banking that `RA14` does for ROM banking.
```verilog
assign ram_cs_n = ~(ram_en & rst_n & ~cs_n & a15 & ~a14 & a13);
```
The final line enables or disables the external RAM by driving its chip select pin high or low. It's only selected when every condition is true, to protect the data there. All of these need to be true for `ram_cs_n` to go to its active-low state:

- `ram_en`: the RAM enable from earlier (`0x0A` written to `0x0000 - 0x1FFF`) must be set.
- `rst_n`: the system is not in reset. The reset line is high.
- `~cs_n`: the input `cs_n` must be low (active).
- `a15`: the address is outside ROM space, `0x8000` or above.
- `~a14`: the address is below `0xC000`, so `0x8000 - 0xBFFF`.
- `a13`: the address is `0xA000` or above, which narrows it to the external RAM, `0xA000 - 0xBFFF`.

If any one of these becomes untrue, the RAM is deselected with `ram_cs_n` going high. Between the address decoding, the RAM enable and the reset line, a bug, crash or power glitch has a much harder time writing in the wrong place and ruining the save data.
