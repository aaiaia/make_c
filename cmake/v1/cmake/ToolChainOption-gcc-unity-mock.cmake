include_guard(GLOBAL)       # Protect Duplicated Includes
#include_guard()            # In This file
#include_guard(DIRECTORY)   # In This path and Child path
#include_guard(GLOBAL)      # In Global

set(TOOLCHAIN_COMPILE_DEFINE    # Toolchain target_compile_definitions()
    )

set(TOOLCHAIN_COMPILE_OPTION    # Toolchain target_compile_options()
    )

set(TOOLCHAIN_LINKER_OPTION     # Toolchain target_link_options()
    )

set(TOOLCHAIN_MAP_OPTION
    "-fmacro-prefix-map"
)

#set(TOOLCHAIN_BIN_CMD_IN
#    )
#set(TOOLCHAIN_BIN_CMD_OUT
#    )
