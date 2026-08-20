/**
  ******************************************************************************
  * @file      syscalls.c
  * @brief     newlib 最小系统调用桩函数（GNU arm-none-eabi 工具链使用）
  *
  * @note      Keil(armclang) 通过重定义 fputc 实现 printf 重定向，而 newlib 的
  *            printf 最终通过 _write() 输出。本文件提供 newlib 所需的桩函数，
  *            使工程可在 arm-none-eabi-gcc 下正常链接。
  *            _write() 会逐字节调用弱定义的 __io_putchar()，用户可在应用代码中
  *            重新实现 __io_putchar() 以将字符输出到 UART。
  ******************************************************************************
  */

#include <sys/stat.h>
#include <stdlib.h>
#include <errno.h>
#include <stdio.h>
#include <signal.h>
#include <time.h>
#include <sys/time.h>
#include <sys/times.h>

/* 环境变量指针，newlib 需要 */
char *__env[1] = { 0 };
char **environ = __env;

void initialise_monitor_handles(void)
{
}

int _getpid(void)
{
  return 1;
}

int _kill(int pid, int sig)
{
  (void)pid;
  (void)sig;
  errno = EINVAL;
  return -1;
}

void _exit(int status)
{
  _kill(status, -1);
  while (1) {}       /* 挂起，永不返回 */
}

/* 弱定义：默认将字符原样返回，用户可重定义以输出到 UART 等外设 */
__attribute__((weak)) int __io_putchar(int ch)
{
  return ch;
}

__attribute__((weak)) int __io_getchar(void)
{
  return -1;
}

int _read(int file, char *ptr, int len)
{
  (void)file;
  int DataIdx;
  for (DataIdx = 0; DataIdx < len; DataIdx++)
  {
    *ptr++ = __io_getchar();
  }
  return len;
}

int _write(int file, char *ptr, int len)
{
  (void)file;
  int DataIdx;
  for (DataIdx = 0; DataIdx < len; DataIdx++)
  {
    __io_putchar(*ptr++);
  }
  return len;
}

int _close(int file)
{
  (void)file;
  return -1;
}

int _fstat(int file, struct stat *st)
{
  (void)file;
  st->st_mode = S_IFCHR;
  return 0;
}

int _isatty(int file)
{
  (void)file;
  return 1;
}

int _lseek(int file, int ptr, int dir)
{
  (void)file;
  (void)ptr;
  (void)dir;
  return 0;
}

int _open(char *path, int flags, ...)
{
  (void)path;
  (void)flags;
  return -1;      /* 始终失败 */
}

int _wait(int *status)
{
  (void)status;
  errno = ECHILD;
  return -1;
}

int _unlink(char *name)
{
  (void)name;
  errno = ENOENT;
  return -1;
}

int _times(struct tms *buf)
{
  (void)buf;
  return -1;
}

int _stat(char *file, struct stat *st)
{
  (void)file;
  st->st_mode = S_IFCHR;
  return 0;
}

int _link(char *old, char *new)
{
  (void)old;
  (void)new;
  errno = EMLINK;
  return -1;
}

int _fork(void)
{
  errno = EAGAIN;
  return -1;
}

int _execve(char *name, char **argv, char **env)
{
  (void)name;
  (void)argv;
  (void)env;
  errno = ENOMEM;
  return -1;
}
