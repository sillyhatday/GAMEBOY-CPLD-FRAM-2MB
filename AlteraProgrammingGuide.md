# Programming Guide

>[!IMPORTANT]
>This is a rough guide and you are expected to know how to use a Windows PC, solder SMD parts, hold a pencil, etc.

### USB Blaster

Altera parts are programmed with a USB Blaster.

>[!TIP]
>I prefer the larger USB Blaster shown below over the smaller one. I'm not sure if the small one is less reliable or if it's just me being stupid. Either way, up to you.

| Smol | Big |
| :--: | :-: |
| <img width="380" alt="USB Blaster small" src="https://github.com/sillyhatday/GAMEBOY-MBC5-CPLD-2MB/assets/65309612/c1cf440a-68b1-4ccf-bb4e-ad689d0300b6" /> | <img width="380" alt="USB Blaster big" src="https://github.com/sillyhatday/GAMEBOY-MBC5-CPLD-2MB/assets/65309612/7360df56-3824-4cea-9fbe-50ed7c374452" /> |

Install the USB Blaster drivers through Device Manager. I used drivers from a GitHub repo. The links below have the details and the drivers.

>[!NOTE]
>Driver installation: https://www.terasic.com.tw/wiki/Intel_USB_Blaster_Driver_Installation_Instructions <br>
>Driver download: https://github.com/sudhamshu091/USB-Blaster-Driver-for-DE10-lite

### Software

Download the Quartus II Programmer, or source it yourself if you prefer. I have uploaded it here:

https://archive.org/details/quartus-iiprogrammer-and-signal-tap-ii-13.1.0.162.7z

The install is simple: just click through and wait.

### Connecting the cart

>[!TIP]
>Make sure you have good solder joints and that any flux is thoroughly cleaned off the IC pins. The JTAG interface seems sensitive, and leftover flux has caused me problems programming.

Insert your assembled cart into the JTAG adaptor upside down, using the 3D printed shim. The back of the cart, with the 6 cart edge pins, goes into the adaptor. Make sure the adaptor is powered.

>[!TIP]
>If you don't have a 3D printer, you can make a shim by cutting around 15mm off the bottom of the back half of a cartridge shell.

### Programming

Launch the Quartus II Programmer you just installed.

<img width="600" alt="quartus main page" src="https://github.com/user-attachments/assets/6f8d38b6-c2e8-4eff-95ae-e2b0d749143c" />

Make sure the USB Blaster is detected and selected. If it isn't, click "Hardware Setup…" and choose it.

<img width="450" alt="quartus blaster select" src="https://github.com/user-attachments/assets/53464c17-f83c-415b-a870-80b15d8d1181" />

>[!NOTE]
>If the USB Blaster isn't listed in Hardware Setup, check the driver installed properly. In Device Manager it should show up as "USB-Blaster" with no warning icon. If it doesn't, reinstall the driver using the links above, then unplug the USB Blaster and plug it back in.

Then select the POF file for the CPLD you are using: 3064A, 3032A, 7032S or 7064S.

<img width="600" alt="quartus blaster selected" src="https://github.com/user-attachments/assets/618e5194-9fab-4e0c-a0ec-215f631cf2cd" />

Tick "Program/Configure" and "Verify", then click Start. It takes about 2 seconds. Programming erases the chip first and Verify reads it back afterwards, so this is all that's needed.

<img width="450" alt="quartus prog" src="https://github.com/user-attachments/assets/8556105b-b63e-4843-806a-e837706ebddb" />

>[!NOTE]
>**Optional: Erase and Blank-Check.** You don't need to erase a chip or blank-check it before programming. I sometimes do it on new or used CPLDs to prove the JTAG connection works before involving the programming file, which rules out a wrong or corrupt POF file if something fails.
>
>Tick "Erase" and click Start. If JTAG is connected properly, it erases quickly. Then tick "Blank-Check" and click Start to confirm the erase worked.
>
><img width="450" alt="quartus erase" src="https://github.com/user-attachments/assets/1080eeca-6c97-476c-867b-e9a0b839f693" />
>
><img width="450" alt="quartus blank check" src="https://github.com/user-attachments/assets/4b3f7c62-906b-42f5-b992-2b4b7a8f6f65" />

>[!TIP]
>If you have any trouble: check the JTAG connections, make sure the adaptor is powered, reflow the CPLD, clean off flux residue, and check the right POF file is selected and isn't corrupt.
>
>A CPLD from a previous life may already be programmed with JTAG disabled. That needs a professional programmer to recover, and if that isn't the cause, the chip may be damaged.

The mapper is now programmed. You can put the programming kit away for good, unless you want to keep up with firmware updates or program more carts.

Now move over to your GBxCart software and test it out.

>[!NOTE]
>Problems in GBxCart are more likely to be flash chip soldering, or hidden solder bridges between CPLD pins, than the CPLD program. Problems saving games are usually down to the SRAM chip's soldering, a flat or poorly connected battery, or the battery switch-over parts.
