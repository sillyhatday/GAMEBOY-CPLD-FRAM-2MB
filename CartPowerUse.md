## 🔌 Cartridge Power:

>[!NOTE]
>I cut the 5V plane coming from the 5v cart pin and bridged it with a 2.2Ω shunt resistor. Voltage was then measured across the resistor to determine current used.
>These are screen captures from an emulator to show the game locations used for testing more clearly than photographs of the Gameboy screen:

![First 4 caps](https://github.com/sillyhatday/GAMEBOY-MBC5-CPLD-2MB/assets/65309612/6d922528-0f3c-4c97-99e5-d01528b2b422)
![2nd 4 caps](https://github.com/sillyhatday/GAMEBOY-MBC5-CPLD-2MB/assets/65309612/b1a7457f-cfad-41b0-9095-e542acc54dcc)
![Stats](https://github.com/sillyhatday/GAMEBOY-MBC5-CPLD-2MB/assets/65309612/23b83c93-8640-450c-a5b1-dcf386569fcc)

## Altera EPM3064A:

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| Pokemon Shin Red     | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| Intro Animation      | 30.9    | 31      | 17      | 26.4    | 28.7    | ----    |
| Title Screen Low     | 30.3    | 30.2    | 17.6    | ----    | 16.3    | ----    |
| Title Screen High    | 35.8    | 35.7    | 23.9    | 30.9    | 20.4    | ----    |
| Overworld A          | 32.7    | 33.1    | 21.3    | 28.4    | 29.4    | ----    |
| Overworld B          | 30.2    | 30.5    | 18.9    | 26.1    | 25.5    | ----    |
| Overworld Talking    | 38.7    | 38.9    | 27.6    | 33.6    | 18.4    | ----    |
| Pokemon Centre Nurse | 38.6    | 38.7    | 27.4    | 33.6    | 18.4    | ----    |
| Battle Scene         | 34.8    | 34.8    | 23.3    | 30.3    | 14.7    | ----    |
| Pause Menu           | 38.5    | 38.5    | 26.7    | 33.2    | 18.0    | ----    |
| Pokemon Stats        | 38.7    | 38.7    | 27.1    | 33.5    | 18.4    | ----    |
| Average              | 34.9    | 35.0    | 23.1    | 30.7    | 20.8    | ----    |

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| MBC5 Power Test v1.0 | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| **Speed 1x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 9.4     | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 9.4     | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 19.6    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 19.7    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 20.4    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 18.0    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 19.1    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 18.5    | ----    |
| Average              | ----    | ----    | ----    | ----    | 16.8    | ----    |
| **Speed 2x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 9.4     | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 9.4     | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 24.1    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 24.2    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 25.4    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 21.6    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 23.6    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 22.3    | ----    |
| Average              | ----    | ----    | ----    | ----    | 20.0    | ----    |


## Altera EPM3032A:

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| Pokemon Shin Red     | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| Intro Animation      | 26.4    | 25.8    | 15.9    | 17.2    | 14.8    | ----    |
| Title Screen Low     | 25.9    | 25.1    | 15.6    | ----    | 14.4    | ----    |
| Title Screen High    | 31.8    | 30.1    | 20.9    | 23.9    | 21.2    | ----    |
| Overworld A          | 29.0    | 28.1    | 18.5    | 20.2    | 18.0    | ----    |
| Overworld B          | 26.5    | 25.6    | 16.4    | 17.8    | 15.8    | ----    |
| Overworld Talking    | 34.9    | 34.1    | 24.5    | 26.2    | 23.9    | ----    |
| Pokemon Centre Nurse | 34.9    | 34.1    | 24.3    | 26.2    | 23.9    | ----    |
| Battle Scene         | 31.2    | 30.3    | 20.9    | 22.7    | 20.2    | ----    |
| Pause Menu           | 34.7    | 33.8    | 24.0    | 25.9    | 23.6    | ----    |
| Pokemon Stats        | 35.0    | 34.1    | 24.2    | 26.4    | 23.9    | ----    |
| Average              | 31.0    | 30.1    | 20.5    | 22.9    | 20.0    | ----    |

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| MBC5 Power Test v1.0 | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| **Speed 1x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 13.5    | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 13.7    | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 23.4    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 23.4    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 24.0    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 18.2    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 21.1    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 21.4    | ----    |
| Average              | ----    | ----    | ----    | ----    | 19.8    | ----    |
| **Speed 2x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 13.4    | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 13.8    | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 27.9    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 27.9    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 28.7    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 21.3    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 25.3    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 25.2    | ----    |
| Average              | ----    | ----    | ----    | ----    | 22.9    | ----    |

## Altera EPM7032S:

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| Pokemon Shin Red     | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| Intro Animation      | ----    | 34.6    | 21.8    | 20.2    | 19.4    | ----    |
| Title Screen Low     | ----    | 34.2    | 21.6    | ----    | 19.0    | ----    |
| Title Screen High    | ----    | 51.0    | 46.4    | 27.8    | 26.1    | ----    |
| Overworld A          | ----    | 37.1    | 24.9    | 23.7    | 22.7    | ----    |
| Overworld B          | ----    | 34.7    | 22.7    | 21.2    | 20.4    | ----    |
| Overworld Talking    | ----    | 52.9    | 41.3    | 30.2    | 28.9    | ----    |
| Pokemon Centre Nurse | ----    | 53.0    | 41.3    | 29.7    | 28.9    | ----    |
| Battle Scene         | ----    | 39.7    | 27.9    | 26.3    | 25.3    | ----    |
| Pause Menu           | ----    | 42.9    | 30.9    | 29.7    | 28.5    | ----    |
| Pokemon Stats        | ----    | 43.0    | 30.9    | 30.1    | 28.8    | ----    |
| Average              | ----    | 42.3    | 31.0    | 26.5    | 24.8    | ----    |

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| MBC5 Power Test v1.0 | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| **Speed 1x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 18.0    | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 18.2    | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 28.0    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 28.3    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 29.1    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 24.5    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 26.9    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 26.8    | ----    |
| Average              | ----    | ----    | ----    | ----    | 25.0    | ----    |
| **Speed 2x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 18.0    | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 18.4    | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 32.4    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 32.9    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 34.0    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 27.3    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 31.0    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 30.3    | ----    |
| Average              | ----    | ----    | ----    | ----    | 28.0    | ----    |

## Atmel ATF1502ASV (CORE @ 5V WRONG):

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| Pokemon Shin Red     | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| Intro Animation      | ----    | ----    | 36.8    | 40.0    | ----    | ----    |
| Title Screen Low     | ----    | ----    | 36.6    | ----    | ----    | ----    |
| Title Screen High    | ----    | ----    | 55.9    | 47.7    | ----    | ----    |
| Overworld A          | ----    | ----    | 39.8    | ----    | ----    | ----    |
| Overworld B          | ----    | ----    | 37.6    | ----    | ----    | ----    |
| Overworld Talking    | ----    | ----    | 55.9    | ----    | ----    | ----    |
| Pokemon Centre Nurse | ----    | ----    | 56.0    | ----    | ----    | ----    |
| Battle Scene         | ----    | ----    | 42.7    | ----    | ----    | ----    |
| Pause Menu           | ----    | ----    | 45.5    | 47.9    | ----    | ----    |
| Pokemon Stats        | ----    | ----    | 46.3    | 48.1    | ----    | ----    |
| Average              | ----    | ----    | 46.0*   | 45.9**  | ----    | ----    |

>[!NOTE]
>**V3.0 Buggy and strange flashing behaviour* <br>
>***V3.0 RAM refuses to flash properly under sustained writes* <br>

## Atmel ATF1502ASV (CORE @ 3.3V):

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| Pokemon Shin Red     | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| Intro Animation      | ----    | ----    | ----    | ----    | 10.7    | ----    |
| Title Screen Low     | ----    | ----    | ----    | ----    | 10.3    | ----    |
| Title Screen High    | ----    | ----    | ----    | ----    | 17.3    | ----    |
| Overworld A          | ----    | ----    | ----    | ----    | 14.1    | ----    |
| Overworld B          | ----    | ----    | ----    | ----    | 11.8    | ----    |
| Overworld Talking    | ----    | ----    | ----    | ----    | 20.0    | ----    |
| Pokemon Centre Nurse | ----    | ----    | ----    | ----    | 20.0    | ----    |
| Battle Scene         | ----    | ----    | ----    | ----    | 16.5    | ----    |
| Pause Menu           | ----    | ----    | ----    | ----    | 19.7    | ----    |
| Pokemon Stats        | ----    | ----    | ----    | ----    | 20.0    | ----    |
| Average              | ----    | ----    | ----    | ----    | 16.0    | ----    |

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| MBC5 Power Test v1.0 | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| **Speed 1x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 0.064   | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 0.064   | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 21.0    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 20.9    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 17.8    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 19.2    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 19.6    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 16.8    | ----    |
| Average              | ----    | ----    | ----    | ----    | 14.4    | ----    |
| **Speed 2x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | 0.064   | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | 0.064   | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | 23.6    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | 24.0    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | 21.2    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | 21.7    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | 22.7    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | 19.6    | ----    |
| Average              | ----    | ----    | ----    | ----    | 16.6    | ----    |

## Atmel ATF1502AS:

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| Pokemon Shin Red     | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| Intro Animation      | ----    | ----    | ----    | ----    | ----    | ----    |
| Title Screen Low     | ----    | ----    | ----    | ----    | ----    | ----    |
| Title Screen High    | ----    | ----    | ----    | ----    | ----    | ----    |
| Overworld A          | ----    | ----    | ----    | ----    | ----    | ----    |
| Overworld B          | ----    | ----    | ----    | ----    | ----    | ----    |
| Overworld Talking    | ----    | ----    | ----    | ----    | ----    | ----    |
| Pokemon Centre Nurse | ----    | ----    | ----    | ----    | ----    | ----    |
| Battle Scene         | ----    | ----    | ----    | ----    | ----    | ----    |
| Pause Menu           | ----    | ----    | ----    | ----    | ----    | ----    |
| Pokemon Stats        | ----    | ----    | ----    | ----    | ----    | ----    |
| Average              | ----    | ----    | ----    | ----    | ----    | ----    |

| CPLD Firmware Version | V1.0.0  | V1.1.0  | V2.0.0  | V3.0.0  | V4.0.0  | V4.1.0  |
| -------------------- | ------- | ------- | ------- | ------- | ------- | ------- |
| MBC5 Power Test v1.0 | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA | Cart mA |
| **Speed 1x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | ----    | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | ----    | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | ----    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | ----    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | ----    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | ----    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | ----    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | ----    | ----    |
| Average              | ----    | ----    | ----    | ----    | ----    | ----    |
| **Speed 2x**         |         |         |         |         |         |         |
| 1 Idle (HALT)        | ----    | ----    | ----    | ----    | ----    | ----    |
| 2 WRAM loop          | ----    | ----    | ----    | ----    | ----    | ----    |
| 3 ROM bank 0         | ----    | ----    | ----    | ----    | ----    | ----    |
| 4 Bank outputs       | ----    | ----    | ----    | ----    | ----    | ----    |
| 5 Bank writes        | ----    | ----    | ----    | ----    | ----    | ----    |
| 6 RAM reads          | ----    | ----    | ----    | ----    | ----    | ----    |
| 7 ROM/RAM mix        | ----    | ----    | ----    | ----    | ----    | ----    |
| 8 RAM enable         | ----    | ----    | ----    | ----    | ----    | ----    |
| Average              | ----    | ----    | ----    | ----    | ----    | ----    |

## Summary

Firmware has made the biggest difference. Every chip uses less power on V4.0.0 than on V1, by about a third on the MAX3000 parts and over 40% on the 7032S (42.3 to 24.8mA in Pokemon). V3.0.0 was a step backwards for the MAX3000 chips, but V4.0.0 brought them back to their lowest figures. The old ***long*** obsolete MAX7000 improved on every release.

The big surprise is the Atmel ATF1502ASV. My first results had its core wrongly running at 5V, and it looked awful. With the core at 3.3V as it should be, it is now the lowest of the lot: 16.0mA average in Pokemon, 14.4mA average on the power test at 1x, and only 0.064mA when the bus is idle, thanks to its automatic power-down. The Altera chips idle at 9-18mA. For comparison, a stock DMG running a stock Pokemon Blue cart uses between 44 - 60mA for the entire console.

The 3064A beats the 3032A on the power test (16.8 vs 19.8mA at 1x) and idles about 4mA lower, even though it is the bigger chip. MAX3000 power depends on how much of the chip the design uses, not on its size, and the same firmware fits differently on each part. The fitter likely was able to use more of the chip space on the larger one to make it more efficient. Where as the smaller chip, there may be a lot of shared elements or less efficient routing due to chip size limits.

| CPLD (V4.0.0) | Pokemon avg | Power test 1x avg | Power test 2x avg | Idle |
| ------------- | ----------- | ----------------- | ----------------- | ---- |
| ATF1502ASV (3.3V core) | 16.0 | 14.4 | 16.6 | 0.064 |
| EPM3064A      | 20.8 *      | 16.8              | 20.0              | 9.4  |
| EPM3032A      | 20.0        | 19.8              | 22.9              | 13.5 |
| EPM7032S      | 24.8        | 25.0              | 28.0              | 18.0 |

>[!NOTE]
>\* The 3064A Pokemon V4.0.0 readings are being re-measured due to being sus.

On power alone the ATF1502ASV is the winner, and it is the only one still readily available. It is still the most expensive and harder to program.
The best all-rounder is the 3032A: low power and the cheapest to buy. The 3064A is close behind and slightly better on the power test. The 7032S uses the most power at V4.0.0, but it is an older 5V part so it is to be expected. It's not to be overlooked as it works well. It is the harder to find part though, so this shouldn't be prime pickings.

I'd rank them in this order (based on the ones I have tried):

| Rank | CPLD | Pros | Cons |
| ---- | ---- | ---- | ---- |
| 1. | 3032A | Easy to program, low power, cheap to buy | Second hand salvage only, needs 3.3v regulator, old |
| 2. | 3064A | Easy to program, low power, cheap to buy | Second hand salvage only, needs 3.3v regulator, old |
| 3. | 1502ASV | Lowest power, available new everywhere | Expensive, harder to program, needs 3.3v regulator |
| 4. | 7032S | Easy to program, runs on 5v | Second hand salvage only, mid level expensive, hard to find, really old, power hungry |
