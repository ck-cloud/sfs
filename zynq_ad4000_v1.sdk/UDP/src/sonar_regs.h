#ifndef SONAR_REGS_H
#define SONAR_REGS_H

#include "xparameters.h"
#include "xil_types.h"

#define SONAR_AXI_BASEADDR       XPAR_SONAR_AXI_CTRL_0_BASEADDR
#define SONAR_REG_CTRL           0x00U
#define SONAR_REG_ADC_PERIOD     0x04U
#define SONAR_REG_AD5270_MAN     0x08U
#define SONAR_REG_TVG_RAM_WR     0x0CU
#define SONAR_REG_TX_SEQUENCE    0x10U
#define SONAR_REG_ABS_SAMPLE      0x14U

#define SONAR_TVG_POINT_COUNT    2667U
#define SONAR_TVG_ADDR_MAX       0x0FFFU
#define SONAR_AD5270_CODE_MIN    10U
#define SONAR_AD5270_CODE_MAX    1023U

#endif
