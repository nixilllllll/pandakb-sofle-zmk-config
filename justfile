root := justfile_directory()

default:
    @just --list

# Initialize West workspace
init:
    west init -l config
    west update
    west zephyr-export

# Update dependencies
update:
    west update

# Build left half
build-left:
    west build -s zmk/app -d build/left -b nice_nano_v2 -- -DSHIELD=Sofle_L -DZMK_CONFIG="{{root}}/config" -DZMK_EXTRA_MODULES="{{root}}"

# Build right half
build-right:
    west build -s zmk/app -d build/right -b nice_nano_v2 -- -DSHIELD=Sofle_R -DZMK_CONFIG="{{root}}/config" -DZMK_EXTRA_MODULES="{{root}}"

# Build left half with USB logging
debug-left:
    west build -s zmk/app -d build/debug-left -b nice_nano_v2 -S zmk-usb-logging -- -DSHIELD=Sofle_L -DZMK_CONFIG="{{root}}/config" -DZMK_EXTRA_MODULES="{{root}}"

# Build both halves
build: build-left build-right

# Flash left half
flash-left mount="/mnt/sofle":
    sudo cp build/left/zephyr/zmk.uf2 "{{mount}}/"
    sync

# Flash right half
flash-right mount="/mnt/sofle":
    sudo cp build/right/zephyr/zmk.uf2 "{{mount}}/"
    sync

# Flash debug firmware
flash-debug mount="/mnt/sofle":
    sudo cp build/debug-left/zephyr/zmk.uf2 "{{mount}}/"
    sync

# Monitor USB logs
logs device="/dev/ttyACM0":
    sudo tio "{{device}}"

# Remove build cache
clean:
    rm -rf build/
