# rb2 - ReXGlue Recompiled Project
#
# SDK boilerplate lives in generated/rexglue.cmake.

cmake_minimum_required(VERSION 3.25)
project(rb2 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(generated/rexglue.cmake)

# Sources
set(RB2_SOURCES
    src/main.cpp
    src/shm_cleanup.cpp
)

if(WIN32)
    add_executable(rb2 WIN32 ${RB2_SOURCES})
else()
    add_executable(rb2 ${RB2_SOURCES})
endif()

rexglue_setup_target(rb2 GPU_PLUGINS xenos)
