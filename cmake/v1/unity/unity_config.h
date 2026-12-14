#ifndef UNITY_CONFIG_H
#define UNITY_CONFIG_H

#include "uart.h"

#define UNITY_OUTPUT_CHAR(a)    ((void)uart_put_byte((unsigned char)(a)))
#define UNITY_OUTPUT_START()    uart_init()

#endif /* UNITY_CONFIG_H */
