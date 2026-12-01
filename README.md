# Baremetal ESP32S3 template for the WaveShare N8R8 board

This repo just contains a mostly self-contained setup for building and flashing a baremetal application for the ESP32-S3, specifically targeting the WaveShare board (i.e., for specific GPIO examples). It takes the place of the second-stage bootloader. Most of the ESP-IDF SDK is overkill for baremetal work, so only a small subset of the headers are copied over, verified via the examples.

It includes prebuilt toolchains from https://github.com/espressif/crosstool-NG/releases. If your host is missing, you can build it yourself and drop it in sdk/toolchains/

This does still rely on esptools for flashing and device setup. Make sure to verify the backup/restore feature before doing anything.

Note the setup simply zeroes out bss and then disables the Timer Group 0 watchdog and RTC watchdogs, and then expects the application to just feed the super watchdog when needed.

## Prerequisites

```
python3 -m pip install -r requirements.txt
```

## Examples

### Hello World (UART)

```
make flash PORT=/dev/ttyS5 TARGET=hello_world
```

## Device Notes

Tested target is `ESP32-S3-DEV-KIT-NXRX` (specifically, testing N8R8). 

[Reference](https://docs.waveshare.com/ESP32-S3-DEV-KIT-N8R8).

### Read UART out

Check UART out via TeraTerm or screen at 115200 baud (`sudo screen /dev/ttyS6 115200`)

### Download Mode

Hold BOOT, hit RESET, release BOOT

### Backup & Restore

Move to download mode 

Create backup
```
python3 -m esptool --chip esp32s3 --port <Port, e.g. COM5 on windows or /dev/ttyS5 on linux> read-flash 0 ALL esp32s3-backup.bin
```

Restore
```
python3 -m esptool --chip esp32s3 --port <Port, e.g. COM5 on windows or /dev/ttyS5 on linux> write-flash 0 esp32s3-backup.bin
```

