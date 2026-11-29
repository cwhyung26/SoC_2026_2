# W8 LAB03 — ILA로 SCL·SDA 읽기 (Cora Z7-07S + GY-521)

8주차 3교시(W8_S3) 실습 안내. 교재 본문은 [`../W8_S3_ILA_I2C.md`](../W8_S3_ILA_I2C.md)(제3장).

> **상태: 초안.** ILA 구성(슬롯·신호·깊이)은 LAB01 배치 빌드의 `.ltx`로 확인했다. ILA 캡처는 아직 보드에서 하지 않았다.

## 새 파일이 없다

LAB01의 하드웨어(`mpu_i2c`, System ILA 포함)와 `app_who`(`../LAB01/src/mpu_who_am_i.c`), `app_accel`(`../LAB02/src/mpu_accel.c`)을 그대로 쓴다. Vivado는 Hardware Manager만 연다.

- `Probes file`: `.../week8/vivado_prj/mpu_i2c/mpu_i2c.runs/impl_1/design_1_wrapper.ltx`
- `Program Device`는 누르지 않는다(Vitis `Run`이 이미 올렸다)

## ILA 신호

| 신호 | 뜻 |
|---|---|
| `scl_i`, `sda_i` | 선의 실제 값 (핀에서 읽은 것) — **이것을 읽는다** |
| `sda_t` | 0 = Zynq가 SDA를 끌어내림, 1 = 놓음 — ACK를 누가 보냈는지 구별 |
| `scl_t` | SCL 쪽 같은 신호 |
| `scl_o`, `sda_o` | 항상 0 |

- 깊이 65536 × 20 ns ≈ 1.3 ms. 100 kHz에서 비트 하나 ≈ 500샘플.
- 비트 값 = SCL이 High인 순간의 SDA. SCL High 중 SDA 1→0 = START/Sr, 0→1 = STOP.

## 캡처 요약

공통 트리거: `sda_i` = `F` **AND** `scl_i` = `1` (START), `Trigger position in window` = 1000.

| 캡처 | 프로그램 | 보이는 것 |
|---|---|---|
| 1. 쓰기 + 읽기 | `app_who` | 쓰기 덩어리 `S D0 A 6B A 00 A P` (SCL 27개), 읽기 덩어리 `S D0 A 75 A Sr D1 A 68 N P` (SCL 37개 = 36 + Sr 1) |
| 2. 가속도 6바이트 | `app_accel` | `S D0 A 3B A Sr D1 A XH A XL A YH A YL A ZH A ZL N P` 한 덩어리. `ZH`·`ZL`을 읽어 PuTTY의 `az`와 비교 |
| 3. 없는 주소 | `app_who`, `MPU_ADDR` = **0x69** | `S D2` 뒤 9번째 클럭에 `sda_i` = 1 (NACK) → 곧바로 P. 0x75는 나가지 않음 |

- ACK: 9번째 클럭에 `sda_t` = 1인데 `sda_i` = 0 → MPU6050이 끌어내렸다.
- MPU6050이 보내는 바이트(0x68, 가속도) 동안은 `sda_t`가 계속 1이다.
- 캡처 3 뒤에는 `MPU_ADDR`을 0x68로 되돌리고 다시 `Build`.

## 확인할 것 (보드에서)

- [ ] SCL 주기가 약 10 µs(500샘플)인지 — AXI IIC의 실제 SCL 주파수는 100 kHz보다 조금 낮게 나올 수 있다
- [ ] 캡처 1의 두 덩어리(쓰기 → 읽기)가 1.3 ms 창 안에 같이 들어오는지
- [ ] 캡처 3에서 NACK 뒤 `XIic_Send()`가 멈추지 않고 돌아와 1초마다 `I2C read failed`가 계속 찍히는지
