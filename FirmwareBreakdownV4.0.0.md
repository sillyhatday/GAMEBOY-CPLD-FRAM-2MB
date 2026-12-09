## Firmware Explanation

I've done my best to understand what is going on in the firmware to better understand things for future projects. My explanations and comments are possible not accurate, but I hope it will
be of use for someone who is interested in learning more about this also.

There needs to be understanding of the hardware being dealt with. That's something I am fine with, it's the code side that has been a struggle to get right. There is a lot of references out there
to look at on how the Gameboy system uses its address space, this is the information needed to join this all together. Looking at this information it's clear the Gameboy can only directly access
32KB of ROM. That's why the memory mapper is needed, to enable access for larger amounts of ROM, and this remained a custom made part for Nintendo only.

Aside from accessing ROM, the mapper also handles save data, or more specifically the SRAM on the cartridge. The Gameboy can directly access 8KB of SRAM on the cartridge. So the mapper also handles
allowing the console to access larger amounts of SRAM.

It seems as though Nintendo had allowed for a cartridge with 32KB of ROM and 8KB of SRAM to be made, but no game ever used it. You might think that it would require no mapper - technically it doesn't - however
the mapper also has control of when the SRAM can be selected. So such a cartridge would require at least some basic logic in the mappers place.

## What does a cartridge need to do?

To get anywhere with this, what is it that needs to happen? What does a Gameboy do when running code from a cartridge?

	- Read data from ROM
    - Read data from SRAM
    - Write data to SRAM

For a basic cartridge, that is all there is to it. Knowing from earlier that most carts use larger amounts of ROM and there is extra hardware to do so, that extra hardware - the mapper -  needs to be controlled by the system.

For the extra ROM space, the system can only view it through a small window. So the mapper needs telling which window is needed to be looked at.

Think of someone sat at a small reading desk. There is only space for two books on the desk. The room itself holds many books. There isn't enough space to put all the books on the desk, so you can only look at two books at a time. To solve this, someone else will take one of the books on the desk and swap it for any other book in the room. With this method every book can be viewed.

To swap a book from the desk, the other person needs some instructions. They need telling what book is wanted:

	- Write to the mapper

For saving game data, like how many Bellsprout you caught, SRAM is needed.

To make notes on whatever is wanted, the other person keeps a notepad for you in a locked drawer. To get the notepad, a verbal password is needed. Only then can the notepad be read and written into. When it is not required it is locked back in the drawer for safe keeping.

For reading and writing to SRAM, the mapper needs a command:

	- Write to the mapper

So for a typical game cartridges, what needs to be done is:

- Read data from ROM
- Read data from SRAM
- Write data to SRAM
- Write data to mapper

This allows access to more ROM, access to SRAM and also keeps data in SRAM safe (Bellsprout is safe).

## Address Values

It's beyond me to explain what address spaces are, there are other resources out there. We are just going to get right into it.

The address spaces of main concern are:
```
0X0000 - 0x3FFF - Lower ROM Space
0x4000 - 0x7FFF - Upper ROM Space
0xA000 - 0xBFFF - External RAM Space
```
I find it helpful when dealing with hardware to breakdown the hex values into binary. It's more visual for me to see exactly what connections are doing what.
```
b00xx xxxx xxxx xxxx - Lower ROM Space. A15 & A14 must be low, everything else can be any value.
b01xx xxxx xxxx xxxx - Higher ROM Space. A15 must be low & A14 must be high, everything else can be any value.
b101x xxxx xxxx xxxx - External RAM Space. A15 & A13 must be high & A14 must be low, everything else can be any value.
```
In practice the bits that don't matter should be low.
On a simple 32KB ROM and 8KB RAM cartridge, you can read from all those addresses and write to external RAM. This is dictated literally by the way it is wired, none of this can be changed.

To overcome the limitations, the mapper switches out what data appears at the high ROM space & external RAM space addresses. This is where writing data to the ROM space comes into play.
As the ROM (on original carts) can't be written to, it leaves this space open for the mapper to be written to. The mapper has its own set of address space to be written to, while it cannot be
read from as the ROM is hogging all the address space. The mapper only ever takes data from the data bus and never puts data on the data bus. This ROM address space for writing is broken down
as such (this project is for the MBC5 mapper and focuses on only that, 0x6000+ has it's uses):
```
0x0000 - 0x1FFF - RAM Enable
0x2000 - 0x2FFF - Low ROM Bank Number
0x3000 - 0x3FFF - High ROM Bank Number
0x4000 - 0x5FFF - RAM Bank Number
0x6000 - 0x7FFF - Unused
```
To better understand how the hardware works, the binary is as follows:
```
b0001 xxxx xxxx xxxx - RAM Enable - A15, A14 & A13 must be low 7 A12 must be high, everything else can be any value.
b0010 xxxx xxxx xxxx - Low ROM Bank Number - A15, A14 & A12 must be low & A13 must be high, everything else can be any value.
b0011 xxxx xxxx xxxx - High ROM Bank Number - A15 & A14 must be low & A13 & A12 must be low, everything else can be any value.
b0100 xxxx xxxx xxxx - RAM Bank Number - A15, A13 & A12 must be low, A14 must be high, everything else can be any value.
```
>[!NOTE]
>A15 is never high, that would put the address range at 0x8000+ which is reserved for internal system components.

## Data Values

Once a component is addressed, you have to do something with it, which is to send it some data. Setting an address for the mapper alone doesn't do anything when you have its attention, you need to hand it something.
The mapper expects the following information at its various address ranges.
```
RAM Enable - This is to keep RAM on or off. Prevents data loss. Only accepts 0xA0 (b1010 0000).
Low Bank Number - This to select bank of the lowest ROM back. Accepts values from 0 to 255 (0x00 to 0xFF).
High Bank Number - This is to select bank of the high ROM bank. Accepts values of 0 or 1. (Not used here)
RAM Bank Number - This is to select bank of the external RAM. Accepts values of 0 to 16 (0x00 - 0x0F).
```
## Select Logic

Along with addresses and data, the final part is the use of 3 separate logic bits. You can think of them as a kind of second address bus, but each bit has a slightly special function and they are not numbered. Those being:
```
RD - Read
WR - Write
CS - Chip Select
```
These are hard wired and cannot be changed. They are used in combination with the address bus and data. They are inverted signals, a low value means active & a high value means inactive.

The best example of this is the ROM address space has two functions depending on if being read or written:
```
0x0000 to 0x7FFF + RD = Read data from ROM (RD line is low, WR and CS is high).
0x0000 to 0x7FFF + WR = Write to mapper (WR line is low, RD and CS is high).
```
It's the same for the RAM address space to read and write to it but CS gets involved:
```
0xA000 to 0xBFFF + RD + CS = Read from external RAM (RD and CS are low, WR is high).
0xA000 to 0xBFFF + WR + CS = Write to external RAM (WR and CS are low, RD is high).
```
RAM access uses CS to keep ROM from waking up. 0xA000 to the ROM looks like 0x0000, that extra data line required to tell the difference doesn't go to it directly, it comes from the mapper. Without CS the RAM and ROM would both output together. Along with A15 being a part of it but that will come up later!

>[!NOTE]
>This is simplified until later on where more detail is added.

## Firmware

### Declarations
```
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

The first block of code sets up `wires`. These are things that can be thought of as wires in the real world. The connect things to other things & they have no memory. Declaring these here means we can also connect to them to stuff,
such as to an external chip pin in the `pin assignment` window. Declaring `input` or `output` tells the software what they are for if assigned to an external pin. Comments on each line help to reference where they are to connect to later.

```
    reg [6:1] rom_hi_bits;  // ROM bank bits 6..1
    reg       rom_b0_n;     // ROM bank bit 0, inverted (0 = bit set)
    reg [1:0] ram_bank;     // 4 x 8KB
    reg       ram_en;		// RAM enable bit
```

This block sets up registers. These can store data bits or be used as a `wire`, it depends how they are used. They are all used for memory here. Using [x:y] sets up multiple registers and assigns them a name from `x` to `y`. Here that is `rom_high_bits[x]`. Generally this is declared this way so you can group those bits. You can refer to them later using just `rom_high_bits`.

```
wire [6:0] rom_bank = {rom_hi_bits, ~rom_b0_n};
```

This line combines 2 registers from before into one. As stated, a wire holds no memory, but being that this wire is connected directly to the two registers, it mirrors whatever state the registers are in.

These two registers were declared separately for a reason. You can see `rom_b0_n` has `_n` at the end. That's a nice notation to remind us that these values are active low. When these registers are put together, `rom_b0_n` is inverted by writing `~rom_b0_n`. This is a free inversion as the registers are just regular flip flops, with an inverting and non-inverting output (sort of). This means `rom_bank` is using the 'non-inverting' output for d0 instead. This is mimics the power up behaviour of an MBC5 mapper that powers up with d0 set as 1. Therefore meaning, ROM address space 0x000 to 0x7FFF covers ROM bank 0 and 1 at boot time. Covering the first 32KB of ROM space instead of the first 16KB repeated in the 0x4000 - 0x7FFF space.

### Console reset and writing data triggers
```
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
```

The next block of code is quite long, so it needs breaking down to follow what is going on. It looks complex (and to be honest it is) but it's not hard to follow.

```
always @(posedge wr_n or negedge rst_n) begin
```

This states that whenever some statement is true, we want something to happen. In this case, whenever either `wr_n` or `rst_n` is true, run the always block. The extra bit here is that this doesn't run whenever these statements are true, but also the exact time. Putting `posedge` and `negedge` before each truth check means at the exact moment these become true, it is run. In this case when `rst_n` goes low - meaning the console is in reset - or the moment `wr_n` goes high - when a write sequence is complete - we know that the console is ready to latch the data being written to an address.
```
        if (!rst_n) begin
            rom_hi_bits <= 6'd0;
            rom_b0_n    <= 1'b0;   // bank 1
            ram_bank    <= 2'd0;
            ram_en      <= 1'b0;
```

This is a nice simple block. If reset is not true, then continue. True here meaning that, is `rst_n` is equal to 1. adding `!` inverting the statement meaning, is `rst_n` false? The `_n` reminding us that in the real word, reset is active low. So this statement really means; are we in reset?

If true, a 6 bit value of decimal 0 is put into the `rom_hi_bits` register. In other words, six zeros `000000`. This same logic applies to the next lines.
```
end else if (!a15) begin					// If not in reset and A15 is low 0x0000 - 0x7FFF
            case ({a14, a13})						// Reference values on A13 and A14 later
```

End tells the previous if statement it is finished & if the statement was false, check if the next is true. In this case, is A15 address line false or 0? If true, we know from the start of this that the address space is looking at the cartridge, not the internal console. The case statement then runs using A14 and A13 to decide what to do. The way it is written is that A14 and A13 are combined into a 2-bit value for reference later.

If you reference the start of this in the section about writing to address spaces, you can see what this section of code might be deciding. So far it has checked A15 to decide if we are addressing cartridge space and now looking at A14 and A13, to look at what is being addresses in cartridge space. All that is missing so far is A12.
```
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
```
Here comes A12, so this code is responsible for deciding if the console is writing to: the mapper ROM bank register, extended ROM bank register (not inplemented here) or enabling external RAM. Once more, stepping through each line.
```
2'b00: ram_en <= (d == 7'h0A);
```
A14 and A13 were previously used as a reference and are being looked at as a 2 bit value. The `2'b00` is to take that two bit value and if it is true, do the rest of the line. The rest being as follows.

Take the `ram_en` register and put a value in in there. That value is determined by the statement `(d == 7'h0A)` meaning, take `d` - the wire declared earlier on at the start - then compare it with a 7 bit hex value of `0A`. The `==` is asking if those values are equal, so the result is true or false, a 1 or a 0. That's what the code is doing, but why is it doing?

In this case, with A13 and A14 being low, we are looking at address space `0x0000 - 0x1FFF`. Referencing again from earlier, this is either, the RAM enable address space or ROM address space. As `WR` was involved to get here, we know that we are writing data and not reading data. So this is to do with SRAM, specifically to enable or disable it. If that data value is `0x0A` or not `0x0A`, this will enable or disable external RAM. This is the password from the analogy used earlier.

You may notice that `WR` is running the show for the mapper. The mapper is only ever told what to do, never tells the system itself what to do. Back when asking what a cartridge needs to do, every mapper function was just having the system tell the mapper what to do.
```
2'b01: if (!a12) begin
```
If A14 and A13 were not both low before, they are checked again. The same way as before. If A14 is low and A13 is high, check the if statement. This is simply, is A12 not true or low. If that is the case, this is address range `0x2000 to 0x2FFF` which earlier is noted to be the ROM bank register when writing to the game cartridge.

If this was a read, then the mapper wouldn't be listening and the system would fetch data from the ROM.
```
rom_hi_bits <= d[6:1];	// Store D1 to D6
rom_b0_n    <= ~d[0];
end
```
If A12 is low, then `rom_hi_bits` register has a value put into it, this value is from `d`. As declared at the start, this references a bunch of wires. These wires are connected to external pins on the chip. So this stores the values of each pin from `d[1]` to `d[6]` into the `rom_hi_bits` register.

As the system was needed to power up with bank 1 selected, `d[0]` was inverted. This means it is always inverted, so when storing a value in `d[0]` it needs to be inverted again to be the correct value.  The value put in register `rom_b0_n` is inverted from the actual value on `d[0]`.

Why is this being done? This is to give the mapper instructions on which memory bank is to be selected. The address `0x2000` was given to the mapper to tell it that whatever data is on the bus right now, save it, that is the ROM bank required.

Take note that this takes place on the rising edge of `WR`, when the write sequence is over. By this time everything should be stable. Not all data lines switch at the same time, same with address lines, they also don't switch cleanly. Performing the operation at that point is the correct thing to do. Older firmwares constantly updated the register while `WR` was low. This meant all switching noise and random data values got saved in the register as the system bus changed state. It was a game of chance that the final correct data was saved properly.

At `end` the code breaks out of the statement and onto the next.
```
2'b10: ram_bank <= d[1:0];
```

Based on the previous line, I bet you can figure out what it does. It is the register to save the RAM bank number.
```
default: ;
```
If no previous statements were true, then fall through the case. If none were true, then do nothing.
```
wire [6:0] rom_hi = a14 ? rom_bank : 7'd0;		// Declare internal 7 bit bus - If A14 is high use ROM bank value else 0
```
This is a fairly simple statement, it declares a new wire and asks a true or false question in one line. This is a good example of how a wire can be used internally and not assigned to external pins. 

Declare new wire `rom_hi` and make it equal a value depending on the state of A14. If A14 is high or true, `rom_hi` is equal to `rom_bank`, if A14 is low or false, `rom_hi` is equal to 7-bit decimal value of zero `0000000`.

The reason for this line of code is to decide if the system is addressing the upper or lower ROM bank. The lower ROM bank must always be bank 0. The upper ROM bank can be whatever value is in the ROM bank register. As the mapper holds certain address lines based on the ROM bank register, it needs to release those address lines when the lower ROM bank is selected. If they were not released, the upper bank would show up in the lower bank also.

`A14` is what changes state to determine if the upper or lower rom bank is selected. `A14` does not go direct to the ROM. The mapper creates a `RA14`  that is connected to the ROM. This is used for selecting rom banks in 16KB chunks.
If `RA14` never went low when the systems `A14` went low, ROM bank 0 would never be accessible. It's the same for all address lines above this. They all need to be released.

As we know, the system has 16 address lines (0 to 15), this allows for 64KB of addressable memory. Half of this is used for system components. That makes A15 of no use here. Leaving 32KB of space. Memory banking works by swapping the upper 16KB of memory. A14 then indicates if the upper or lower bank is being addressed. That leaves 16KB of memory space that is directly connected to the ROM, A0 to A13. That means the system can only directly access 16KB of ROM. The mapper is trusted with passing all the other data to the system, while allowing the system to access the first 16KB of ROM that it directly controls, whenever it wants to.
```
    // RRA14 is shared with FRAM A14: RAM bank bit whenever A15=1. Set the two RAM bank bits here.
    assign rra14 = a15 ? ram_bank[1] : rom_hi[0];	// Decide if rra14 is controlling ROM or RAM. A15 high = RAM
```
This section is not original mapper behaviour. This is needed as one output pin on the CPLD addresses both ROM & RAM. On the original hardware, ROM and RAM have their own address lines from the mapper.

Combining them into shared pins has no downsides and saves IO pins. In this case, it's only for 32KB of RAM, the MBC5 can address up to 128KB. For that case, all the address pins can be shared. 32KB SRAM only goes up to 15 address lines, so only `RA14` needs to be shared. As it's now doing ROM and RAM addressing it's called `RRA14`.

The code breaks down like this. Starting with `assign` tells the compiler that this statement is to be updated constantly. `rra14` is to always equal something. This was used earlier also for doing something at an exact time, `wr_n` and `rst_n` and which clock edge too. This basically builds a logic gate that is always active, much like a dedicated chip.

In this statement `rra14` is one of two states, true or false. As it is an output wire, it's high or low. This is determined by `a15` being high or low and values saved in registers. If `a15` is high, then `rra14` is equal to the value saved in `ram_bank[1]`. If `a15` is low, then `rra14` is equal to the value saved in `rom_hi[0]`.

In other words, it sees if the system is addressing `0x0000 - 0x7FFF` or `0x8000 - 0xFFFF`. It's a large scope, but it's enough to see if the system is looking at ROM or not ROM. It can be assumed "not ROM" is RAM in this case. If the system is addressing something internal, `rra14` controlling RAM will not affect anything going on there. When addressing internal system components, the separate logic lines disable the cartridge components.
```
assign {ra20, ra19, ra18, ra17, rra16, rra15} = rom_hi[6:1];
```
Again, it starts with `assign` for continuous updates to everything left of `=`. In this case all the output wires in curly brackets are joined up to create a 6-bit binary number. This binary number is then updated with the values on the `rom_hi` wire. The least significant bit of `rom_hi` was already assigned to `rra14` previously, depending on the state of A15.

This is what sets the high address line outputs on the mapper. These are what holds the selected ROM bank while the system addresses the upper ROM bank. As `rom_hi` changes based on `a14`, all these outputs are updated based on if the system is looking at the upper or lower ROM bank.
```
assign aa13  = ram_bank[0];
```
Nice and simple. The output wire `aa13` is equal to the least significant bit of `ram_bank`. The output `aa13` only goes to the RAM and not the ROM. The cart bus A13 goes directly to the ROM. The RAM operates in 8KB banks, so that is why A13 is used much like A14 is for ROM banking.
```
assign ram_cs_n = ~(ram_en & rst_n & ~cs_n & a15 & ~a14 & a13);
```
The final line of code is to enable or disable external RAM. This means to assert the RAM chip select pin high or low. This is only done when certain conditions are true, in order to protect the data there. This list needs to be 100% correct for `ram_cs_n` to change into its active low condition.

- `ram_en` Condition earlier that checked if `0x0A` was written to `0x0000 - 0x 1FFF`, must be true.
- `rst_n` The system is not in reset. Reset line is high.
- `~cs_n` The input wire `cs_n` must be low, an active low signal.
- `a15` The system must be addressing outside of ROM space `0x8000 - 0xFFFF`.
- `~a14` The system isn't addressing system components over `0xBFFF` range, only in `0x8000 - 0xBFFF`.
- `a13` The system is only looking at external RAM `0xA000 - 0xBFFF`.

If any one of these becomes untrue, RAM is deselected with `cs` going high. A bug or crash could cause a write in the wrong place and ruin the save data.
