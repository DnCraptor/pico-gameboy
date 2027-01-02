/* A second copy of this firmware's BOOT2 (RP2040), without its checksum: the
   first one, at the start of the flash, is replaced by a loader that starts Game Boy
   (gb_own_first_sector() in main.cpp).  252 bytes, padded as by pad_checksum of
   the SDK. */
.section .rodata.gb_boot2, "a", %progbits
.p2align 2
.global gb_boot2
.type gb_boot2, %object
gb_boot2:
    .incbin GB_BOOT2_BIN
    .org gb_boot2 + 252, 0
.size gb_boot2, . - gb_boot2
