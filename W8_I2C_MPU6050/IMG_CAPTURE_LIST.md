# 8주차 스크린샷 캡처 목록

본문은 아래 파일명을 참조한다. 개념도(`img/w8_system.svg`, `w8_i2c_frames.svg`, `w8_ila_i2c_byte.svg` — 그림 1-2, 1-3, 3-2)는 캡처하지 않는다.

4~7주차에 캡처한 화면(Block Automation, Make External, Address Editor, Debug 표시, HDL Wrapper, XDC 추가, Export, Vitis Platform·Application 생성, Hardware Manager 연결)은 다시 캡처하지 않는다.

2026-11-30에 Cora Z7-07S + GY-521(Pmod JA 윗줄)로 직접 실행해 캡처했다. 빨간 상자·글씨는 캡처 뒤에 덧그린 표시다. ILA 그림(3-4~3-7)의 바이트 표시는 같은 캡처를 CSV로 내보내 SCL 상승마다 SDA를 읽어 맞춘 위치다.

## 1교시 — [W8_S1_I2C_MPU6050.md](W8_S1_I2C_MPU6050.md) (제1장)

| 파일명 | 그림 | 담은 내용 | 상태 |
|---|---|---|---|
| `img/w8s1_01.png` | 그림 1-1 | **사진** — GY-521을 Pmod JA 윗줄에 꽂은 모습(VCC가 6번 3V3 쪽). LED 4개가 켜진 상태면 더 좋다 | 📷 대기 |
| `img/w8s1_02.png` | 그림 1-4 | New Project — `mpu_i2c`, `.../week8/vivado_prj` | ✅ |
| `img/w8s1_03.png` | 그림 1-5 | `axi_iic_0` Re-customize IP → `IP Configuration` 탭, 100 kHz / 7 bit | ✅ |
| `img/w8s1_04.png` | 그림 1-6 | Run Connection Automation — `IIC`의 `Select Board Part Interface`를 `shield_i2c` → `Custom` | ✅ |
| `img/w8s1_05.png` | 그림 1-7 | 완성 Block Design — `axi_iic_0`, `system_ila_0`, 바깥 포트 `iic_rtl`·`sw4`·`led4` | ✅ |
| `img/w8s1_06.png` | 그림 1-8 | PuTTY — USB 재연결 직후 `PWR_MGMT_1 = 0x40` → `0x00`, `who = 0x68` 반복 | ✅ |

## 2교시 — [W8_S2_Accelerometer.md](W8_S2_Accelerometer.md) (제2장)

| 파일명 | 그림 | 담은 내용 | 상태 |
|---|---|---|---|
| `img/w8s2_01.png` | 그림 2-1 | PuTTY — 평평(`ax` ≈ 1000 mg) → 옆으로(`ay`) → 앞뒤로(`az`) 기울임. `sel = 1` 상태 | ✅ (스위치 바꾸는 줄은 없음) |

## 3교시 — [W8_S3_ILA_I2C.md](W8_S3_ILA_I2C.md) (제3장)

| 파일명 | 그림 | 담은 내용 | 상태 |
|---|---|---|---|
| `img/w8s3_01.png` | 그림 3-1 | Waveform 창의 신호 6개, 남길 `scl_i`·`sda_i`·`sda_t` 표시 | ✅ |
| `img/w8s3_02.png` | 그림 3-3 | Trigger Setup — `sda_i` = `F`, `scl_i` = `1` | ✅ |
| `img/w8s3_03.png` | 그림 3-4 | 캡처 1 전체 — 쓰기 트랜잭션 / 읽기 트랜잭션, 사이 약 5 µs. S·Sr·P(빨간 선), 9번째 클럭 A·N(파란 상자) 표시 | ✅ |
| `img/w8s3_07.png` | 그림 3-5 | 캡처 1 쓰기 트랜잭션 첫 바이트 확대 — START, 8비트 0xD0, ACK(`sda_t` = 1, `sda_i` = 0), 마커 간격 4,034샘플 | ✅ |
| `img/w8s3_04.png` | 그림 3-6 | 캡처 1 읽기 트랜잭션 확대 — Sr, 0xD1, A, 슬레이브 송신 0x68(`sda_t` = 1, 주황 구간), N, P 구간 표시와 비트 값 | ✅ |
| `img/w8s3_08.png` | 그림 3-7 | 캡처 1 시간 측정 — 마커 24,499 → 44,256, 읽기 Δ 19,757샘플(395 µs), 쓰기 약 287 µs, 전체 약 686 µs | ✅ |
| `img/w8s3_05.png` | 그림 3-8 | 캡처 2 — S D0 3B Sr D1 + 6바이트(42 4C FF 4C 01 64) + P. 슬레이브 ACK(파란)·마스터 ACK(주황)·NACK, 전체 S→P 약 845 µs 표시 | ✅ |
| `img/w8s3_09.png` | 그림 3-9 | 캡처 2 구간 1 — S, 0xD0, 0x3B, Sr, 0xD1, 슬레이브 ACK × 3, 비트 값 | ✅ |
| `img/w8s3_10.png` | 그림 3-10 | 캡처 2 구간 2 — 데이터 6바이트(슬레이브 송신, 주황), 마스터 ACK × 5, NACK, P, 비트 값 | ✅ |
| `img/w8s3_06.png` | 그림 3-11 | 캡처 3 — 주소 0x69 → 0xD2, 9번째 클럭 NACK, P | ✅ |

## 보드에서 확인한 것

- 캡처 1: 쓰기(S→P 약 286 µs)와 읽기(S→P 약 392 µs)가 1.3 ms 창 안에 같이 들어온다. 둘 사이는 약 5 µs.
- SCL 한 주기 503샘플 = 10.06 µs(약 99.4 kHz).
- 캡처 3: NACK 이후에도 `XIic_Send()`가 정상 반환하며 PuTTY에 1초 주기로 `I2C read failed`가 출력된다.
- Hardware Manager의 신호 이름은 `design_1_i/system_ila_0/inst/SLOT_0_IIC_scl_i_1` 형식이다(본문 3.1.2절에 반영).
- GUI의 Run Connection Automation은 `IIC`를 `shield_i2c`로 기본 선택한다 → `Custom`으로 바꾸도록 본문 1.6절에 반영.
