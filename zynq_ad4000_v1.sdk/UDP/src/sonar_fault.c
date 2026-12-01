#include "sonar_fault.h"

static volatile u32 sonar_fault_flags = 0U;

void sonar_fault_set(u32 fault_mask)
{
    sonar_fault_flags |= fault_mask;
}

u32 sonar_fault_get(void)
{
    return sonar_fault_flags;
}

void sonar_fault_clear(void)
{
    sonar_fault_flags = 0U;
}
