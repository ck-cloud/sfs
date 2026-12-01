#ifndef SONAR_CONFIG_H
#define SONAR_CONFIG_H

#include "xil_types.h"

typedef struct {
    u32 tvg_curve_type;
    u16 tvg_fixed_code;
} sonar_config_t;

void sonar_config_load_defaults(sonar_config_t *config);
int sonar_config_validate(const sonar_config_t *config);

#endif
