# W8 LAB02 — MPU6050 가속도 데이터와 LED 레벨 표시 (Cora Z7-07S + GY-521)

8주차 2교시(W8_S2) 실습 파일. 교재 본문은 [`../W8_S2_Accelerometer.md`](../W8_S2_Accelerometer.md)(제2장).

> **상태: 보드 확인.** LAB01(Pmod JA) Platform으로 `app_accel`을 빌드해 Cora Z7-07S + GY-521에서 실행했다.

## 파일

```
LAB02/
└── src/mpu_accel.c     # 0x3B부터 6바이트 → ax, ay, az → milli-g, sw4로 선택한 축 → led4 레벨 표시
```

Vivado 작업 없음. LAB01의 `mpu_i2c` 하드웨어와 `platform`에 Application **`app_accel`** 만 추가한다.

## 레지스터

| 번호 | 이름 | 값 / 의미 |
|---|---|---|
| `0x6B` | `PWR_MGMT_1` | 0x00 쓰기 = SLEEP 해제 |
| `0x1C` | `ACCEL_CONFIG` | 0x00 = ±2 g → **1 g = 16384** |
| `0x3B`~`0x40` | `ACCEL_XOUT_H` … `ACCEL_ZOUT_L` | XH XL YH YL ZH ZL |
| `0x75` | `WHO_AM_I` | 장치 식별 (0x68) |

## `mpu_accel.c`

| 단계 | 코드 |
|---|---|
| 장치 식별 | `mpu_read(WHO_AM_I, &who, 1)` → 0x68이 아니면 종료 |
| 초기화 | `mpu_write(PWR_MGMT_1, 0x00)`, `mpu_write(ACCEL_CONFIG, 0x00)`, `usleep(100000)` |
| 읽기 (100 ms마다) | `mpu_read(ACCEL_XOUT_H, d, 6)` — 버스트 읽기 1회 |
| 바이트 결합 | `ax = (s16)((d[0] << 8) | d[1])` (Y, Z도 동일 연산) |
| 단위 변환 | `ax * 1000 / 16384` → milli-g (곱셈 선행) |
| 축 선택 | `sel = Xil_In32(GPIO_DATA) & 0x3` (`sw4[1:0]`) → 0 X, 1 Y, 2 Z, 3 없음. `v`(int)에 저장 후 `if (v < 0) v = -v` |
| LED 레벨 | `v` > 4096 → 0x1, > 8192 → 0x3, > 12288 → 0x7, > 15000 → 0xF (0.25·0.5·0.75·약 1 g). `Xil_Out32(GPIO2_DATA, led)` |

`mpu_write()`·`mpu_read()`는 LAB01과 동일하다.

## 기대 결과

GY-521이 Pmod JA에 **수직 장착**되므로, 보드 수평 상태에서 중력이 X축에 인가된다.

| 자세 | ax | ay | az | LED (`sel` = 0 X) |
|---|---|---|---|---|
| 수평 | ≈ +1000 mg | ≈ 0 mg | ≈ 0 mg | 4개 |
| 측면 경사 | 감소 | ± 수백 mg | ≈ 0 | 감소 |
| 전후 경사 | 감소 | ≈ 0 | ± 수백 mg | 감소 |
| 상하 반전 | ≈ −1000 mg | ≈ 0 | ≈ 0 | 4개 (절댓값 표시) |

실측값(수평): `ax = 16884 (1030 mg)  ay = -440 (-26 mg)  az = 1692 (103 mg)`. 측면 경사 시 `ay`가 약 ±800 mg, 전후 경사 시 `az`가 약 −700 mg까지 변화함을 확인했다.

- 스위치 상단 위치 = 1. 두 스위치 모두 상단이면 `sel = 3`으로 LED 전체 소등. PuTTY 출력의 `sel` 필드로 확인한다.
- 센서 개체별 오프셋은 수십~100 mg이다. Y·Z의 + 방향은 모듈 실크 표시와 장착 방향으로 결정된다.

## 실험 (본문 2.8절)

1. `ACCEL_CONFIG`를 0x08(±4 g)로 → 원시값이 1/2(8192 LSB/g)로 감소, 16384로 환산한 mg 값은 오류.
2. `PWR_MGMT_1` 기록을 제거하고 **USB 분리·재연결(전원 재인가)** 후 실행 → 세 축 모두 0.

## 다음 LAB

[`../LAB03/README.md`](../LAB03/README.md) — ILA를 이용한 I²C 파형 분석(제3장).
