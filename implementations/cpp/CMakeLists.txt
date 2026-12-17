cmake_minimum_required(VERSION 3.16)

project(australia_tax_file_number
  VERSION 0.1.1
  DESCRIPTION "Validate the Tax File Number (TFN) of Australia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::australia_tax_file_number to get the include path and C++17.
add_library(australia_tax_file_number INTERFACE)
add_library(publicprojects::australia_tax_file_number ALIAS australia_tax_file_number)
target_include_directories(australia_tax_file_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(australia_tax_file_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(australia_tax_file_number CONFIG REQUIRED) provides publicprojects::australia_tax_file_number.
install(TARGETS australia_tax_file_number EXPORT australia_tax_file_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT australia_tax_file_number-targets
  FILE australia_tax_file_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/australia_tax_file_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_australia_tax_file_number tests/test_australia_tax_file_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_australia_tax_file_number PRIVATE publicprojects::australia_tax_file_number)
    set_target_properties(test_australia_tax_file_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_australia_tax_file_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_australia_tax_file_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_australia_tax_file_number COMMAND test_australia_tax_file_number)
  endif()
endif()
