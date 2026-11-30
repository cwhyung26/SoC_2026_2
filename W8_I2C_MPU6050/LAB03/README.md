# W8 LAB03 — ILA를 이용한 I²C 파형 분석 (Cora Z7-07S + GY-521)

8주차 3교시(W8_S3) 실습 안내. 교재 본문은 [`../W8_S3_ILA_I2C.md`](../W8_S3_ILA_I2C.md)(제3장).

> **상태: 보드 확인.** Cora Z7-07S + GY-521(Pmod JA)에서 캡처 1~3을 수행했다.

## 추가 파일 없음

LAB01의 하드웨어(`mpu_i2c`, System ILA 포함)와 `app_who`(`../LAB01/src/mpu_who_am_i.c`), `app_accel`(`../LAB02/src/mpu_accel.c`)을 그대로 사용한다. Vivado는 Hardware Manager만 사용한다.

- `Probes file`: `.../week8/vivado_prj/mpu_i2c/mpu_i2c.runs/impl_1/design_1_wrapper.ltx`
- `Program Device`는 실행하지 않는다(PL은 Vitis `Run`에서 구성됨)

## ILA 신호

| 신호 | 의미 |
|---|---|
| `scl_i`, `sda_i` | 핀의 실제 레벨(IOBUF 입력) — **판독 대상** |
| `sda_t` | 0 = 마스터가 SDA를 Low 구동, 1 = 출력 해제(High-Z) — ACK 송신 주체 판별 |
| `scl_t` | SCL 출력 버퍼 3상 제어 |
| `scl_o`, `sda_o` | 상수 0 |

- 깊이 65536 × 20 ns ≈ 1.3 ms. SCL 100 kHz에서 1비트 ≈ 500샘플.
- 비트 값 = SCL High 구간의 SDA 레벨. SCL High 중 SDA 1→0 = START/Sr, 0→1 = STOP.

## 캡처 요약

공통 트리거: `sda_i` = `F` **AND** `scl_i` = `1` (START), `Trigger position in window` = 1000.

| 캡처 | 프로그램 | 관측 내용 |
|---|---|---|
| 1. 쓰기 + 읽기 | `app_who` | 쓰기 트랜잭션 `S D0 A 6B A 00 A P` (SCL 상승 28 = 27 + P 앞 1), 읽기 트랜잭션 `S D0 A 75 A Sr D1 A 68 N P` (38 = 36 + Sr 앞 1 + P 앞 1). 트랜잭션 간격 약 5 µs |
| 2. 가속도 6바이트 | `app_accel` | `S D0 A 3B A Sr D1 A XH A XL A YH A YL A ZH A ZL N P` 단일 트랜잭션(약 845 µs). `XH`·`XL`을 판독해 PuTTY의 `ax`와 대조(수직 장착이므로 수평 상태에서 `ax` ≈ 1 g) |
| 3. 잘못된 주소 | `app_who`, `MPU_ADDR` = **0x69** | `S D2` 뒤 9번째 클럭에 `sda_i` = 1 (NACK) → 직후 P. 0x75는 송신되지 않음 |

- ACK: 9번째 클럭에 `sda_t` = 1인데 `sda_i` = 0 → 슬레이브(MPU6050)가 SDA를 Low 구동.
- 슬레이브 송신 바이트(0x68, 가속도) 구간에서 `sda_t`는 1을 유지한다.
- 캡처 3 이후 `MPU_ADDR`을 0x68로 복원하고 다시 `Build`.

## 보드 검증 결과 (2026-11-30)

- [x] SCL 주기 503샘플 = 10.06 µs (약 99.4 kHz)
- [x] 캡처 1의 두 트랜잭션이 1.31 ms 캡처 창에 모두 포함됨 (쓰기 S→P 약 286 µs, 읽기 S→P 약 392 µs)
- [x] 캡처 2에서 읽은 6바이트 `42 14 FF 4C 01 94` → `ax` = 16916, PuTTY 출력과 일치
- [x] 캡처 3: `S D2 N P`, 약 105 µs. NACK 뒤 `XIic_Send()`가 정상 반환하며 1초 주기로 `I2C read failed` 출력
- 신호 이름은 Hardware Manager에서 `design_1_i/system_ila_0/inst/SLOT_0_IIC_scl_i_1` 형식이다
