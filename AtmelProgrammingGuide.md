## Programming Atmel parts (DRAFT)

The Atmel parts take more work to get running than the Altera ones, so I'll document it as best I can.

Quartus Programmer can't program Atmel parts. Instead I use `OpenOCD`, a command-line program. It is powerful but far from user friendly, with a lot of options to set. To keep things simple, you put the options needed into a small config file, `prog.cfg`, which is set out below.

>[!IMPORTANT]
>Check which part you have. The **ATF1502ASV** is the 3.3V part (JTAG ID `0x0151203F`) and the **ATF1502AS** is the 5V part (JTAG ID `0x0150203F`). They need different SVF files. I had been using the ATF1502ASV without realising, and edited the ID in the SVF file by hand to make it match. With the right part and its matching SVF file, that isn't needed.

### Hardware

As with the Altera parts, you need some hardware to do the programming. I use a generic FT232H clone from AliExpress, which cost about £3. This is my programmer as it stands:

<img width="800" height="451" alt="atmelflasher" src="https://github.com/user-attachments/assets/94e23af1-7819-4b64-9935-ec1b92f0634e" />

The chips can be programmed in circuit, using the same JTAG adaptor as the Altera parts. Insert the cart into the adaptor upside down using the shim, exactly as in the Altera guide, and power the adaptor as usual.

For now, the FT232H connects to the JTAG breakout points on the adaptor with Dupont jumper wires. Every FT232H clone labels these pins the same way, whatever its board layout, so this works with any of them:

| FT232H | Adaptor breakout point |
| ------ | ---------------------- |
| AD0    | TCK |
| AD1    | TDI |
| AD2    | TDO |
| AD3    | TMS |
| GND    | GND |

>[!WARNING]
>GND must be connected, so the FT232H and the cart share a common ground. Don't connect the FT232H's 5V or 3.3V pins to the adaptor, though. The adaptor powers the cart, and the FT232H only drives the four JTAG signals. Its inputs are 5V tolerant, so this works with both the 5V ATF1502AS and the 3.3V ATF1502ASV.

Keep the jumper wires short, under about 15cm.

<!-- TODO: photo of the FT232H wired to the adaptor breakout points -->

>[!NOTE]
>**Planned:** a small adaptor PCB that the FT232H plugs into, with a 10-pin header on it. The Altera ribbon cable then connects it straight to the adaptor's 10-pin JTAG header, with no jumper wires and no cutting the cable.

### Software

>[!TIP]
>I suggest using Windows rather than Linux. On Linux I had trouble talking to the FT232H because something else was holding the device. I think it was `brltty`, which grabs some USB serial adapters, but I gave up solving it. Removing `brltty` may fix it if you want to try.

1. Download OpenOCD.
2. Put it in a short folder path such as `C:\openocd`, which makes the command line easier.
3. Open the `bin` folder inside it, and copy in the SVF file for your CPLD.
4. Make `prog.cfg` in the same `bin` folder, as below.

### Choosing the firmware file

The SVF files are named after the chip, the mapper type, the board and the version:

```
GB_CPLD_1502ASV_MBC5_2MB_SRAM_V4.0.svf
        |       |        |    |
        chip    mapper   board version
```

- **Chip:** `1502AS`, `1502ASV`, `1504AS` or `1504ASV`. It must match the part on your board exactly.
- **Mapper:** `MBC5` (V4.0) is a straight MBC5. `MBC_HYBRID` (V4.1) also runs MBC1 games.
- **Board:** `SRAM` or `FRAM`, matching the save chip on your cart.

The `JED` folders hold the same firmware in JEDEC format. OpenOCD doesn't need them.

### Making prog.cfg

Open Notepad, paste in the text below and save it in the `bin` folder as `prog.cfg`. In the Save dialog, set "Save as type" to "All files", otherwise Notepad saves it as `prog.cfg.txt` and OpenOCD won't find it.

```
transport select jtag
adapter speed 100
jtag newtap cpld tap -irlen 10 -expected-id 0x0151203f
init
svf -tap cpld.tap -progress GB_CPLD_1502ASV_MBC5_2MB_SRAM_V4.0.svf
shutdown
```

Change two lines to match your chip and firmware:

- **`-expected-id`** is the JTAG ID of your chip, from the table below. OpenOCD checks it before programming, so it stops if the wrong chip is connected.
- **The `svf` line** is the name of the SVF file you copied into the `bin` folder.

| Chip | Voltage | `-expected-id` |
| ---- | ------- | -------------- |
| ATF1502AS  | 5V   | `0x0150203f` |
| ATF1502ASV | 3.3V | `0x0151203f` |
| ATF1504AS  | 5V   | `0x0150403f` |
| ATF1504ASV | 3.3V | `0x0151403f` |

Leave the other lines as they are:

- **`-irlen 10`** is the chip's real instruction length, which the SVF files use. The `irlen 3` in the scan's warning below is only OpenOCD's guess.
- **`adapter speed 100`** is 100 kHz, gentle enough for most FT232H clones. If you get errors, lower it, down to `5` if needed. It just takes longer.

### Check OpenOCD can see the CPLD

Insert the cart into the powered adaptor, wire the FT232H to the breakout points as above, and plug the FT232H into the PC.

Open a command prompt in the `bin` folder and run:

```
openocd -f interface/ftdi/um232h.cfg -c "transport select jtag" -c "adapter speed 5" -c "init" -c "scan_chain"
```

You should see something like this:

```
xPack Open On-Chip Debugger 0.12.0+dev-02228-ge5888bda3-dirty (2025-10-04-22:44)
Licensed under GNU GPL v2
For bug reports, read
        http://openocd.org/doc/doxygen/bugs.html
adapter speed: 5 kHz
Info : clock speed 5 kHz
Warn : There are no enabled taps.  AUTO PROBING MIGHT NOT WORK!!
Info : JTAG tap: auto0.tap tap/device found: 0x0151203f (mfg: 0x01f (Atmel), part: 0x1512, ver: 0x0)
Warn : AUTO auto0.tap - use "jtag newtap auto0 tap -irlen 3 -expected-id 0x0151203f"
Warn : gdb services need one or more targets defined
   TapName             Enabled  IdCode     Expected   IrLen IrCap IrMask
-- ------------------- -------- ---------- ---------- ----- ----- ------
 0 auto0.tap              Y     0x0151203f 0x00000000     3 0x01  0x03
Info : Listening on port 6666 for tcl connections
Info : Listening on port 4444 for telnet connections
```

The line to look for is `tap/device found`. Here it shows the ID code `0x0151203F`, an ATF1502ASV. The warnings are normal.

If no device is found, install the driver below and run the scan again.

>[!NOTE]
>**Installing the driver:** download Zadig from https://zadig.akeo.ie/. In the Options menu, choose List All Devices. Select your FT232H device, choose `libusbK` as the driver and install it. It can take a while. A reboot shouldn't be needed, but try one if the scan still fails.

### Program the CPLD

Once the scan finds the CPLD, run:

```
openocd -f interface/ftdi/um232h.cfg -f prog.cfg
```

If it's working, a progress counter runs up as the SVF file is sent. It's set to program slowly, because the FT232H clones vary a lot in how well they cope with higher speeds.

It has worked when the counter reaches the end and OpenOCD shuts down with no `TDO mismatch` errors. The SVF file reads back what it programs, so a bad write shows up as a mismatch. When it finishes, the CPLD is programmed. Put the cart in a GBxCart and flash whatever game you want to play.

>[!TIP]
>If you get an ID mismatch error, the chip doesn't match the ID in `prog.cfg` or the SVF file. Check the part number printed on the chip, then use the matching `-expected-id` and SVF file. An ATF1502AS and an ATF1502ASV need different files.
