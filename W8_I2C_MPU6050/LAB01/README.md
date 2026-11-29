# W8 LAB01 — AXI IIC 하드웨어와 MPU6050 `WHO_AM_I` (Cora Z7-07S + GY-521)

8주차 1교시(W8_S1) 실습 파일. 교재 본문은 [`../W8_S1_I2C_MPU6050.md`](../W8_S1_I2C_MPU6050.md)(제1장).

> **상태: 초안.** `build_lab08_reference.tcl`을 Vivado 2023.2 배치 모드로 처음부터 끝까지 실행해 Bitstream·`.ltx`·`.xsa` 생성까지 확인했다. 그 `.xsa`로 Vitis 2023.2 Platform과 `app_who`·`app_accel`을 만들어 경고 없이 빌드되는 것까지 확인했다. GUI 화면 캡처와 보드·센서 동작은 아직 확인하지 않았다.

## 파일

```
LAB01/
├── xdc/cora_z7_07s_week08.xdc     # sw4·led4 8핀, 7주차와 같음 (I²C 핀은 보드 인터페이스가 넣는다)
├── src/mpu_who_am_i.c             # mpu_write()/mpu_read(), WHO_AM_I·PWR_MGMT_1
└── build_lab08_reference.tcl      # 1장 하드웨어를 한 번에 만드는 스크립트
```

## 배선 (보드 전원을 끄고)

| GY-521 | shield | FPGA 핀 |
|---|---|---|
| `VCC` | `3V3` | — |
| `GND` | `GND` | — |
| `SCL` | `SCL` (디지털 헤더 끝, 13 → G → A → SDA → **SCL**) | P16 (`CK_SCL`) |
| `SDA` | `SDA` | P15 (`CK_SDA`) |
| `AD0`, `INT`, `XDA`, `XCL` | 연결 안 함 | — |

- GY-521에 SDA/SCL 풀업 저항이 있으므로 따로 달지 않는다.
- `AD0`는 모듈 안에서 GND로 당겨져 있어 I²C 주소는 `0x68`.
- 스위치 4개(shield 10~13번)·LED 4개(2·4·6·8번)는 4~7주차 배선 그대로.

## 하드웨어 (`week8/vivado_prj/mpu_i2c`)

| 블록 | 역할 |
|---|---|
| `processing_system7_0` | PS. 보드 프리셋 그대로 (`M_AXI_GP0` 켜짐, `IRQ_F2P` 안 씀) |
| `ps7_0_axi_periph`, `rst_ps7_0_50M` | 자동 추가 |
| `axi_iic_0` | `IIC_BOARD_INTERFACE` = **`shield_i2c`**, 100 kHz, 7비트 주소. 주소 **`0x4160_0000`** |
| `axi_gpio_0` | 7주차와 같은 2채널(인터럽트 없음): 채널 1 입력 4비트 `gpio_io_i` → `sw4`, 채널 2 출력 4비트 `gpio2_io_o` → `led4`. 주소 **`0x4120_0000`** |
| `system_ila_0` | `SLOT_0_IIC` 1개(`axi_iic_0/IIC` ↔ `shield_i2c`), 깊이 **65536**, 클럭 `FCLK_CLK0` 50 MHz |

## Vitis

- 작업 공간 `.../week8/vitis_ws`, Platform `platform`, Application `app_who`(1장)·`app_accel`(2장)
- XSA: `.../week8/vivado_prj/mpu_i2c/design_1_wrapper.xsa`
- `xparameters.h`: `XPAR_AXI_IIC_0_BASEADDR 0x41600000`, `XPAR_AXI_GPIO_0_BASEADDR 0x41200000`

## `mpu_who_am_i.c`

I²C는 BSP의 저수준 함수 두 개(`xiic_l.h`)로 다룬다. 드라이버 인스턴스·초기화 없이 바로 부른다.

| 함수 | 만드는 I²C |
|---|---|
| `mpu_write(reg, val)` = `XIic_Send(IIC_BASE, 0x68, {reg, val}, 2, XIIC_STOP)` | S [D0] A [reg] A [val] A P |
| `mpu_read(reg, buf, len)` = `XIic_Send(.., &reg, 1, XIIC_REPEATED_START)` + `XIic_Recv(.., buf, len, XIIC_STOP)` | S [D0] A [reg] A Sr [D1] A [값 × len] N P |

| 순서 | 동작 | 기대 출력 |
|---|---|---|
| ① | `WHO_AM_I`(0x75) 읽기. 응답 없으면 LED 끄고 1초마다 다시 | `WHO_AM_I   = 0x68`, **LED 4개 켜짐** (`Xil_Out32(GPIO2_DATA, 0xF)`) |
| ② | `PWR_MGMT_1`(0x6B) 읽기 | `0x40` (전원을 켠 직후, SLEEP) |
| ③④ | `PWR_MGMT_1`에 0x00 쓰고 다시 읽기 | `0x00` |
| ⑤ | 1초마다 쓰기 1번 + 읽기 1번 (3장 ILA 캡처용). 0x68이면 LED 켬, 아니면 끔 | `who = 0x68` |

## `build_lab08_reference.tcl`

PowerShell이나 cmd에서 실행한다.

```
vivado -mode batch -source build_lab08_reference.tcl
```

1. `mpu_i2c` 프로젝트, PS(보드 프리셋), `axi_iic_0`(`shield_i2c`, 100 kHz), `axi_gpio_0`(입력 4 / 출력 4)
2. Connection Automation(`IIC` → `shield_i2c`, 두 `S_AXI`), 멤버 신호 Make External(`sw4`, `led4`)
3. `axi_iic_0/IIC` 인터페이스 선에 Debug → System ILA, 깊이 65536
4. XDC, Bitstream(+`.ltx`), `design_1_wrapper.xsa`

결과는 스크립트 옆 `build/`에 생긴다. 저장소처럼 한글 경로에 있으면 `C:/vivado_w8`에 빌드한다(`W8_BUILD_DIR`로 바꿀 수 있다).

## 확인한 것 (배치 빌드)

- 주소: `axi_iic_0` `0x41600000`, `axi_gpio_0` `0x41200000` (각 64K)
- 합성 후 I²C 포트 `shield_i2c_scl_io` = P16, `shield_i2c_sda_io` = P15. 미배정 포트 0개
- ILA: 슬롯 1(`SLOT_0_IIC`), 신호 6개(`scl_i/o/t`, `sda_i/o/t`), 깊이 65536
- `write_bitstream Complete!`, WNS +12.5 ns. Block RAM 14/50(28%) — 깊이 65536의 ILA가 대부분
- `.ltx`: `mpu_i2c.runs/impl_1/design_1_wrapper.ltx`
- 경고 `[PSU-1]`, `[PSU-2]`(DDR DQS 음수 지연)는 Cora 보드 프리셋에서 늘 나오는 것으로 무시한다
- Vitis: `xparameters.h`에 `XPAR_AXI_GPIO_0_IS_DUAL 0x1`. `app_who`, `app_accel` 경고 없이 빌드

## 참고 — `usleep`과 Private Timer

이 BSP에서 `sleep()`/`usleep()`은 CPU Private Timer(`0xF8F00600`)를 쓴다(`xtimer_config.h`의 `XSLEEPTIMER_IS_SCUTIMER`). 그리고 `XIic_Send()`는 버스가 바쁘면 내부에서 `usleep(100)`을 부른다(`XIic_WaitBusFree()`). 이번 주는 타이머 인터럽트를 쓰지 않으므로 상관없지만, 7주차 2장의 1 ms tick 스케줄러와 합칠 때는 같은 타이머를 두고 충돌한다.

## 다음 LAB

[`../LAB02/README.md`](../LAB02/README.md) — 같은 하드웨어·같은 Platform에서 가속도 6바이트 읽기, 스위치로 고른 축을 LED 막대로(제2장).
