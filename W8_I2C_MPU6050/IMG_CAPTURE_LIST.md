# 8주차 스크린샷 캡처 목록

본문은 아래 파일명을 이미 참조하도록 작성되어 있다. 캡처해서 `img/`에 이 이름으로 저장하고, 본문 캡션 끝의 **`📷 *캡처 대기*`** 표시를 지우면 된다. 파일명에 설명을 붙여 넣어 주면 그 내용에 맞춰 이름을 바꾸고 위치를 잡는다.

개념도(`img/w8_system.svg`, `w8_i2c_frames.svg`, `w8_ila_i2c_byte.svg` — 그림 1-2, 1-3, 3-2)는 이미 들어 있으므로 캡처하지 않는다.

4~7주차에 캡처한 화면(Block Automation, Make External, Address Editor, Debug 표시, HDL Wrapper, XDC 추가, Export, Vitis Platform·Application 생성, Hardware Manager 연결)은 다시 캡처하지 않는다. **이번 주에 처음 나오거나 내용이 달라지는 화면과 결과만** 캡처한다.

## 1교시 — [W8_S1_I2C_MPU6050.md](W8_S1_I2C_MPU6050.md) (제1장)

| 파일명 | 그림 | 담을 내용 | 상태 |
|---|---|---|---|
| `img/w8s1_01.png` | 그림 1-1 | 사진 — GY-521 모듈과 shield 배선(VCC·GND·SCL·SDA 4선). SCL·SDA 핀 위치가 보이게 | 📷 |
| `img/w8s1_02.png` | 그림 1-4 | New Project — `mpu_i2c`, 위치 `…/week8/vivado_prj` | 📷 |
| `img/w8s1_03.png` | 그림 1-5 | `axi_iic_0` `Re-customize IP` → `Board` 탭, `IIC` = `shield_i2c` | 📷 |
| `img/w8s1_04.png` | 그림 1-6 | Run Connection Automation — `axi_iic_0`의 `IIC`(`shield_i2c`)와 두 `S_AXI` 체크, `axi_gpio_0`의 `GPIO`·`GPIO2`는 체크 안 함 | 📷 |
| `img/w8s1_05.png` | 그림 1-7 | `system_ila_0`(`SLOT_0_IIC`)까지 들어간 완성 Block Design, 바깥 포트 `shield_i2c`·`sw4`·`led4` | 📷 |
| `img/w8s1_06.png` | 그림 1-8 | PuTTY — `WHO_AM_I = 0x68`, `PWR_MGMT_1 = 0x40` → `0x00`, `who = 0x68` 반복. **USB를 뽑았다 꽂은 직후** 실행해야 0x40이 보인다. (이때 LED 4개가 켜져 있어야 한다) | 📷 |

## 2교시 — [W8_S2_Accelerometer.md](W8_S2_Accelerometer.md) (제2장)

| 파일명 | 그림 | 담을 내용 | 상태 |
|---|---|---|---|
| `img/w8s2_01.png` | 그림 2-1 | PuTTY — 평평할 때(az ≈ 1000 mg) 몇 줄 + 기울였을 때 몇 줄. 스위치를 바꿔 `sel` 값이 달라지는 줄도 보이게 | 📷 |

## 3교시 — [W8_S3_ILA_I2C.md](W8_S3_ILA_I2C.md) (제3장)

| 파일명 | 그림 | 담을 내용 | 상태 |
|---|---|---|---|
| `img/w8s3_01.png` | 그림 3-1 | Hardware Manager Waveform 창 — `slot_0` 아래 `scl_i`, `sda_i`, `sda_t` 등 신호 이름이 보이게 | 📷 |
| `img/w8s3_02.png` | 그림 3-3 | Trigger Setup — `sda_i` = `F`, `scl_i` = `1`, `Global AND` | 📷 |
| `img/w8s3_03.png` | 그림 3-4 | 캡처 1 `Zoom Fit` — 쓰기 덩어리와 읽기 덩어리 두 개 | 📷 |
| `img/w8s3_04.png` | 그림 3-5 | 캡처 1 읽기 덩어리 확대 — Sr과 MPU6050이 보낸 0x68(`sda_t` = 1 구간) | 📷 |
| `img/w8s3_05.png` | 그림 3-6 | 캡처 2 — 가속도 6바이트 읽기 한 덩어리 | 📷 |
| `img/w8s3_06.png` | 그림 3-7 | 캡처 3 — 주소 0x69, 9번째 클럭 NACK 후 STOP | 📷 |

## 보드에서 함께 확인할 것

- 3장 캡처 1: 쓰기 덩어리와 읽기 덩어리 사이 간격 — 두 덩어리가 1.3 ms 창 안에 같이 들어오는지. 안 들어오면 본문 3.3절에서 `Trigger position`을 바꾸거나 캡처를 둘로 나눈다.
- 3장 캡처 3: NACK 뒤에도 `XIic_Send()`가 돌아와 PuTTY에 `I2C read failed`가 1초마다 계속 찍히는지.
- Hardware Manager에서 `slot_0`의 신호 이름이 본문 표(`scl_i`, `sda_i`, `sda_t` …)와 같은 모양으로 보이는지.
