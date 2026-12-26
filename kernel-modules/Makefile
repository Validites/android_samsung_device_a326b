# SPDX-License-Identifier: Apache-2.0
# Invoked with -C by vendor/lineage/build/tasks/kernel.mk. These are already
# stripped Samsung modules, not sources for Kbuild's external module rules.
stock_dir := $(abspath ../../../../vendor/samsung/a32x/proprietary/vendor/lib/modules)
modules := $(addprefix $(stock_dir)/,$(shell cat modules.load))
release := $(strip $(shell cat $(O)/include/config/kernel.release))

.PHONY: all modules modules_install
all modules: $(modules)
	@test "$(release)" = 4.14.186-27095505 || { echo "Unexpected kernel release: $(release)" >&2; exit 1; }

modules_install: modules
	@test -n "$(INSTALL_MOD_PATH)"
	mkdir -p $(INSTALL_MOD_PATH)/lib/modules/$(release)/extra
	cp $(modules) $(INSTALL_MOD_PATH)/lib/modules/$(release)/extra/
