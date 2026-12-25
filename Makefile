# GKrellM headers declare callbacks as func(), in C23 that means no arguments
CFLAGS += -std=gnu17 -O2 -fpic -Wall `pkg-config gkrellm --cflags`

# maximum cpus supported by your kernel
#MAX_CPUS := $(shell cat /sys/devices/system/cpu/kernel_max)

# force a specific number of cpus
#MAX_CPUS := 4

# defaults to current CPU count
MAX_CPUS := $(shell nproc)

# the GTK 3 version of GKrellM uses ~/.gkrellm3, the GTK 2 version ~/.gkrellm2
GKRELLM_DIR := $(if $(findstring gtk+-3.0,$(shell pkg-config gkrellm --print-requires)),gkrellm3,gkrellm2)


all: gkfreq.so

gkfreq.o: gkfreq.c
	$(CC) $(CFLAGS) -DGKFREQ_MAX_CPUS=$(MAX_CPUS) -c gkfreq.c

gkfreq.so: gkfreq.o
	$(CC) -shared -ogkfreq.so gkfreq.o

install:
	install -d ~/.$(GKRELLM_DIR)/plugins
	install -m755 gkfreq.so ~/.$(GKRELLM_DIR)/plugins/

clean:
	rm -rf *.o *.so

# start gkrellm in plugin-test mode
# (of course gkrellm has to be in PATH)
test: gkfreq.so
	`which gkrellm` -p gkfreq.so

.PHONY: install clean
