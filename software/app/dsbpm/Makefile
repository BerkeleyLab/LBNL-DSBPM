__THIS_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
THIS_DIR := $(__THIS_DIR:/=)

CROSS_COMPILE ?= aarch64-none-elf-
CC = $(CROSS_COMPILE)gcc
SIZE = $(CROSS_COMPILE)size
XSCT ?= xsct -norlwrap

include ../../../dir_list.mk

TARGET   ?= dsbpm_zcu208
GW_DSBPM_TGT_DIR = $(GW_SYN_DIR)/$(TARGET)
GIT_COMMIT = $(shell git rev-parse --short=8 --verify HEAD || echo "NOCOMMIT")
BIT      ?= $(GW_DSBPM_TGT_DIR)/$(TARGET)_top.bit
SAMPLES_PER_TURN ?= 81
VCXO_TYPE ?= 160
VARIANT ?=
IDT_8A34001_TYPE ?= 200_MHz_OUTPUT

VARIANT_MOD =

ifneq ($(VARIANT),)
	VARIANT_MOD = $(VARIANT)_
else
	VARIANT_MOD =
endif

VARIANT_OPTS = $(VARIANT_MOD)vcxo_$(VCXO_TYPE)_spt_$(SAMPLES_PER_TURN)

TARGET_VARIANT = $(TARGET)_$(VARIANT_OPTS)
BIF   = BOOTGEN.bif
ELF   = $(THIS_DIR)/$(TARGET_VARIANT).elf
PMUFW = $(THIS_DIR)/$(TARGET_VARIANT)/platform/export/platform/sw/platform/boot/pmufw.elf
BIN   = $(THIS_DIR)/$(TARGET_VARIANT).$(GIT_COMMIT).bin

# Vivado 2020.1 uses executable.elf name and Vivado 2020.2 uses fsbl_a53.elf
FSBL  = $(THIS_DIR)/$(TARGET_VARIANT)/platform/zynqmp_fsbl/fsbl_a53.elf

TARGET_DIR = $(SW_TGT_DIR)/$(TARGET_VARIANT)

CLK_FILES = \
	$(CFG_ALS_SR)/lmk04828B_distribution_SR_spt_81.csv \
	$(CFG_ALS_SR)/lmx2594ADC_distribution_SR_spt_81.csv \
	$(CFG_ALS_SR)/lmx2594DAC_distribution_SR_spt_81.csv \
	$(CFG_ALS_SR_LMK_VCXO)/lmk04828B_ref_124_91_vcxo_160_spt_81.csv \
	$(CFG_ALS_SR_LMK_VCXO)/lmx2594ADC_ref_124_91_vcxo_160_spt_81.csv \
	$(CFG_ALS_SR_LMK_VCXO)/lmx2594DAC_ref_124_91_vcxo_160_spt_81.csv \
	$(CFG_ALSU_AR)/lmk04828B_distribution_AR_spt_73.csv \
	$(CFG_ALSU_AR)/lmx2594ADC_distribution_AR_spt_73.csv \
	$(CFG_ALSU_AR)/lmx2594DAC_distribution_AR_spt_73.csv \
	$(CFG_ALSU_SR)/lmk04828B_distribution_SR_spt_81.csv \
	$(CFG_ALSU_SR)/lmx2594ADC_distribution_SR_spt_81.csv \
	$(CFG_ALSU_SR)/lmx2594DAC_distribution_SR_spt_81.csv \
	$(CFG_ALSU_SR_LMK_VCXO)/lmk04828B_ref_125_098_vcxo_160_spt_81.csv \
	$(CFG_ALSU_SR_LMK_VCXO)/lmx2594ADC_ref_125_098_vcxo_160_spt_81.csv \
	$(CFG_ALSU_SR_LMK_VCXO)/lmx2594DAC_ref_125_098_vcxo_160_spt_81.csv

all: $(TARGET_VARIANT) $(TARGET_VARIANT).elf $(TARGET_VARIANT).elf.size $(BIN) $(CLK_FILES)

__SRC_FILES = \
	acqSync.c \
	adcProcessing.c \
	afe.c \
	ami.c \
	boardInfo.c \
	rpb.c \
	fanCtl.c \
	autotrim.c \
	bpmComm.c \
	calibrationGains.c \
	cellComm.c \
	console.c \
	display.c \
	epics.c \
	epicsApplicationCommands.c \
	evr.c \
	evrSROC.c \
	eyescan.c \
	ffs.c \
	frequencyMonitor.c \
	genericSPI.c \
	lossOfBeam.c \
	main.c \
	mgt.c \
	idtClk.c \
	mmcm.c \
	platform_zynqmp.c \
	positionCalc.c \
	publisher.c \
	ptGen.c \
	rfdc.c \
	rfclk.c \
	sysmon.c \
	sysmon2.c \
	sysref.c \
	systemParameters.c \
	serdes.c \
	tftp.c \
	localOscillator.c \
	user_mgt_refclk.c \
	util.c \
	memcpy2.c \
	waveformRecorder.c
SRC_FILES = $(addprefix $(SW_SRC_DIR)/, $(__SRC_FILES))

__HDR_FILES = \
	acqSync.h \
	adcProcessing.h \
	afe.h \
	ami.h \
	boardInfo.h \
	rpb.h \
	fanCtl.h \
	autotrim.h \
	bpmComm.h \
	calibrationGains.h \
	cellComm.h \
	console.h \
	display.h \
	epics.h \
	epicsApplicationCommands.h \
	evr.h \
	evrSROC.h \
	eyescan.h \
	ffs.h \
	frequencyMonitor.h \
	genericSPI.h \
	dsbpmProtocol.h \
	lossOfBeam.h \
	lv_font.h \
	mgt.h \
	idtClk.h \
	mmcm.h \
	platform.h \
	platform_config.h \
	positionCalc.h \
	publisher.h \
	ptGen.h \
	rfdc.h \
	rfclk.h \
	sysmon.h \
	sysmon2.h \
	sysref.h \
	systemParameters.h \
	serdes.h \
	tftp.h \
	localOscillator.h \
	loTables.h \
	user_mgt_refclk.h \
	util.h \
	memcpy2.h \
	waveformRecorder.h
HDR_FILES = $(addprefix $(SW_SRC_DIR)/, $(__HDR_FILES))

__HDR_GEN_FILES = \
	softwareBuildDate.h
HDR_GEN_FILES = $(addprefix $(SW_SRC_DIR)/, $(__HDR_GEN_FILES))

include $(TARGET_DIR)/$(TARGET_VARIANT).mk

ST7789V_DIR = $(SW_LIBS_DIR)/st7789v
__ST7789V_SRC_FILES = \
	st7789v.c \
	systemFont.c
__ST7789V_HDR_FILES =\
	lv_font.h \
	st7789v.h

ST7789V_SRC_FILES = $(addprefix $(ST7789V_DIR)/, $(__ST7789V_SRC_FILES))
ST7789V_HDR_FILES = $(addprefix $(ST7789V_DIR)/, $(__ST7789V_HDR_FILES))
SRC_FILES += $(ST7789V_SRC_FILES)
HDR_FILES += $(ST7789V_HDR_FILES)

OBJ_FILES = $(SRC_FILES:.c=.o)
LINKER_FILE = $(SW_SRC_DIR)/lscript.ld
LINKER_FILE_DDR = $(SW_SRC_DIR)/lscript_ddr.ld

CFLAGS = -Wall -O2 -fmessage-length=0 -fPIC
LD_FLAGS = -Wl,-T -Wl,$(LINKER_FILE) -Wl,-T,$(LINKER_FILE_DDR)
USER_FLAGS = -DST7789_GRAB_SCREEN -D__BAREMETAL__
LIB_DIRS = $(TARGET_VARIANT)/platform/export/platform/sw/platform/standalone_domain/bsplib/lib
LIB_FLAGS = $(addprefix -L, $(LIB_DIRS))
LIBS = -Wl,--start-group,-lxil,-lgcc,-lc,--end-group -Wl,--start-group,-lxil,-lmetal,-lgcc,-lc,--end-group -Wl,--start-group,-lxil,-llwip4,-lgcc,-lc,--end-group -Wl,--start-group,-lxilffs,-lxil,-lgcc,-lc,--end-group -Wl,--start-group,-lxilpm,-lxil,-lgcc,-lc,--end-group -Wl,--start-group,-lxil,-lgcc,-lc,-lmetal,--end-group

ifeq ($(TARGET),dsbpm_zcu208)
	USER_FLAGS += -D__TARGET_DSBPM_ZCU208__
else ifeq ($(TARGET),dsbpm_lbl208)
	USER_FLAGS += -D__TARGET_DSBPM_LBL208__
else
	USER_FLAGS += -D__TARGET_NOT_RECOGNIZED__
endif

# Define macros for information
ifneq ($(VARIANT),)
	USER_FLAGS += -D__TARGET_VARIANT_NAME__="\"$(VARIANT)\""
else
	USER_FLAGS += -D__TARGET_VARIANT_NAME__="\"standard\""
endif

ifneq ($(SAMPLES_PER_TURN),)
	USER_FLAGS += -D__TARGET_SAMPLES_PER_TURN_NAME__="\"$(SAMPLES_PER_TURN)\""
else
	USER_FLAGS += -D__TARGET_SAMPLES_PER_TURN_NAME__="\"UNKNOWN\""
endif

ifneq ($(VCXO_TYPE),)
	USER_FLAGS += -D__TARGET_VCXO_TYPE_NAME__="\"$(VCXO_TYPE)\""
else
	USER_FLAGS += -D__TARGET_VCXO_TYPE_NAME__="\"UNKNOWN\""
endif

ifneq ($(TARGET),)
	USER_FLAGS += -D__TARGET_NAME__="\"$(TARGET)\""
else
	USER_FLAGS += -D__TARGET_NAME__="\"UNKNOWN\""
endif

ifeq ($(IDT_8A34001_TYPE),156_25_MHz_OUTPUT)
	USER_FLAGS += -D__IDT_8A34001_156_25MHz_OUTPUT__
else ifeq ($(IDT_8A34001_TYPE),200_MHz_OUTPUT)
	USER_FLAGS += -D__IDT_8A34001_200MHz_OUTPUT__
else
	USER_FLAGS += -D__IDT_8A34001_NOT_RECOGNIZED__
endif

INCLUDE_DIRS += \
	$(SW_SRC_DIR) \
	$(TARGET_DIR) \
	$(TARGET_VARIANT)/platform/export/platform/sw/platform/standalone_domain/bspinclude/include \
	$(ST7789V_DIR)
INCLUDE_FLAGS = $(addprefix -I, $(INCLUDE_DIRS))

.PHONY: all clean bsp

vpath %.c $(SW_SRC_DIR) $(ST7789V_DIR) $(TARGET_DIR)
vpath %.h $(SW_SRC_DIR) $(ST7789V_DIR) $(TARGET_DIR) $(SW_TGT_COMMON_DIR)
vpath %.o $(SW_SRC_DIR) $(ST7789V_DIR)
vpath %.sh $(SW_SCRIPTS_DIR)

%softwareBuildDate.h: $(SRC_FILES) $(HDR_FILES)
	sh $(SW_SCRIPTS_DIR)/setSoftwareBuildDate.sh > $@

# FIXME: We are considering BSP done if the directory exists. This
# could lead to mismatches!
$(TARGET_VARIANT):
	$(XSCT) $(SW_SCRIPTS_DIR)/gen_vitis_platform.tcl $(TARGET_VARIANT) $(GW_DSBPM_TGT_DIR)/system.xsa

$(TARGET_VARIANT).elf: $(HDR_FILES) $(HDR_GEN_FILES) $(OBJ_FILES) $(LINKER_FILE) $(LINKER_FILE_DDR)
	$(CC) $(CFLAGS) $(USER_FLAGS) $(INCLUDE_FLAGS) $(LIB_FLAGS) $(LD_FLAGS) -o $@ $(filter %.o, $^) $(LIBS)

$(TARGET_VARIANT).elf.size: $(TARGET_VARIANT).elf
	$(SIZE) $< | tee $@

# Pull in dependency info for *existing* .o files and don't complain if the
# corresponding .d file is not found
-include $(OBJ_FILES:.o=.d)

%.o: %.c
	$(CC) -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" $(CFLAGS) $(USER_FLAGS) $(INCLUDE_FLAGS) -c $*.c -o $@

%.csv: %.tcs
	sh $(SW_SCRIPTS_DIR)/createRFCLKtable.sh $< > $@

$(BIN): $(BIF) $(FSBL) $(PMUFW) $(BIT) $(ELF)
	bootgen -image "$<" -w on -arch zynqmp -o "$@"

$(BIF): $(SW_SCRIPTS_DIR)/BOOTGEN.bif.in
	sed -e 's|$$BOOTLOADER|$(FSBL)|g' \
		-e 's|$$PMUFW_IMAGE|$(PMUFW)|g' \
		-e 's|$$BIT|$(BIT)|g' \
		-e 's|$$APP|$(ELF)|g' \
		$< > $@

clean::
	$(RM) -rf $(TARGET_VARIANT).elf $(TARGET_VARIANT).elf.size $(HDR_GEN_FILES) \
		$(OBJ_FILES) $(OBJ_FILES:.o=.d) $(TARGET_VARIANT) $(BIF) $(BIN)
