/**
  ******************************************************************************
  * @file      sysmem.c
  * @brief     newlib 动态内存管理桩函数 _sbrk()（GNU arm-none-eabi 工具链使用）
  *
  * @note      _sbrk() 为 malloc/printf 等提供堆空间，堆从链接脚本符号 end 开始向上
  *            增长，直到接近当前堆栈指针为止。
  ******************************************************************************
  */

#include <errno.h>
#include <stdint.h>

/* 由链接脚本提供的堆起始符号 */
register char *stack_ptr asm("sp");

extern char end asm("end");     /* 堆起始（链接脚本中的 end 符号） */

void *_sbrk(ptrdiff_t incr)
{
  static char *heap_end = 0;
  char *prev_heap_end;

  if (heap_end == 0)
  {
    heap_end = &end;
  }
  prev_heap_end = heap_end;

  /* 堆增长不得越过当前堆栈指针，否则返回内存不足错误 */
  if (heap_end + incr > stack_ptr)
  {
    errno = ENOMEM;
    return (void *)-1;
  }

  heap_end += incr;
  return (void *)prev_heap_end;
}
