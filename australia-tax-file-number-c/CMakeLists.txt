# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(australia_tax_file_number LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(australia_tax_file_number STATIC src/australia_tax_file_number.c)
target_include_directories(australia_tax_file_number PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(australia_tax_file_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_australia_tax_file_number tests/test_australia_tax_file_number.c)
  target_link_libraries(test_australia_tax_file_number PRIVATE australia_tax_file_number)
  if(NOT MSVC)
    target_compile_options(test_australia_tax_file_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_australia_tax_file_number COMMAND test_australia_tax_file_number)
endif()
