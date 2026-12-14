# Mock Unity executable: CMock + fakes, native gcc -> UnitTest.exe
# https://github.com/ThrowTheSwitch/CMock/tree/v2.7.0
get_filename_component(CURRENT_FILE_NAME "${CMAKE_CURRENT_LIST_FILE}" NAME)
message(STATUS "Run: ${CURRENT_FILE_NAME}")

set(CMOCK_MOCK_ROOT
    ${PROJECT_ROOT}/unity/mocks
) # is used to include cmake file
set(CMOCK_FAKE_ROOT
    ${PROJECT_ROOT}/unity/fakes
) # is used to include cmake file
set(CMOCK_MOCKING_ROOT
    )
set(CMOCK_ESSENTIAL_SRC
    ${TOOL_CMOCK_ROOT}/src/cmock.c
    )
set(CMOCK_ESSENTIAL_INC
    ${TOOL_CMOCK_ROOT}/src
    )
get_filelist_paths(CMOCK_ESSENTIAL_INC "${CMOCK_ESSENTIAL_SRC}")

get_source_files(CMOCK_MOCK_SRC     "${CMOCK_MOCK_ROOT}"        )
get_source_files(CMOCK_FAKE_SRC     "${CMOCK_FAKE_ROOT}"        )

get_header_paths(CMOCK_MOCK_INC     "${CMOCK_MOCK_ROOT}"        )
get_header_paths(CMOCK_FAKE_INC     "${CMOCK_FAKE_ROOT}"        )

# Generates Mocking Start
# -DCMAKE_TOOLCHAIN_FILE=cmake/ghs-rh850-wsl.cmake를 주면 ghs-rh850.cmake:5-6에서 CMAKE_SYSTEM_NAME이 Generic, CMAKE_SYSTEM_PROCESSOR가 rh850으로 설정됩니다. CMake는 이를 크로스 컴파일로 취급합니다.
# 같은 파일의 66-69행에서 CMAKE_FIND_ROOT_PATH_MODE_LIBRARY, _INCLUDE, _PACKAGE가 ONLY로 설정되어 있습니다. 라이브러리와 헤더는 CMAKE_FIND_ROOT_PATH 아래에서만 찾으라는 뜻이고, 호스트의 /usr/lib/x86_64-linux-gnu는 검색에서 제외됩니다.
# 1. ruby 및 cmock.rb 경로 설정
find_package(Ruby REQUIRED) # 자동으로 실행 경로 변수 ${Ruby_EXECUTABLE}를 생성함
set(CMOCK_SCRIPT "${TOOL_CMOCK_ROOT}/lib/cmock.rb")
# 2. Mock을 생성할 원본 헤더 파일 목록
get_header_files(MOCK_HEADERS "${CMOCK_MOCKING_ROOT}")
# 3. 생성되는 Mock 파일 목록 (.h/.c 모두 OUTPUT에 포함해야 재생성 판단이 정확함)
set(GENERATED_MOCKS_H "")
set(GENERATED_MOCKS_C "")
foreach(HEADER ${MOCK_HEADERS})
    # 파일 이름만 추출 (예: /path/to/sensor.h -> sensor)
    get_filename_component(HEADER_NAME ${HEADER} NAME_WE)

    list(APPEND GENERATED_MOCKS_H "${CMOCK_MOCK_ROOT}/Mock${HEADER_NAME}.h")
    list(APPEND GENERATED_MOCKS_C "${CMOCK_MOCK_ROOT}/Mock${HEADER_NAME}.c")
endforeach()
# 4. 헤더 파일이 바뀔 때마다 cmock.rb 실행
if(MOCK_HEADERS)
    add_custom_command(
        OUTPUT ${GENERATED_MOCKS_H} ${GENERATED_MOCKS_C}
        COMMAND ${Ruby_EXECUTABLE} ${CMOCK_SCRIPT} --mock_path=${CMOCK_MOCK_ROOT} ${MOCK_HEADERS} --treat_inlines=include
        DEPENDS ${MOCK_HEADERS}
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
        COMMENT "Generating CMock files..."
        VERBATIM
    )
endif()
# Generates Mocking End
