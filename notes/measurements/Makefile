# SPDX-License-Identifier: MIT
# Invoke from the repository root with make -f notes/measurements/Makefile
experiments := $(sort $(patsubst %/main.c,%,$(wildcard notes/measurements/programs/*/main.c)))
.PHONY: all
all:
	$(MAKE) -C software ARCH=rv32im_zicsr BUILD=../build/experiments \
		PROGRAM_DIRS="$(addprefix ../,$(experiments))" all
