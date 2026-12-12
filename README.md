# GAMEBOY-MBC5-CPLD-2MB

>[!WARNING]
>Current circuit board revision does not include support for the MAX7000 or ATF150x CPLD without bodges.

## Introduction:

This is my take of a CPLD based flash cart for the Gameboy.

The whole project is based from Alex's project from years back. Without that project, I would never have picked this up and spend my time figuring out how to work with CPLDs. I am not a programmer and do not claim to be. Picking up Alex's code I can see how things work with my previous knowledge of how carts operate.

The newest update has been done with the help of AI. I just wanted to get this thing done so it is off my active project list. Even though AI has helped, I have learned a little bit more about how CPLDs work because of it. In the future I'd like to use the knowledge to do another project.

Some reasons to build this project are:

	+ No need for sourcing a donor cartridge
	+ Multi MBC compatibility (removed in newest release)
	+ Cheaper to build vs a donor cart (initially not, more made, more saved)

>[!IMPORTANT]
> In the newest firmware, MBC1 compatibility mode is removed! This project is designed with MBC5 functionality as the main priority. Compatibility with MBC1 is added on top, therefore, compatibility is not guaranteed. Super Mario Land 2 & Zelda: Link's Awakening work here, where they have issues running on a normal MBC5 chip. However, Donkey Kong Land does not work.

>[!NOTE]
>For updates, see towards the end of the readme

## 🟦 Project State:

### :green_circle: Done

	- Get a cartridge that works well enough
	- Make the Altera 3032A & 3064A both work
	- Fix SRAM problems with MAX7000 and edge case MAX3000
	- Fix this readme after half updating and rage quitting. Remove V2.0 PCB pics.
	- Write draft of instructions for programming Atmel chips
	- Fix all bugs with FRAM. Flash GBX now works reliably (Atmel devices to do).
	- Some issues with SRAM in FlashGBX with Atmel 1502A. Check hardware over & adjust SVF export settings. (I had the wrong part).
	- Test flashing the correct Atmel chips in circuit

### :yellow_circle: In Progress

	- Update power test results for new firmware.

### :white_circle: To Do

	- Move FRAM chip select glue logic into software.
	- Design some hardware to flash Atmel chips in circuit
	- Update PCB to include solder jumper for different CPLD families.

## 🟨 Prerequisites

	* The full components parts list and cart PCB
	* (Optional) JTAG adaptor PCB
	* Altera USB Blaster or FT232 for JTAG (cheap clones work)
	* Windows PC with Quartus II Programmer, Quartus II Web Edition or OpenOCD
	* GBxCart and related software
 	* Modified Gameboy cart shell or (optional) 3D printed Game Gear cart adaptor
	* Equipment to solder tiny SMD components
	* Skills to solder tiny SMD components reliably

## 🔌 CPLD Information

>[!TIP]
>Information on chosing a CPLD <br>
>[ALTERA PROGRAMMING GUIDE](AlteraProgrammingGuide.md) <br>
>[ATMEL PROGRAMMING GUIDE](AtmelProgrammingGuide.md) <br>
>[CPLD POWER USAGE](CartPowerUse.md) <br>

Prices vary, these are typical.

| Model | Cost x1 | Vendor |
| ----- | ------- | ------ |
| 3032A: | €1.16 | Aliexpress |
| 3064A: | €1.60 | Aliexpress |
| 7032S: | €1.85 | Aliexpress |
| 1504A: | €1.97 | Mouser |

Depending on the model, the AP2127K-3.3TRG1 may not be needed.

| Model | AP2127K | Jumper |
| ----- | ------- | ------ |
| 3032A | YES | NO |
| 3064A | YES | NO |
| 7032S | NO | YES |
| 1502A | NO | YES |

## 🟦 Parts List

### Cartridge x1

>[!IMPORTANT]
>When ordering cartridge PCBs, make sure to choose 0.8mm thickness and gold plating. <br>
>Altera MAX3000 & MAX7000 CPLDs are obselete and only found on Aliexpress. I suggest the 3032A. (MAX7000 is a relic at this point). <br>
>If ordering MAX7000, get the S version, otherwise throw your money in a fire. Eg, EPM7032S <br>
>Atmel ATF150x parts can be bought new from reputable sellers. However they are trickier to program for the average person. <br>
>Order FRAM from Aliexpress & eBay at your own risk, they are known to be ***extremely*** unreliable. <br>

### FRAM Parts List

| Part No. | Package | Qty |
| -------- | ------- | --- |
| 29F016 | TSOP48 | 1 |
| FM1808 | SOIC28 | 1 |
| CPLD** | TQFP44 | 1 |
| 74LVC1G332 | TSOP6 | 1 |
| AP2127K-3.3TRG1*** | SOT23-5 | 1 |
| Cap 100nF | 0603 | 4 |
| Cap 1uF | 0603 | 2 |
| Res 10K | 0603 | 1 |

### SRAM Parts List

| Part No. | Package | Qty |
| -------- | ------- | --- |
| 29F016 | TSOP48 | 1 |
| IS62C256* | SOIC28 | 1 |
| CPLD** | TQFP44 | 1 |
| AP2127K-3.3TRG1*** | SOT23-5 | 1 |
| TPS3613-01DGSR | 10VSSOP | 1 |
| 2N7002 | SOT23 | 1 |
| Cap 100nF | 0603 | 5 |
| Cap 1uF | 0603 | 1 |
| Res 10K | 0603 | 1 |
| Res 49K9 | 0603 | 1 |
| Res 130K | 0603 | 1 |
| Bat Holder | AliExp | 1 |

**Other alternatives include, but are not limited to: AS6C6256, CY62256, R1LP5256. <br>
***EPM3064A, EPM3032A, EPM7064S, EPM7032S, ATF1504A or ATF1502A. <br>
****See CPLD info*

### JTAG Adaptor

| Part No. | Qty |
| -------- | --- |
| DS Lite Cart Conn | 1 |
| USB C USB4125 | 1 |
| Pin Headers | 2x5-P2.54mm |
| GG Adaptor or Shell | 1 |
| USB Blaster | 1 |

>[!TIP]
>Link to [Game Gear Adaptor](https://www.thingiverse.com/thing:5830799)

## Build Photos

<img width="760" height="532" alt="cpldfram3" src="https://github.com/user-attachments/assets/41530c03-686e-400e-816a-e2e53a2379e0" />

<img width="817" height="894" alt="CPLDcartcomp" src="https://github.com/user-attachments/assets/bdbadce4-4fd0-4a40-a44a-f138d2c1ebd6" />

<img width="518" height="533" alt="cpldfram2" src="https://github.com/user-attachments/assets/77461c35-323b-4296-aec4-04a6360b78a8" />

**Different CPLD** <br>
<img width="750" height="725" alt="CPLDcartclose" src="https://github.com/user-attachments/assets/519aafab-0ec3-47fe-abc3-09b49094288e" />

**Original Prototype** <br>
<img width="734" height="637" alt="Prototype3064A" src="https://github.com/user-attachments/assets/b9e41937-1537-47e6-a22d-27dc9e45a5e8" />

## Update November 2026

I have finally got this finished, done and reliable. I mean to say I have access to a paid AI model that did it first try in 5 minutes. I was never going to learn enough about CPLD programming to do this myself, so I threw in the towel.

If you don't like AI, you can use the older firmware versions that work fine with the exception that sometimes programming the FRAM over FlashGBX can fail on some carts.

I've uploaded the source code and programming files for the Altera parts. I intend to support the Atmel parts soon enough when I design and build a decent connection method to program them. I have previously
been using the wrong Atmel part. I had a 3.3v variant and not the required 5v version. I will do testing with the part running at 3.3v and also get the correct 5v version.

From what I gather, some issues with the original code are as follows:

- Bank registers are updated whenever WR is low. That builds a level-sensitive latch, not a flip-flop. While WR is low the latch is transparent, so any noise on D0–D6 or A12–A15 during the write goes straight into romBank, ramBank or ramEnabled. A CPLD has no dedicated latches, so it builds them from logic that feeds back on itself. That's race-prone and depends on timing. Later version make it worse by making register explicit combinational loops.

- Before, highAddress only updated while RD or WR was active, so it changed after the strobe and held stale values between cycles. ROM and RAM banking also shared that one latch. The new code works out the flash and FRAM address lines purely from the current address and the bank registers. They're already valid before the console strobes, and there's no stored state to go stale.

- FRAM reads are destructive: every /CE falling edge reads a row and writes it back. A short glitch on /CE can start a cycle and cut it off part-way, corrupting saves. Before, ramCE came out of the same latch logic. The new ram_cs_n is one AND term gated by /CS. Address bits settle before /CS falls, so skew between them can't make a pulse.

- There's no supervisor chip on the FRAM board, and CPLD registers power up cleared. That means romBank is 0, not the intended 1, unless reset actually pulsed. The new code stores bit 0 inverted, so all-zeros already means bank 1.

## Firmware Versions

| Version | Status | Notes |
| ------- | ------ | ----- |
| V1.0.0  | Initial | Original code from Alex's blog |
| V1.0.1  | Fix | Removed internal FRAM chip select logic to lower cartridge power consumption 1 to 3% |
| V2.0.0  | Fix | Changed project compiler settings to lower cartridge power consumption 36 to 41% |
| V3.0.0  | Old | AI helper to teach me and structure code better. Use of macro cells more efficient. Logic split into smaller sections. More reliable, cleaner code, better output waveforms (I need to confirm that). |
| V4.0.0  | Current | AI completely rewrote it from scratch, fixed all issues and I learned a little about using a CPLD. |
| V4.1.0  | Current | MBC1 compatibility has been added back in at the cost of MBC5 compatibility. Stick to V4.0.0 for best MBC5 compatibility. |

## 🩷 Links

🔧 Driver Install: https://www.terasic.com.tw/wiki/Intel_USB_Blaster_Driver_Installation_Instructions <br>
⬇️ Driver Download: https://github.com/sudhamshu091/USB-Blaster-Driver-for-DE10-lite <br>
🖨️ Game gear Adaptor: https://www.thingiverse.com/thing:5830799 <br>
⏬ Alt Link Quartus: https://archive.org/details/quartus-iiprogrammer-and-signal-tap-ii-13.1.0.162.7z <br>
🛍️ Inside Gadgets Shop: https://shop.insidegadgets.com <br>
📎 Inside Gadgets GitHub: https://github.com/insidegadgets <br>
📷 Inside Gadgets Insta: https://www.instagram.com/inside.gadgets <br>
🖇️ Bytendo Mods GitHub: https://github.com/bytendomods <br>
🐭 Bucket Mouse: https://github.com/Bucket-Mouse <br>
🛒 Natalie Shop: https://nataliethenerd.com/ <br>
🤓 Natalie GitHub: https://github.com/natalie-lang/natalie <br>

Thanks to Xukkorz, Drew, Jamo, Alex, Deceptive Thinker, Natalie the Nerd & anyone else who I may have forgotten.

## License

This work is licensed under a Creative Commons Attribution-ShareAlike 4.0 International License. You are able to copy and redistribute the material in any medium or format, as well as remix, transform, or build upon the material for any purpose (even commercial) - but you must give appropriate credit, provide a link to the license, and indicate if any changes were made.
