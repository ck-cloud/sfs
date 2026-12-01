#include "sonar_tvg.h"
#include "sonar_fpga.h"
#include "sonar_regs.h"

#include "xil_printf.h"

static u16 sonar_tvg_get_code(u32 address, const sonar_config_t *config)
{
    u32 code;

    if (config->tvg_curve_type == 1U) {
        /* Keep the original firmware calibration equation unchanged. */
        code = 20U + ((address * 980U) / SONAR_TVG_POINT_COUNT);
    } else if (config->tvg_curve_type == 2U) {
        if      (address < 500U)  code = 50U;
        else if (address < 1000U) code = 250U;
        else if (address < 1500U) code = 500U;
        else if (address < 2000U) code = 800U;
        else                      code = 1000U;
    } else {
        code = config->tvg_fixed_code;
    }

    if (code < SONAR_AD5270_CODE_MIN) {
        code = SONAR_AD5270_CODE_MIN;
    }
    if (code > SONAR_AD5270_CODE_MAX) {
        code = SONAR_AD5270_CODE_MAX;
    }

    return (u16)code;
}

int sonar_tvg_load_table(const sonar_config_t *config)
{
    u32 address;
    u16 code;

    if (sonar_config_validate(config) != 0) {
        return -1;
    }

    xil_printf("Loading TVG curve type %lu into FPGA BRAM...\r\n",
               (unsigned long)config->tvg_curve_type);

    for (address = 0U; address < SONAR_TVG_POINT_COUNT; ++address) {
        code = sonar_tvg_get_code(address, config);
        if (sonar_fpga_write_tvg_point((u16)address, code) != 0) {
            xil_printf("TVG write rejected at address %lu\r\n",
                       (unsigned long)address);
            return -1;
        }
    }

    xil_printf("TVG table load completed: %u points (write requests issued).\r\n",
               (unsigned int)SONAR_TVG_POINT_COUNT);
    return 0;
}
