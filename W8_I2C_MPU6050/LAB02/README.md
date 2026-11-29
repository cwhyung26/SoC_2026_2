# W8 LAB02 — MPU6050 가속도와 LED 막대 (Cora Z7-07S + GY-521)

8주차 2교시(W8_S2) 실습 파일. 교재 본문은 [`../W8_S2_Accelerometer.md`](../W8_S2_Accelerometer.md)(제2장).

> **상태: 초안.** LAB01 배치 빌드의 Platform으로 `app_accel`이 경고 없이 빌드되는 것까지 확인했다. 보드·센서 동작은 아직 확인하지 않았다.

## 파일

```
LAB02/
└── src/mpu_accel.c     # 0x3B부터 6바이트 → ax, ay, az → milli-g, sw4로 고른 축 → led4 막대
```

Vivado 작업이 없다. LAB01의 `mpu_i2c` 하드웨어와 `platform`에 Application **`app_accel`** 만 추가한다.

## 레지스터

| 번호 | 이름 | 값 / 뜻 |
|---|---|---|
| `0x6B` | `PWR_MGMT_1` | 0x00 쓰기 = 깨우기 |
| `0x1C` | `ACCEL_CONFIG` | 0x00 = ±2 g → **1 g = 16384** |
| `0x3B`~`0x40` | `ACCEL_XOUT_H` … `ACCEL_ZOUT_L` | XH XL YH YL ZH ZL |
| `0x75` | `WHO_AM_I` | 0x68 확인 |

## `mpu_accel.c`

| 단계 | 코드 |
|---|---|
| 연결 확인 | `mpu_read(WHO_AM_I, &who, 1)` → 0x68이 아니면 종료 |
| 초기화 | `mpu_write(PWR_MGMT_1, 0x00)`, `mpu_write(ACCEL_CONFIG, 0x00)`, `usleep(100000)` |
| 읽기 (100 ms마다) | `mpu_read(ACCEL_XOUT_H, d, 6)` — 연속 읽기 한 번 |
| 합치기 | `ax = (s16)((d[0] << 8) | d[1])` (Y, Z도 같은 모양) |
| 환산 | `ax * 1000 / 16384` → milli-g (곱하기 먼저) |
| 축 고르기 | `sel = Xil_In32(GPIO_DATA) & 0x3` (`sw4[1:0]`) → 0 X, 1 Y, 2 Z, 3 없음. `v`(int)에 담고 `if (v < 0) v = -v` |
| LED 막대 | `v` > 4096 → 0x1, > 8192 → 0x3, > 12288 → 0x7, > 15000 → 0xF (0.25·0.5·0.75·약 1 g). `Xil_Out32(GPIO2_DATA, led)` |

`mpu_write()`·`mpu_read()`는 LAB01과 같다.

## 기대 결과

| 자세 | ax | ay | az | LED (`sel` = 0 X / 2 Z) |
|---|---|---|---|---|
| 평평하게 | ≈ 0 mg | ≈ 0 mg | ≈ +1000 mg | X: 0개 / Z: 4개 |
| X 방향으로 30°쯤 | ≈ ±500 mg | | ≈ 870 mg | X: 2개 / Z: 3개 |
| 뒤집기 | ≈ 0 | ≈ 0 | ≈ −1000 mg | X: 0개 / Z: 4개 (부호를 버림) |

- 스위치는 올리면 1이다. 둘 다 올리면 `sel = 3`이라 LED가 모두 꺼진다. PuTTY 줄 앞의 `sel`로 확인한다.
- 센서마다 수십 mg의 오프셋이 있다. X·Y의 + 방향은 GY-521에 인쇄된 화살표 방향이며, 모듈을 꽂은 방향에 따라 보드 기준으로 달라진다.

## 실험 (본문 2.8절)

1. `ACCEL_CONFIG`를 0x08(±4 g)로 → 원래 값이 절반(1 g = 8192), 16384로 나눈 mg는 틀리게 나온다.
2. `PWR_MGMT_1` 쓰기를 빼고 **USB를 뽑았다 꽂은 뒤** 실행 → 세 축 모두 0.

## 다음 LAB

[`../LAB03/README.md`](../LAB03/README.md) — ILA로 SCL·SDA 읽기(제3장).
