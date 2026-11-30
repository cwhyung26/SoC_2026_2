/*
 * mpu_who_am_i.c - W8 chapter 1: WHO_AM_I check and SLEEP release on the MPU6050
 *
 *   1. read  WHO_AM_I   (0x75)  -> 0x68 identifies the MPU6050
 *   2. read  PWR_MGMT_1 (0x6B)  -> 0x40 after power-up (SLEEP bit = 1)
 *   3. write PWR_MGMT_1 = 0x00  -> clear SLEEP
 *   4. read  PWR_MGMT_1 again   -> read-back 0x00 verifies the write
 *   5. every second: write PWR_MGMT_1, read WHO_AM_I (chapter 3 captures this)
 *
 *   led4: all on (0xF) while WHO_AM_I reads 0x68, all off on NACK
 */
#include "xparameters.h"
#include "xiic_l.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "sleep.h"

#define IIC_BASE    XPAR_AXI_IIC_0_BASEADDR
#define GPIO2_DATA  (XPAR_AXI_GPIO_0_BASEADDR + 0x008)    /* channel 2 = led4 */

#define MPU_ADDR    0x68    /* 7-bit I2C address of the MPU6050 (AD0 = 0) */

#define PWR_MGMT_1  0x6B    /* power management, bit 6 = SLEEP */
#define WHO_AM_I    0x75    /* device ID, fixed 0x68 */

/* write one byte (val) into register reg. returns 2 on success. */
int mpu_write(u8 reg, u8 val)
{
    u8 buf[2];

    buf[0] = reg;                 /* 1st byte: register address */
    buf[1] = val;                 /* 2nd byte: value to store   */
    return XIic_Send(IIC_BASE, MPU_ADDR, buf, 2, XIIC_STOP);
}

/* read len bytes starting at register reg into buf. returns len on success. */
int mpu_read(u8 reg, u8 *buf, int len)
{
    int n;

    n = XIic_Send(IIC_BASE, MPU_ADDR, &reg, 1, XIIC_REPEATED_START);
    if (n != 1) {
        return 0;                 /* address NACK: no slave at MPU_ADDR */
    }
    return XIic_Recv(IIC_BASE, MPU_ADDR, buf, len, XIIC_STOP);
}

int main(void)
{
    u8 who = 0;
    u8 pwr = 0;

    xil_printf("\n\r=== W8 LAB01 : MPU6050 WHO_AM_I ===\n\r");

    while (mpu_read(WHO_AM_I, &who, 1) != 1) {    /* NACK: retry after 1 s */
        Xil_Out32(GPIO2_DATA, 0x0);                /* LEDs off */
        xil_printf("I2C read failed - check wiring (SCL, SDA, 3.3V, GND)\n\r");
        sleep(1);
    }
    xil_printf("WHO_AM_I   = 0x%02x\n\r", who);
    if (who == 0x68) {
        Xil_Out32(GPIO2_DATA, 0xF);                /* device identified: all LEDs on */
    }

    mpu_read(PWR_MGMT_1, &pwr, 1);
    xil_printf("PWR_MGMT_1 = 0x%02x (before write)\n\r", pwr);

    mpu_write(PWR_MGMT_1, 0x00);
    mpu_read(PWR_MGMT_1, &pwr, 1);
    xil_printf("PWR_MGMT_1 = 0x%02x (after write 0x00)\n\r", pwr);

    while (1) {
        sleep(1);
        mpu_write(PWR_MGMT_1, 0x00);      /* 3.3: ILA capture - write */
        who = 0;
        mpu_read(WHO_AM_I, &who, 1);      /* 3.3: ILA capture - read  */
        if (who == 0x68) {
            Xil_Out32(GPIO2_DATA, 0xF);
        } else {
            Xil_Out32(GPIO2_DATA, 0x0);    /* transaction failed */
        }
        xil_printf("who = 0x%02x\n\r", who);
    }
    return 0;
}
