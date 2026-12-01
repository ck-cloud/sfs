#ifndef SONAR_FAULT_H
#define SONAR_FAULT_H

#include "xil_types.h"

#define SONAR_FAULT_CONFIG_INVALID  (1U << 0)
#define SONAR_FAULT_FPGA_INIT       (1U << 1)
#define SONAR_FAULT_TVG_LOAD        (1U << 2)

void sonar_fault_set(u32 fault_mask);
u32 sonar_fault_get(void);
void sonar_fault_clear(void);

#endif
