include_guard(GLOBAL)       # Protect Duplicated Includes
#include_guard()            # In This file
#include_guard(DIRECTORY)   # In This path and Child path
#include_guard(GLOBAL)      # In Global
#function(  hsm_add_image   => set_build_image
#           target          => build_name
#           output_name     => (remoded) Move to another function
#           ld_script       => (removed) Move to another function
#           image_define    => build_define
#                           => (new) Compile Option
#           startup
#       )
function(set_build_image build_name build_define build_option startup main)
    add_executable(${build_name}
        ${startup}
        ${main}
        )

    set_source_files_properties(${startup} PROPERTIES LANGUAGE C)

    # startup/main may be lists: take the parent directory of each file
    set(_image_inc_dirs "")
    foreach(_src IN LISTS startup main)
        cmake_path(GET _src PARENT_PATH _src_dir)
        list(APPEND _image_inc_dirs "${_src_dir}")
    endforeach()
    list(REMOVE_DUPLICATES _image_inc_dirs)
    target_include_directories(${build_name} PRIVATE
        ${_image_inc_dirs}
        )

    target_compile_definitions(${build_name} PRIVATE
        ${build_define}
        )

    # -Ogeneral: speed without growing the code, the GHS counterpart of the -O2
    # used for the AURIX build. Without an -O option GHS barely optimizes and
    # hsm_app does not fit in iROM_ICUM (192 KB).
    target_compile_options(${build_name} PRIVATE
        ${build_option}
        )
endfunction()

function(set_build_linker build_name toolchain_opt ld_script ld_option)
    cmake_path(GET ld_script PARENT_PATH ld_dir)
    target_link_options(${build_name} PRIVATE
        "${toolchain_opt}"
        "-I${ld_dir}"
        "${ld_script}"
        "${ld_option}"
        )
    # Relink when the linker script changes (it is only a link option otherwise)
    if(ld_script)
        set_property(TARGET ${build_name} APPEND PROPERTY LINK_DEPENDS ${ld_script})
    endif()
endfunction()

function(set_mapfile build_name output_name)
    if(DEFINED TOOLCHAIN_MAP_OPTION AND TOOLCHAIN_MAP_OPTION)
        target_link_options(${build_name} PRIVATE
            "${TOOLCHAIN_MAP_OPTION}=${CMAKE_BINARY_DIR}/${output_name}.map"   # build_name specific
            )
    else()
        message(STATUS "not defined: ${TOOLCHAIN_MAP_OPTION}, skip map option")
    endif()
endfunction()

function(set_output build_name output_name)
    set_target_properties(${build_name} PROPERTIES
        OUTPUT_NAME "${output_name}"
        SUFFIX ".elf"
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
endfunction()

function(set_convert_binary build_name output_name)
    if(DEFINED TOOLCHAIN_BIN_CMD_IN AND DEFINED TOOLCHAIN_BIN_CMD_OUT
        AND TOOLCHAIN_BIN_CMD_IN AND TOOLCHAIN_BIN_CMD_OUT
        )
        add_custom_command(TARGET ${build_name} POST_BUILD
            COMMAND
                ${TOOLCHAIN_BIN_CMD_IN}
                "$<TARGET_FILE:${build_name}>"
                ${TOOLCHAIN_BIN_CMD_OUT}
                "${CMAKE_BINARY_DIR}/${output_name}.hex"
            VERBATIM
            COMMENT "Converting ${build_name} to ${output_name}.hex"
            )
    else()
        message(STATUS "not defined: ${TOOLCHAIN_BIN_CMD_IN}, skip binary convertion")
    endif()
endfunction()

function(set_static_library build_name build_define build_option sources)
    add_library(${build_name}
        STATIC
        ${sources}
        )

    target_compile_definitions(${build_name} PRIVATE
        ${build_define}
        )

    # -Ogeneral: speed without growing the code, the GHS counterpart of the -O2
    # used for the AURIX build. Without an -O option GHS barely optimizes and
    # hsm_app does not fit in iROM_ICUM (192 KB).
    target_compile_options(${build_name} PRIVATE
        ${build_option}
        )
endfunction()
function(set_library_output build_name output_name)
    set_target_properties(aesf_host PROPERTIES
        OUTPUT_NAME ${output_name}
        PREFIX ""
        SUFFIX ".a"
        )
endfunction()

