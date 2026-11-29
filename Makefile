# Makefile for Raging Blast 2 Recomp (native Linux GCC/Clang build without CMake)
# Use: nice -n 10 make -j2

ROOT       := $(CURDIR)
SDK_DIR    := $(ROOT)/tools/rexglue/linux-amd64
GEN_DIR    := $(ROOT)/project/generated/default
SRC_DIR    := $(ROOT)/project/src
SHARE_DIR  := $(SDK_DIR)/share/rexglue
BUILD_DIR  := $(ROOT)/build/rb2
OBJ_DIR    := $(BUILD_DIR)/obj
TARGET     := $(BUILD_DIR)/rb2

CXX        ?= g++
CXXFLAGS   := -std=c++23 -O1 -g0 -march=x86-64-v2 -msse4.1 -mcmodel=large \
              -DNDEBUG -DREX_HAS_VULKAN=1 -DSPDLOG_FMT_EXTERNAL -DSPDLOG_COMPILED_LIB \
              -DREXGLUE_BUILD_CONFIG=\"Release\" \
              -I$(ROOT)/project -I$(SRC_DIR) -I$(GEN_DIR) -I$(SDK_DIR)/include
LDFLAGS    := -L$(SDK_DIR)/lib -Wl,-rpath,'$$ORIGIN' -Wl,-rpath,$(SDK_DIR)/lib -Wl,--no-relax
LDLIBS     := -lrexruntime -lspdlog -lfmt -lSDL3 -lpthread -ldl -lm

RECOMP_SRCS := $(wildcard $(GEN_DIR)/rb2_recomp.*.cpp)
RECOMP_OBJS := $(patsubst $(GEN_DIR)/%.cpp,$(OBJ_DIR)/%.o,$(RECOMP_SRCS))

HOST_SRCS   := $(wildcard $(SRC_DIR)/*.cpp)
HOST_OBJS   := $(patsubst $(SRC_DIR)/%.cpp,$(OBJ_DIR)/host_%.o,$(HOST_SRCS))

SDK_OBJS    := $(OBJ_DIR)/sdk_rex_app.o $(OBJ_DIR)/sdk_windowed_app_main_sdl.o
INIT_OBJ    := $(OBJ_DIR)/rb2_init.o

PCH_HDR     := $(GEN_DIR)/rb2_pch.h
PCH_GCH     := $(BUILD_DIR)/rb2_pch.h.gch

.PHONY: all clean

all: $(TARGET)

$(OBJ_DIR):
	@mkdir -p $(OBJ_DIR)

$(PCH_GCH): $(PCH_HDR) | $(OBJ_DIR)
	@echo "[PCH] rb2_pch.h"
	@$(CXX) $(CXXFLAGS) -x c++-header -c $< -o $@

$(OBJ_DIR)/rb2_recomp.%.o: $(GEN_DIR)/rb2_recomp.%.cpp $(PCH_GCH) | $(OBJ_DIR)
	@echo "[CXX] $(notdir $<)"
	@$(CXX) $(CXXFLAGS) -include $(BUILD_DIR)/rb2_pch.h -c $< -o $@

$(INIT_OBJ): $(GEN_DIR)/rb2_init.cpp $(PCH_GCH) | $(OBJ_DIR)
	@echo "[CXX] rb2_init.cpp"
	@$(CXX) $(CXXFLAGS) -include $(BUILD_DIR)/rb2_pch.h -c $< -o $@

$(OBJ_DIR)/host_%.o: $(SRC_DIR)/%.cpp | $(OBJ_DIR)
	@echo "[CXX] src/$(notdir $<)"
	@$(CXX) $(CXXFLAGS) -c $< -o $@

$(OBJ_DIR)/sdk_rex_app.o: $(SHARE_DIR)/rex_app.cpp | $(OBJ_DIR)
	@echo "[CXX] sdk/rex_app.cpp"
	@$(CXX) $(CXXFLAGS) -c $< -o $@

$(OBJ_DIR)/sdk_windowed_app_main_sdl.o: $(SHARE_DIR)/windowed_app_main_sdl.cpp | $(OBJ_DIR)
	@echo "[CXX] sdk/windowed_app_main_sdl.cpp"
	@$(CXX) $(CXXFLAGS) -c $< -o $@

$(TARGET): $(HOST_OBJS) $(SDK_OBJS) $(INIT_OBJ) $(RECOMP_OBJS)
	@echo "[LD]  $(notdir $@)"
	@$(CXX) $(LDFLAGS) -o $@ $^ $(LDLIBS)
	@ln -sf $(SDK_DIR)/lib/librexgpu-xenos.so $(BUILD_DIR)/librexgpu-xenos.so

clean:
	rm -rf $(BUILD_DIR)
