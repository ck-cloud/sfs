#include "xil_printf.h"
#include "sleep.h"
#include "sonar_config.h"
#include "sonar_fault.h"
#include "sonar_fpga.h"
#include "sonar_monitor.h"
#include "sonar_tvg.h"

int main(void)
{
    sonar_config_t config;

    xil_printf("\r\n========================================\r\n");
    xil_printf("   Zynq Sonar PS Supervisor Started\r\n");
    xil_printf("========================================\r\n");

    sonar_fault_clear();
    sonar_config_load_defaults(&config);

    if (sonar_config_validate(&config) != 0) {
        sonar_fault_set(SONAR_FAULT_CONFIG_INVALID);
        xil_printf("[FAULT] Default sonar configuration is invalid.\r\n");
    }

    if (sonar_fpga_init() != 0) {
        sonar_fault_set(SONAR_FAULT_FPGA_INIT);
        xil_printf("[FAULT] FPGA AXI control interface initialization failed.\r\n");
    } else if (sonar_config_validate(&config) == 0) {
        if (sonar_tvg_load_table(&config) != 0) {
            sonar_fault_set(SONAR_FAULT_TVG_LOAD);
            xil_printf("[FAULT] TVG table loading failed.\r\n");
        }
    }

    /* PC is the sole runtime controller through the PL UDP parser. */
    sonar_fpga_release_ps_control();
    xil_printf("[PS] CTRL=0: runtime control released to PC UDP.\r\n");
    xil_printf("[PS] PS does not forward ADC samples or run real-time DSP.\r\n");

    sonar_monitor_init();
    while (1) {
        sonar_monitor_poll();
    }

    return 0;
}
