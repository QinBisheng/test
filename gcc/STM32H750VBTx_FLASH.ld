/*
******************************************************************************
**  文件      : STM32H750VBTx_FLASH.ld
**  用途      : STM32H750VBTx 器件的 GNU ld 链接脚本（在内部 FLASH 中运行）
**
**  内存分布（与 .ioc / MDK 工程保持一致）：
**    FLASH  : 0x08000000 起，128 KB（片内 Flash）
**    DTCMRAM: 0x20000000 起，128 KB（作为默认 RAM，放置堆栈/.data/.bss）
**    RAM_D1 : 0x24000000 起，512 KB（AXI SRAM）
**    RAM_D2 : 0x30000000 起，288 KB
**    RAM_D3 : 0x38000000 起，64 KB
******************************************************************************
*/

/* 程序入口 */
ENTRY(Reset_Handler)

/* 堆栈顶（DTCMRAM 末尾，向下增长） */
_estack = ORIGIN(RAM) + LENGTH(RAM);

/* 堆与栈的最小尺寸，链接时用于检查 RAM 是否溢出（与工程配置一致） */
_Min_Heap_Size  = 0x200;   /* 堆最小 0x200 字节 */
_Min_Stack_Size = 0x400;   /* 栈最小 0x400 字节 */

/* 内存区域定义 */
MEMORY
{
  RAM    (xrw) : ORIGIN = 0x20000000, LENGTH = 128K
  FLASH  (rx)  : ORIGIN = 0x08000000, LENGTH = 128K
  RAM_D1 (xrw) : ORIGIN = 0x24000000, LENGTH = 512K
  RAM_D2 (xrw) : ORIGIN = 0x30000000, LENGTH = 288K
  RAM_D3 (xrw) : ORIGIN = 0x38000000, LENGTH = 64K
}

/* 输出段定义 */
SECTIONS
{
  /* 中断向量表放到 FLASH 起始处 */
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP(*(.isr_vector))
    . = ALIGN(4);
  } >FLASH

  /* 程序代码与只读数据 */
  .text :
  {
    . = ALIGN(4);
    *(.text)
    *(.text*)
    *(.glue_7)
    *(.glue_7t)
    *(.eh_frame)

    KEEP (*(.init))
    KEEP (*(.fini))

    . = ALIGN(4);
    _etext = .;
  } >FLASH

  .rodata :
  {
    . = ALIGN(4);
    *(.rodata)
    *(.rodata*)
    . = ALIGN(4);
  } >FLASH

  .ARM.extab   : { *(.ARM.extab* .gnu.linkonce.armextab.*) } >FLASH
  .ARM : {
    __exidx_start = .;
    *(.ARM.exidx*)
    __exidx_end = .;
  } >FLASH

  /* C 库初始化数组（__libc_init_array 需要） */
  .preinit_array :
  {
    PROVIDE_HIDDEN (__preinit_array_start = .);
    KEEP (*(.preinit_array*))
    PROVIDE_HIDDEN (__preinit_array_end = .);
  } >FLASH

  .init_array :
  {
    PROVIDE_HIDDEN (__init_array_start = .);
    KEEP (*(SORT(.init_array.*)))
    KEEP (*(.init_array*))
    PROVIDE_HIDDEN (__init_array_end = .);
  } >FLASH

  .fini_array :
  {
    PROVIDE_HIDDEN (__fini_array_start = .);
    KEEP (*(SORT(.fini_array.*)))
    KEEP (*(.fini_array*))
    PROVIDE_HIDDEN (__fini_array_end = .);
  } >FLASH

  /* .data 段的加载地址（在 FLASH 中），启动代码据此拷贝到 RAM */
  _sidata = LOADADDR(.data);

  /* 已初始化数据段：运行在 RAM，加载于 FLASH */
  .data :
  {
    . = ALIGN(4);
    _sdata = .;
    *(.data)
    *(.data*)
    . = ALIGN(4);
    _edata = .;
  } >RAM AT> FLASH

  /* 未初始化数据段（.bss），启动代码将其清零 */
  . = ALIGN(4);
  .bss :
  {
    _sbss = .;
    __bss_start__ = _sbss;
    *(.bss)
    *(.bss*)
    *(COMMON)

    . = ALIGN(4);
    _ebss = .;
    __bss_end__ = _ebss;
  } >RAM

  /* 用户堆栈段，仅用于检查 RAM 剩余空间是否满足最小堆栈需求 */
  ._user_heap_stack :
  {
    . = ALIGN(8);
    PROVIDE ( end = . );
    PROVIDE ( _end = . );
    . = . + _Min_Heap_Size;
    . = . + _Min_Stack_Size;
    . = ALIGN(8);
  } >RAM

  /* 移除标准库中的调试相关段 */
  /DISCARD/ :
  {
    libc.a ( * )
    libm.a ( * )
    libgcc.a ( * )
  }

  .ARM.attributes 0 : { *(.ARM.attributes) }
}
