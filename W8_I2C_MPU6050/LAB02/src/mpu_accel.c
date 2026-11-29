/*
 * mpu_accel.c - W8 chapter 2: read the accelerometer, show one axis on led4
 *
 *   every 100 ms: read 6 bytes from ACCEL_XOUT_H (0x3B)
 *                 -> ax, ay, az (16-bit signed, 16384 = 1 g)
 *                 -> print raw and milli-g
 *                 -> sw4[1:0] picks the axis (0 = X, 1 = Y, 2 = Z, 3 = none)
 *                 -> led4 shows the size of that axis as a bar (0 ~ 4 LEDs)
 */
#include "xparameters.h"
#include "xiic_l.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "sleep.h"

#define IIC_BASE      XPAR_AXI_IIC_0_BASEADDR
#define GPIO_DATA     (XPAR_AXI_GPIO_0_BASEADDR + 0x000)   /* channel 1 = sw4  */
#define GPIO2_DATA    (XPAR_AXI_GPIO_0_BASEADDR + 0x008)   /* channel 2 = led4 */

#define MPU_ADDR      0x68

#define PWR_MGMT_1    0x6B
#define ACCEL_CONFIG  0x1C    /* 0x00 = +-2 g  -> 16384 per g */
#define ACCEL_XOUT_H  0x3B    /* 0x3B..0x40 : XH XL YH YL ZH ZL */
#define WHO_AM_I      0x75

int mpu_write(u8 reg, u8 val)
{
    u8 buf[2];

    buf[0] = reg;
    buf[1] = val;
    return XIic_Send(IIC_BASE, MPU_ADDR, buf, 2, XIIC_STOP);
}

int mpu_read(u8 reg, u8 *buf, int len)
{
    int n;

    n = XIic_Send(IIC_BASE, MPU_ADDR, &reg, 1, XIIC_REPEATED_START);
    if (n != 1) {
        return 0;
    }
    return XIic_Recv(IIC_BASE, MPU_ADDR, buf, len, XIIC_STOP);
}

int main(void)
{
    u8  who = 0;
    u8  d[6];
    s16 ax, ay, az;
    u32 sel, led;
    int v;

    xil_printf("\n\r=== W8 LAB02 : MPU6050 accelerometer ===\n\r");

    if (mpu_read(WHO_AM_I, &who, 1) != 1 || who != 0x68) {
        xil_printf("MPU6050 not found (WHO_AM_I = 0x%02x)\n\r", who);
        return 0;
    }
    mpu_write(PWR_MGMT_1, 0x00);          /* wake up             */
    mpu_write(ACCEL_CONFIG, 0x00);        /* +-2 g               */
    usleep(100000);                       /* let it settle 100 ms */

    while (1) {
        mpu_read(ACCEL_XOUT_H, d, 6);

        ax = (s16)((d[0] << 8) | d[1]);   /* high byte first */
        ay = (s16)((d[2] << 8) | d[3]);
        az = (s16)((d[4] << 8) | d[5]);

        sel = Xil_In32(GPIO_DATA) & 0x3;  /* sw4[1:0] */

        v = 0;
        if (sel == 0) v = ax;
        if (sel == 1) v = ay;
        if (sel == 2) v = az;
        if (v < 0) v = -v;                /* size only, sign does not matter */

        led = 0x0;
        if (v >  4096) led = 0x1;         /* > 0.25 g */
        if (v >  8192) led = 0x3;         /* > 0.5  g */
        if (v > 12288) led = 0x7;         /* > 0.75 g */
        if (v > 15000) led = 0xF;         /* about 1 g */
        Xil_Out32(GPIO2_DATA, led);

        xil_printf("sel = %d  ax = %6d (%5d mg)  ay = %6d (%5d mg)  az = %6d (%5d mg)\n\r",
                   sel,
                   ax, ax * 1000 / 16384,
                   ay, ay * 1000 / 16384,
                   az, az * 1000 / 16384);

        usleep(100000);                   /* 100 ms */
    }
    return 0;
}
