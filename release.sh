#!/bin/bash

cargo build --release

espflash flash ./target/xtensa-esp32s3-none-elf/release/app --monitor -s 16mb
espflash flash ./target/xtensa-esp32s3-none-elf/debug/app --monitor -s 16mb


probe-rs attach --chip esp32s3 ./target/xtensa-esp32s3-none-elf/debug/app


cat /dev/ttyACM0