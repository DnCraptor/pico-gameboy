add_library(tv-software INTERFACE)

target_sources(tv-software INTERFACE ${CMAKE_CURRENT_LIST_DIR}/tv-software.c)

target_link_libraries(tv-software INTERFACE hardware_pio hardware_clocks hardware_dma)

target_include_directories(tv-software INTERFACE
        ${CMAKE_CURRENT_LIST_DIR}
)

# RP2040: the line handler divides; the SDK division is in the flash by default
target_compile_definitions(tv-software INTERFACE PICO_DIVIDER_IN_RAM=1)
