# Green Hills MULTI compiler for the RH850/U2B ICUP (ICUM), driven from WSL.
#
#   cmake -S . -B build/wsl -G Ninja -DCMAKE_TOOLCHAIN_FILE=cmake/ghs-rh850-wsl.cmake
#   cmake --build build/wsl
#
# The GHS tools are Windows programs, so they are called through
# cmake/wsl/ghs_wsl_wrap.sh, which converts Linux paths to Windows paths.
# Everything else (flags, rules) comes from cmake/ghs-rh850.cmake.
#
# GHS_WSL_COMP_ROOT: GHS directory as a WSL path.

set(GHS_WSL_COMP_ROOT "/mnt/c/ghs/comp_202614" CACHE PATH "GHS directory as a WSL path (contains ccrh850.exe)")

if(NOT EXISTS "${GHS_WSL_COMP_ROOT}/ccrh850.exe")
    message(FATAL_ERROR "ccrh850.exe was not found in ${GHS_WSL_COMP_ROOT} (set GHS_WSL_COMP_ROOT).")
endif()
find_program(GHS_WSL_BASH bash)
if(NOT GHS_WSL_BASH)
    message(FATAL_ERROR "WSL build needs 'bash'.")
endif()

# Tool links (ccrh850.exe, gsrec.exe, ax.exe -> wrapper) in the build directory.
set(GHS_WSL_TOOL_DIR "${CMAKE_BINARY_DIR}/ghs-wsl")
file(MAKE_DIRECTORY "${GHS_WSL_TOOL_DIR}")
file(WRITE "${GHS_WSL_TOOL_DIR}/ghs_root.txt" "${GHS_WSL_COMP_ROOT}\n")
foreach(tool ccrh850.exe gsrec.exe ax.exe)
    file(CREATE_LINK "${CMAKE_CURRENT_LIST_DIR}/wsl/ghs_wsl_wrap.sh"
                     "${GHS_WSL_TOOL_DIR}/${tool}" SYMBOLIC)
endforeach()

# ghs-rh850.cmake takes the tools from GHS_COMP_ROOT.
set(GHS_COMP_ROOT "${GHS_WSL_TOOL_DIR}" CACHE PATH "Directory that contains ccrh850.exe" FORCE)
include("${CMAKE_CURRENT_LIST_DIR}/ghs-rh850.cmake")
