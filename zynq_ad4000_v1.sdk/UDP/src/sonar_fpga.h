#ifndef SONAR_FPGA_H
#define SONAR_FPGA_H

#include "xil_types.h"

int sonar_fpga_init(void);
u32 sonar_fpga_read_reg(u32 offset);
void sonar_fpga_write_reg(u32 offset, u32 value);
u32 sonar_fpga_get_tx_sequence(void);
u32 sonar_fpga_get_abs_sample(void);
int sonar_fpga_write_tvg_point(u16 address, u16 code);
void sonar_fpga_release_ps_control(void);

#endif
