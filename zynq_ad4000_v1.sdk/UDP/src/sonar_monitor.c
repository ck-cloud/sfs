#include "sonar_monitor.h"
#include "sonar_fpga.h"
#include "sonar_fault.h"

#include "xil_printf.h"
#include "sleep.h"

static u32 previous_tx_sequence = 0U;
static u32 previous_abs_sample = 0U;

void sonar_monitor_init(void)
{
    previous_tx_sequence = sonar_fpga_get_tx_sequence();
    previous_abs_sample = sonar_fpga_get_abs_sample();
}

void sonar_monitor_poll(void)
{
    u32 tx_sequence = sonar_fpga_get_tx_sequence();
    u32 abs_sample = sonar_fpga_get_abs_sample();
    u32 tx_delta = tx_sequence - previous_tx_sequence;
    u32 sample_delta = abs_sample - previous_abs_sample;
    u32 faults = sonar_fault_get();

    xil_printf("[PS Monitor] TX sequence=%lu (+%lu), ABS samples=%lu (+%lu), faults=0x%08lx\r\n",
               (unsigned long)tx_sequence,
               (unsigned long)tx_delta,
               (unsigned long)abs_sample,
               (unsigned long)sample_delta,
               (unsigned long)faults);

    previous_tx_sequence = tx_sequence;
    previous_abs_sample = abs_sample;
    sleep(1);
}
