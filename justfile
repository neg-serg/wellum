# Build and flash the keymap; MODE is flash (default) or build.
wellum mode="flash":
    ./wellum.sh {{mode}}

# Compile without touching the bootloader.
wellum-build:
    ./wellum.sh build

# AVR Pro Micro/Elite-C target; WELLUM_BOOTLOADER=dfu for an Elite-C.
wellum-avr:
    WELLUM_CONVERT= ./wellum.sh flash
