#include "sonar_config.h"
#include "sonar_regs.h"

void sonar_config_load_defaults(sonar_config_t *config)
{
    if (config == 0) {
        return;
    }

    config->tvg_curve_type = 1U;
    config->tvg_fixed_code = 512U;
}

int sonar_config_validate(const sonar_config_t *config)
{
    if (config == 0) {
        return -1;
    }

    if ((config->tvg_curve_type < 1U) ||
        (config->tvg_curve_type > 3U)) {
        return -1;
    }

    if ((config->tvg_fixed_code < SONAR_AD5270_CODE_MIN) ||
        (config->tvg_fixed_code > SONAR_AD5270_CODE_MAX)) {
        return -1;
    }

    return 0;
}
