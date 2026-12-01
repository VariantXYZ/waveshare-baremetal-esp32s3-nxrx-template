export LC_CTYPE=C

PROJECT_NAME	:= template
BASE_DIR		:= .
PYTHON			:= python3
DEFAULT_TARGET 	:= hello_world

BUILD_TYPE 		:= Debug
BUILD_PLATFORM	:= esp32s3
BUILD_VARIANT	:= n8r8
BUILD_TARGET 	:= xtensa-$(BUILD_PLATFORM)-elf
FLASH_ARGS		:= --chip $(BUILD_PLATFORM) --baud 460800
IMAGE_ARGS		:= --flash-mode dio --flash-freq 40m --flash-size 8MB

CXX_SOURCE_TYPE := .cpp
CXX_HEADER_TYPE := .hpp
ASM_SOURCE_TYPE := .S
INT_TYPE := .o
LIB_TYPE := .a
EXE_TYPE := .elf
IMG_TYPE := .bin

ifeq ($(OS),Windows_NT)
	HOST_OS_TARGET := w64-mingw32
	ifeq ($(PROCESSOR_ARCHITEW6432),AMD64)
		HOST_ARCH_TARGET := x86_64
	else
		ifeq ($(PROCESSOR_ARCHITECTURE),AMD64)
			HOST_OS_TARGET := x86_64
		endif
		ifeq ($(PROCESSOR_ARCHITECTURE),x86)
			HOST_OS_TARGET := i686
		endif
	endif
else
	UNAME_S := $(shell uname -s)
	ifeq ($(UNAME_S),Linux)
		HOST_OS_TARGET := linux-gnu
	endif
	ifeq ($(UNAME_S),Darwin)
		HOST_OS_TARGET := apple-darwin
	endif
	UNAME_P := $(shell uname -p)
	ifeq ($(UNAME_P),x86_64)
		HOST_ARCH_TARGET := x86_64
	endif
	ifneq ($(filter %86,$(UNAME_P)),)
		HOST_ARCH_TARGET := i586
	endif
	ifneq ($(filter arm%,$(UNAME_P)),)
		HOST_ARCH_TARGET := arm
	endif
	ifneq ($(filter arm%,$(UNAME_P)),)
		HOST_ARCH_TARGET := aarch64
	endif
endif

ifeq ($(BUILD_TYPE), Release)
	CC_OPT_FLAGS := -O2 -flto
	LD_OPT_FLAGS := -O2 -flto
else
	CC_OPT_FLAGS := -O0
	LD_OPT_FLAGS := -O0
endif

# Helper
TOUPPER = $(shell echo '$1' | tr '[:lower:]' '[:upper:]')
FILTER = $(strip $(foreach v,$(2),$(if $(findstring $(1),$(v)),$(v),)))
FILTER_OUT = $(strip $(foreach v,$(2),$(if $(findstring $(1),$(v)),,$(v))))
ESCAPE = $(subst ','\'',$(1))
pc := %

BASE_BUILD_DIR 	 = $(BASE_DIR)/build
BASE_SDK_DIR 	:= $(BASE_DIR)/sdk
BUILD_DIR 		:= $(BASE_BUILD_DIR)/$(BUILD_TYPE)
SRC_DIR 		:= $(BASE_DIR)/src
TEST_DIR 		:= $(SRC_DIR)/test
COMMON_SRC_DIR 	:= $(SRC_DIR)/common
SCRIPTS_DIR 	:= $(BASE_DIR)/scripts
LDSCRIPT_DIR	:= $(BASE_DIR)/linker

ifeq (,$(wildcard $(BASE_SDK_DIR)/toolchain/$(HOST_ARCH_TARGET)-$(HOST_OS_TARGET)/bin/$(BUILD_TARGET)-g++*))
	$(error $(BUILD_TARGET) toolchain for $(HOST_OS_TARGET)-$(HOST_ARCH_TARGET) doesn't exist)
endif

MODULES := core runtime

COMMON_SRC := $(wildcard $(COMMON_SRC_DIR)/*)
CXX_OBJECTS := $(foreach MODULE,$(MODULES),$(addprefix $(MODULE)., $(addsuffix .cxx$(INT_TYPE), $(notdir $(basename $(wildcard $(SRC_DIR)/$(MODULE)/*$(CXX_SOURCE_TYPE)))))))
ASM_OBJECTS := $(foreach MODULE,$(MODULES),$(addprefix $(MODULE)., $(addsuffix .asm$(INT_TYPE), $(notdir $(basename $(wildcard $(SRC_DIR)/$(MODULE)/*$(ASM_SOURCE_TYPE)))))))
OBJECTS 	:= $(foreach OBJECT,$(CXX_OBJECTS) $(ASM_OBJECTS),$(addprefix $(BUILD_DIR)/,$(OBJECT)))
LIBRARIES 	:= $(foreach MODULE,$(MODULES),$(addsuffix $(LIB_TYPE),$(addprefix $(BUILD_DIR)/lib$(PROJECT_NAME)_,$(MODULE))))

SDK_TOOLS_DIR := $(BASE_SDK_DIR)/toolchain/$(HOST_ARCH_TARGET)-$(HOST_OS_TARGET)/bin

CC      := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-gcc
CXX     := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-g++
AS      := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-gcc
LD      := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-g++
AR      := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-ar
OBJCOPY := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-objcopy
OBJDUMP := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-objdump
GDB     := $(SDK_TOOLS_DIR)/$(BUILD_TARGET)-gdb
ESPTOOL := $(PYTHON) -m esptool

SDK_COMPONENTS_INCLUDE_FLAGS := \
	-I$(BASE_SDK_DIR)/esp-idf/components/esp_common/include \
	-I$(BASE_SDK_DIR)/esp-idf/components/soc/include \
	-I$(BASE_SDK_DIR)/esp-idf/components/soc/$(BUILD_PLATFORM)/register \
	-I$(BASE_SDK_DIR)/esp-idf/components/soc/$(BUILD_PLATFORM)/include

CXXFLAGS    := $(CC_OPT_FLAGS) $(SDK_COMPONENTS_INCLUDE_FLAGS) -I$(SRC_DIR) -DPLATFORM_$(call TOUPPER,$(BUILD_PLATFORM)) -DCONFIG_IDF_TARGET_$(call TOUPPER,$(BUILD_PLATFORM)) --specs=nano.specs -std=c++20 -ffreestanding -fno-exceptions -fno-rtti -fno-threadsafe-statics -fno-use-cxa-atexit -fno-stack-protector -fno-builtin -fno-unwind-tables -fno-asynchronous-unwind-tables -Werror -Wall
ASFLAGS     := -ffreestanding $(SDK_COMPONENTS_INCLUDE_FLAGS) -I$(SRC_DIR)
LDFLAGS     := $(CXXFLAGS) $(LD_OPT_FLAGS) -Wl,-T,$(LDSCRIPT_DIR)/$(BUILD_PLATFORM).$(BUILD_VARIANT).ld -Wl,--gc-sections -nostdlib -Wl,--start-group -lc_nano -lgcc $(LIBRARIES) -lnosys -Wl,--end-group
IMGFLAGS	:= --chip $(BUILD_PLATFORM) elf2image $(IMAGE_ARGS)

# Generate flashable image
$(BUILD_DIR)/%$(IMG_TYPE): $(BUILD_DIR)/%$(EXE_TYPE) | $(BUILD_DIR)
	$(ESPTOOL) $(IMGFLAGS) --output $@ $<

# Link executables
# Dependency is the same named object and all libraries
.SECONDEXPANSION:
$(BUILD_DIR)/%$(EXE_TYPE): $(BUILD_DIR)/$$(firstword $$(subst /, ,$$*)).main.cxx$(INT_TYPE) $(LIBRARIES) | $$(patsubst $$(pc)/,$$(pc),$$(dir $$@))
	$(LD) $< $(LDFLAGS) -Wl,-Map,$(BUILD_DIR)/$*.map -o $@

.SECONDEXPANSION:
$(BUILD_DIR)/lib$(PROJECT_NAME)_%$(LIB_TYPE): $$(filter $(BUILD_DIR)/$$*.$$(pc)$(INT_TYPE),$(OBJECTS)) | $(BUILD_DIR)
	$(AR) rvs $@ $?

# Build objects & don't delete intermediate files
# Note the '-c <>' is expected to be the last part of the command to be picked up by the generate_compile_commands script
# build/module.X depends on module/X.cpp, and optionally: X.hpp, module/include/*.hpp, common/*, and anything flagged under module_X_ADDITIONAL, module_ADDITIONAL
.SECONDEXPANSION:
$(BUILD_DIR)/%.cxx$(INT_TYPE): $(SRC_DIR)/$$(firstword $$(subst ., ,$$*))/$$(lastword $$(subst ., ,$$*))$(CXX_SOURCE_TYPE) $(wildcard $(SRC_DIR)/$$(firstword $$(subst ., ,$$*))/$$(lastword $$(subst ., ,$$*))$(CXX_HEADER_TYPE)) $$(wildcard $(SRC_DIR)/$$(firstword $$(subst ., ,$$*))/include/*$(CPP_HEADER_TYPE)) $(COMMON_SRC) $$($$(firstword $$(subst ., ,$$*))_ADDITIONAL) $$($$(firstword $$(subst ., ,$$*))_$$(lastword $$(subst ., ,$$*))_ADDITIONAL) | $$(patsubst $$(pc)/,$$(pc),$$(dir $$@))
	$(CXX) $(CXXFLAGS) -o $@ -c $<

# Note that we can still rely on CPP headers in assembly files
.SECONDEXPANSION:
$(BUILD_DIR)/%.asm$(INT_TYPE): $(SRC_DIR)/$$(firstword $$(subst ., ,$$*))/$$(lastword $$(subst ., ,$$*))$(ASM_SOURCE_TYPE) $(wildcard $(SRC_DIR)/$$(firstword $$(subst ., ,$$*))/$$(lastword $$(subst ., ,$$*))$(CXX_HEADER_TYPE)) $$(wildcard $(SRC_DIR)/$$(firstword $$(subst ., ,$$*))/include/*$(CPP_HEADER_TYPE)) $(COMMON_SRC) $$($$(firstword $$(subst ., ,$$*))_ADDITIONAL) $$($$(firstword $$(subst ., ,$$*))_$$(lastword $$(subst ., ,$$*))_ADDITIONAL) | $$(patsubst $$(pc)/,$$(pc),$$(dir $$@))
	$(AS) $(ASFLAGS) -o $@ -c $<

.PHONY: default clean flash check-port
.SECONDARY:

default: $(BUILD_DIR)/$(DEFAULT_TARGET)$(IMG_TYPE)
clean:
	rm -rf $(BASE_BUILD_DIR)

# PORT=COMxx TARGET={name of target, e.g. hello_world}
TARGET := $(DEFAULT_TARGET)
flash: $(BUILD_DIR)/$(TARGET)$(IMG_TYPE) check-port
	$(ESPTOOL) --port $(PORT) $(FLASH_ARGS) write-flash 0 $<

.PHONY: check-port
check-port:
ifndef PORT
	$(error PORT is undefined)
endif

$(BUILD_DIR):
	mkdir -p $@