# SPDX-License-Identifier: MIT
export DESIGN_NAME = blink
export PLATFORM = sky130hd
BLIT_FLOW_DIR := $(dir $(abspath $(DESIGN_CONFIG)))
export VERILOG_FILES = $(BLIT_FLOW_DIR)/../blink/blink.v
export SDC_FILE = $(BLIT_FLOW_DIR)/clock.sdc
export DIE_AREA = 0 0 140 140
export CORE_AREA = 10 10 130 130
export PLACE_DENSITY = 0.38
export TNS_END_PERCENT = 100
