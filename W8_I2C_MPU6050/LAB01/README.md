# W8 LAB01 — AXI IIC 하드웨어와 MPU6050 `WHO_AM_I` (Cora Z7-07S + GY-521)

8주차 1교시(W8_S1) 실습 파일. 교재 본문은 [`../W8_S1_I2C_MPU6050.md`](../W8_S1_I2C_MPU6050.md)(제1장).

> **상태: 보드 확인.** `build_lab08_reference.tcl`(Pmod JA)을 Vivado 2023.2 배치 모드로 실행해 Bitstream·`.ltx`·`.xsa`를 만들고, Vitis 2023.2에서 `app_who`·`app_accel`을 빌드해 Cora Z7-07S + GY-521(Pmod JA 윗줄)에서 실행했다. `WHO_AM_I = 0x68`, `PWR_MGMT_1` 쓰기·다시 읽기, ILA 캡처를 확인했다.

## 파일

```
LAB01/
├── xdc/cora_z7_07s_week08.xdc          # sw4·led4 8핀, 7주차와 같음
├── xdc/cora_z7_07s_week08_pmod_ja.xdc  # iic_rtl_scl_io = Y17 (JA4), iic_rtl_sda_io = Y16 (JA3)
├── xdc/cora_z7_07s_week08_pmod_jb.xdc  # (예비) JB 윗줄: SCL = T10 (JB4), SDA = T11 (JB3)
├── src/mpu_who_am_i.c                  # mpu_write()/mpu_read(), WHO_AM_I·PWR_MGMT_1
└── build_lab08_reference.tcl           # 1장 하드웨어 일괄 생성 참조 스크립트
```

## 장착 (전원 차단 상태) — GY-521을 Pmod JA 윗줄에 직접 장착

| GY-521 | Pmod JA 윗줄 | FPGA 핀 |
|---|---|---|
| `VCC` | 6번 (3V3) | — |
| `GND` | 5번 (GND) | — |
| `SCL` | 4번 (JA4) | **Y17** |
| `SDA` | 3번 (JA3) | **Y16** |
| `XDA`, `XCL` | 2번, 1번 | 미사용 (미배정 핀) |
| `AD0`, `INT` | 헤더 범위 밖 | — |

- 모듈 핀 배열 VCC·GND·SCL·SDA·XDA·XCL이 Pmod 윗줄 6·5·4·3·2·1번과 일치한다. 역방향 장착 시 주소 NACK.
- GY-521에 SCL/SDA 풀업 저항이 실장되어 있어 외부 저항은 추가하지 않는다(XDC의 `PULLUP true`는 보조).
- `AD0`는 모듈에서 GND로 풀다운되어 슬레이브 주소는 `0x68`.
- 스위치 4개(shield 10~13번)·LED 4개(2·4·6·8번)는 4~7주차 배선 유지.

## 하드웨어 (`week8/vivado_prj/mpu_i2c`)

| 블록 | 역할 |
|---|---|
| `processing_system7_0` | PS. 보드 프리셋 (`M_AXI_GP0` 활성, `IRQ_F2P` 미사용) |
| `ps7_0_axi_periph`, `rst_ps7_0_50M` | 자동 추가 |
| `axi_iic_0` | `IIC_BOARD_INTERFACE` = `Custom`(기본값), 100 kHz, 7비트 주소. `IIC` → 외부 포트 **`iic_rtl`**. 주소 **`0x4160_0000`** |
| `axi_gpio_0` | 7주차와 같은 2채널(인터럽트 없음): 채널 1 입력 4비트 `gpio_io_i` → `sw4`, 채널 2 출력 4비트 `gpio2_io_o` → `led4`. 주소 **`0x4120_0000`** |
| `system_ila_0` | `SLOT_0_IIC` 1개(`axi_iic_0/IIC` ↔ `iic_rtl`), 깊이 **65536**, 클럭 `FCLK_CLK0` 50 MHz |

## Vitis

- 작업 공간 `.../week8/vitis_ws`, Platform `platform`, Application `app_who`(1장)·`app_accel`(2장)
- XSA: `.../week8/vivado_prj/mpu_i2c/design_1_wrapper.xsa`
- `xparameters.h`: `XPAR_AXI_IIC_0_BASEADDR 0x41600000`, `XPAR_AXI_GPIO_0_BASEADDR 0x41200000`

## `mpu_who_am_i.c`

I²C 트랜잭션은 BSP 저수준 함수 두 개(`xiic_l.h`)로 생성한다. 드라이버 인스턴스와 초기화가 필요 없다.

| 함수 | 생성 트랜잭션 |
|---|---|
| `mpu_write(reg, val)` = `XIic_Send(IIC_BASE, 0x68, {reg, val}, 2, XIIC_STOP)` | S [D0] A [reg] A [val] A P |
| `mpu_read(reg, buf, len)` = `XIic_Send(.., &reg, 1, XIIC_REPEATED_START)` + `XIic_Recv(.., buf, len, XIIC_STOP)` | S [D0] A [reg] A Sr [D1] A [데이터 × len] N P |

| 순서 | 동작 | 기대 출력 |
|---|---|---|
| ① | `WHO_AM_I`(0x75) 읽기. NACK 시 LED 소등 후 1초 주기 재시도 | `WHO_AM_I   = 0x68`, **LED 4개 점등** (`Xil_Out32(GPIO2_DATA, 0xF)`) |
| ② | `PWR_MGMT_1`(0x6B) 읽기 | `0x40` (전원 인가 직후, SLEEP) |
| ③④ | `PWR_MGMT_1`에 0x00 기록 후 리드백 | `0x00` |
| ⑤ | 1초 주기 쓰기 1회 + 읽기 1회 (3장 ILA 캡처용). 0x68이면 LED 점등, 아니면 소등 | `who = 0x68` |

## `build_lab08_reference.tcl`

PowerShell이나 cmd에서 실행한다.

```
vivado -mode batch -source build_lab08_reference.tcl
```

1. `mpu_i2c` 프로젝트, PS(보드 프리셋), `axi_iic_0`(`Custom`, 100 kHz), `axi_gpio_0`(입력 4 / 출력 4)
2. Connection Automation(`IIC` → `iic_rtl`, 두 `S_AXI`), 멤버 신호 Make External(`sw4`, `led4`)
3. `axi_iic_0/IIC` 인터페이스 넷에 Debug → System ILA, 깊이 65536
4. XDC 두 개(`..._week08.xdc` + `..._pmod_ja.xdc`), Bitstream(+`.ltx`), `design_1_wrapper.xsa`

출력은 스크립트 위치의 `build/`에 생성된다. 스크립트가 한글 경로에 있으면 `C:/vivado_w8`에 빌드한다(`W8_BUILD_DIR`로 바꿀 수 있다). 환경변수 `W8_I2C_PMOD`를 `JB`로 주면 Pmod JB 윗줄, `SHIELD`로 주면 shield 헤더의 SCL/SDA(P16/P15, 보드 인터페이스 `shield_i2c`)로 만든다.

## 검증 결과 (배치 빌드 + 보드)

- 주소: `axi_iic_0` `0x41600000`, `axi_gpio_0` `0x41200000` (각 64K)
- 합성 후 I²C 포트 `iic_rtl_scl_io` = Y17, `iic_rtl_sda_io` = Y16. 미배정 포트 0개
- ILA: 슬롯 1(`SLOT_0_IIC`), 신호 6개(`scl_i/o/t`, `sda_i/o/t`), 깊이 65536
- `write_bitstream Complete!`, WNS 약 +10~12 ns. Block RAM 14/50(28%) — 대부분 깊이 65536 ILA가 사용
- 보드: `WHO_AM_I = 0x68`, `PWR_MGMT_1` 0x40 → 0x00(전원 인가 직후), `who = 0x68` 반복, LED 4개 점등
- PL 구성 직후 첫 `mpu_read()`가 간헐적으로 실패해 `I2C read failed` 1회 출력, 1초 후 재시도에서 정상
- `.ltx`: `mpu_i2c.runs/impl_1/design_1_wrapper.ltx`
- 경고 `[PSU-1]`, `[PSU-2]`(DDR DQS 음수 지연)는 Cora 보드 프리셋에서 항상 발생하며 무시한다
- Vitis: `xparameters.h`에 `XPAR_AXI_GPIO_0_IS_DUAL 0x1`. `app_who`, `app_accel` 경고 없이 빌드

## 참고 — `usleep`과 Private Timer

이 BSP에서 `sleep()`/`usleep()`은 CPU Private Timer(`0xF8F00600`)를 쓴다(`xtimer_config.h`의 `XSLEEPTIMER_IS_SCUTIMER`). 그리고 `XIic_Send()`는 버스가 바쁘면 내부에서 `usleep(100)`을 부른다(`XIic_WaitBusFree()`). 이번 주는 타이머 인터럽트를 쓰지 않으므로 상관없지만, 7주차 2장의 1 ms tick 스케줄러와 합칠 때는 같은 타이머를 두고 충돌한다.

## 다음 LAB

[`../LAB02/README.md`](../LAB02/README.md) — 동일 하드웨어·Platform에서 가속도 6바이트 버스트 읽기, 선택 축의 LED 레벨 표시(제2장).
