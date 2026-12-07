//==============================================================================
// Module  : mcu_top
// Purpose : Top level of the MCU. Single-cycle MIPS CPU, instruction memory,
//           data RAM, address decoder, APB bridge and three APB slaves:
//             UART : APB slot 0, 0x4000_0000 ~ 0x4000_0FFF (uart_ex_top)
//             SPI  : APB slot 1, 0x4000_1000 ~ 0x4000_1FFF (spi_apb_top, master)
//             SLV  : APB slot 2, 0x4000_2000 ~ 0x4000_2FFF (spi_slave_apb_top, slave)
//           All three slaves share PCLK = clk, PRESETn = clrn, PENABLE, PWRITE,
//           PADDR and PWDATA; only PSEL and PRDATA are per slave.
//           [V4] PSEL, PWRITE, PADDR (= aluout[11:2]) and PWDATA are registered
//           in the DECODE clock, so the slaves see register outputs only.
//
// Memory map:
//   0x0000_0000 ~ 0x0000_007F : data RAM (any address outside the APB region)
//   0x4000_xxxx               : APB region, slot = address[15:12] (0 = UART, 1 = SPI master, 2 = SPI slave)
//   An APB address that selects no slave (slot 3 ~ 15) reads 0 and ignores writes.
//
// Data paths:
//   (1) fetch  : pc -> scinstmem -> inst -> sccpu (r_ir, [V6] 2-stage IF / EX)
//   (2) RAM    : sccpu -> aluout/data/wmem -> scdatamem -> ram_out -> memout
//   (3) APB    : sccpu -> decoder (req) -> decode registers -> slaves
//                apb_bridge -> stall / psel / penable (DECODE, SETUP, ACCESS)
//   (4) read   : RAM data or APB read data -> memout -> sccpu
//==============================================================================

`timescale 1ns / 1ps

module mcu_top (
                    clk                                 ,
                    clrn                                ,
                    UARTRXD                             ,   // [UART]
                    UARTTXD                             ,   // [UART]
                    UARTINTR                            ,   // [UART]
                    SPISCLK                             ,   // [SPI]
                    SPIMOSI                             ,   // [SPI]
                    SPIMISO                             ,   // [SPI]
                    SPICSN                              ,   // [SPI]
                    SPIINTR                             ,   // [SPI]
                    SLVSCLK                             ,   // [SLV]
                    SLVMOSI                             ,   // [SLV]
                    SLVMISO                             ,   // [SLV]
                    SLVCSN                              ,   // [SLV]
                    SLVINTR                             ,   // [SLV]
                    pc                                  ,
                    inst                                ,
                    aluout                              ,
                    memout
);

//------------------------------------------------------------------------------
// External ports
//------------------------------------------------------------------------------
input               clk                                 ;   // single clock (UART: PCLK)
input               clrn                                ;   // reset, active-LOW, async assert (UART: PRESETn)
input               UARTRXD                             ;   // [UART] serial receive input
output              UARTTXD                             ;   // [UART] serial transmit output
output              UARTINTR                            ;   // [UART] combined interrupt (observe only)
output              SPISCLK                             ;   // [SPI] serial clock
output              SPIMOSI                             ;   // [SPI] master out, slave in
input               SPIMISO                             ;   // [SPI] master in, slave out
output              SPICSN                              ;   // [SPI] chip select, active-LOW
output              SPIINTR                             ;   // [SPI] interrupt (observe only)
input               SLVSCLK                             ;   // [SLV] serial clock from the master
input               SLVMOSI                             ;   // [SLV] master out, slave in
output              SLVMISO                             ;   // [SLV] master in, slave out
input               SLVCSN                              ;   // [SLV] chip select, active-LOW
output              SLVINTR                             ;   // [SLV] interrupt (observe only)
output  [31:0]      pc                                  ;   // debug: program counter
output  [31:0]      inst                                ;   // debug: current instruction
output  [31:0]      aluout                              ;   // debug: data address / ALU result
output  [31:0]      memout                              ;   // debug: load data returned to the CPU

//------------------------------------------------------------------------------
// Internal wires
//------------------------------------------------------------------------------
wire    [31:0]      w_data                              ;   // sccpu -> RAM / APB, store data
wire    [31:0]      w_ram_out                           ;   // scdatamem -> read mux, RAM read data
wire    [31:0]      w_prdata                            ;   // [UART] UART -> read mux, APB read data
wire    [31:0]      w_prdata_spi                        ;   // [SPI]  SPI master -> read mux, APB read data
wire    [31:0]      w_prdata_slv                        ;   // [SLV]  SPI slave -> read mux, APB read data
wire                w_wmem                              ;   // sccpu -> RAM / APB, store strobe
wire                w_stall                             ;   // apb_bridge -> sccpu, hold the CPU
wire                w_penable                           ;   // apb_bridge -> slaves, ACCESS phase
wire                w_psel                              ;   // [V4] apb_bridge -> slaves, SETUP / ACCESS phase
wire                w_capture                           ;   // [V4] apb_bridge -> decode registers, DECODE clock
wire                w_is_lw                             ;   // [V6] EX instruction is lw (sccpu o_is_lw)
wire                w_in_apb                            ;   // data address upper 16 bits == 0x4000
wire                w_req                               ;   // lw/sw to the APB region in progress
wire                w_psel_uart                         ;   // [UART] slot 0 select
wire                w_psel_spi                          ;   // [SPI]  slot 1 select
wire                w_psel_slv                          ;   // [SLV]  slot 2 select

//------------------------------------------------------------------------------
// [V4] Decode registers (loaded in the DECODE clock, held for SETUP / ACCESS)
//------------------------------------------------------------------------------
reg                 r_psel_uart                         ;   // [UART] registered slot 0 select
reg                 r_psel_spi                          ;   // [SPI]  registered slot 1 select
reg                 r_psel_slv                          ;   // [SLV]  registered slot 2 select
reg                 r_pwrite                            ;   // registered PWRITE (w_wmem)
reg     [9:0]       r_paddr                             ;   // registered PADDR (aluout[11:2])
reg     [15:0]      r_pwdata                            ;   // registered PWDATA (w_data[15:0], slaves use [15:0] only)

//------------------------------------------------------------------------------
// Address decoder
//   The CPU has no read enable, so a read is recognized by the opcode.
//   [V6] The opcode is decoded in sccpu from the EX instruction (r_ir) and comes
//   in as w_is_lw. The ROM output (inst) is now the next instruction (IF).
//------------------------------------------------------------------------------
assign  w_in_apb     = (aluout[31:16] == 16'h4000)          ;
assign  w_req        = w_in_apb & (w_is_lw | w_wmem)        ;
assign  w_psel_uart  = w_req & (aluout[15:12] == 4'h0)   ;   // [UART]
assign  w_psel_spi   = w_req & (aluout[15:12] == 4'h1)   ;   // [SPI]
assign  w_psel_slv   = w_req & (aluout[15:12] == 4'h2)   ;   // [SLV]

//------------------------------------------------------------------------------
// sccpu : single-cycle MIPS CPU
//------------------------------------------------------------------------------
sccpu       uut1    (
                .clk            (clk         )   ,
                .nRst           (clrn        )   ,
                .i_inst         (inst        )   ,
                .i_memout       (memout      )   ,
                .i_stall        (w_stall     )   ,
                .o_pc           (pc          )   ,
                .o_wmem         (w_wmem      )   ,
                .o_aluout       (aluout      )   ,
                .o_data         (w_data      )   ,
                .o_is_lw        (w_is_lw     )       // [V6]
);

//------------------------------------------------------------------------------
// scinstmem : instruction memory (read by pc only)
//------------------------------------------------------------------------------
scinstmem   uut2    (
                .i_addr         (pc          )   ,
                .o_inst         (inst        )
);

//------------------------------------------------------------------------------
// scdatamem : data RAM. Stores to the APB region are blocked (w_in_apb),
//   otherwise address bits [6:2] would overwrite RAM word 0.
//------------------------------------------------------------------------------
scdatamem   uut3    (
                .clk            (clk                )   ,
                .i_we           (w_wmem & ~w_in_apb )   ,
                .i_addr         (aluout             )   ,
                .i_wdata        (w_data             )   ,
                .o_rdata        (w_ram_out          )
);

//------------------------------------------------------------------------------
// apb_bridge : makes the DECODE / SETUP / ACCESS timing and stalls the CPU
//------------------------------------------------------------------------------
apb_bridge  uut4    (
                .clk            (clk         )   ,
                .nRst           (clrn        )   ,
                .i_req          (w_req       )   ,
                .o_psel         (w_psel      )   ,
                .o_penable      (w_penable   )   ,
                .o_stall        (w_stall     )   ,
                .o_capture      (w_capture   )
);

//------------------------------------------------------------------------------
// [V4] Decode registers
//   Loaded in the DECODE clock (w_capture). The CPU is stalled during DECODE
//   and SETUP, so aluout / w_data / w_wmem do not change until ACCESS ends.
//   PWDATA keeps only [15:0]: the widest field any slave writes is UART IBRD
//   [15:0], so bits [31:16] would be unloaded flip-flops.
//------------------------------------------------------------------------------
always @(posedge clk or negedge clrn) begin
    if (!clrn)  begin
        r_psel_uart <=  1'b0            ;
        r_psel_spi  <=  1'b0            ;
        r_psel_slv  <=  1'b0            ;
        r_pwrite    <=  1'b0            ;
        r_paddr     <=  10'd0           ;
        r_pwdata    <=  16'd0           ;
    end
    else if (w_capture) begin
        r_psel_uart <=  w_psel_uart     ;
        r_psel_spi  <=  w_psel_spi      ;
        r_psel_slv  <=  w_psel_slv      ;
        r_pwrite    <=  w_wmem          ;
        r_paddr     <=  aluout[11:2]    ;
        r_pwdata    <=  w_data[15:0]    ;
    end
end

//------------------------------------------------------------------------------
// uart_ex_top : [UART] APB slave, slot 0 (PADDR is the registered word address [11:2])
//------------------------------------------------------------------------------
uart_ex_top uut5    (
                .PCLK           (clk       	     	)   ,
                .PRESETn        (clrn          	     	)   ,
                .PSEL           (r_psel_uart & w_psel	)   ,
                .PENABLE        (w_penable      	)   ,
                .PWRITE         (r_pwrite       	)   ,
                .PADDR          (r_paddr       		)   ,
                .PWDATA         ({16'd0, r_pwdata}	)   ,
                .PRDATA         (w_prdata       	)   ,
                .PREADY         (               	)   ,
                .PSLVERR        (               	)   ,
                .UARTRXD        (UARTRXD        	)   ,
                .UARTTXD        (UARTTXD        	)   ,
                .UARTRXINTR     (               	)   ,
                .UARTTXINTR     (               	)   ,
                .UARTRTINTR     (               	)   ,
                .UARTEINTR      (               	)   ,
                .UARTINTR       (UARTINTR       	)
);

//------------------------------------------------------------------------------
// spi_apb_top : [SPI] APB slave, slot 1 (PADDR is the registered word address [11:2])
//------------------------------------------------------------------------------
spi_apb_top uut6    (
                .PCLK           (clk            )   ,
                .PRESETn        (clrn           )   ,
                .PSEL           (r_psel_spi & w_psel)   ,
                .PENABLE        (w_penable      )   ,
                .PWRITE         (r_pwrite       )   ,
                .PADDR          (r_paddr        )   ,
                .PWDATA         ({16'd0, r_pwdata})   ,
                .PRDATA         (w_prdata_spi   )   ,
                .SPISCLK        (SPISCLK        )   ,
                .SPIMOSI        (SPIMOSI        )   ,
                .SPIMISO        (SPIMISO        )   ,
                .SPICSN         (SPICSN         )   ,
                .SPIINTR        (SPIINTR        )
);

//------------------------------------------------------------------------------
// spi_slave_apb_top : [SLV] APB slave, slot 2 (PADDR is the registered word address [11:2])
//   Needs its own pins: connect SLVSCLK / SLVMOSI / SLVCSN to a master and
//   SLVMISO back to it (outside this chip, or to the master pins on the board).
//------------------------------------------------------------------------------
spi_slave_apb_top uut7 (
                .PCLK           (clk            )   ,
                .PRESETn        (clrn           )   ,
                .PSEL           (r_psel_slv & w_psel)   ,
                .PENABLE        (w_penable      )   ,
                .PWRITE         (r_pwrite       )   ,
                .PADDR          (r_paddr        )   ,
                .PWDATA         ({16'd0, r_pwdata})   ,
                .PRDATA         (w_prdata_slv   )   ,
                .SLVSCLK        (SLVSCLK        )   ,
                .SLVMOSI        (SLVMOSI        )   ,
                .SLVMISO        (SLVMISO        )   ,
                .SLVCSN         (SLVCSN         )   ,
                .SLVINTR        (SLVINTR        )
);

//------------------------------------------------------------------------------
// Read data mux
//   RAM address     : scdatamem output
//   APB address     : read data of the selected slave (slot 0 / 1 / 2),
//                     chosen by the registered select [V4]
//   APB, no slave   : 0
//------------------------------------------------------------------------------
assign  memout = w_in_apb ? (r_psel_uart ? w_prdata : r_psel_spi ? w_prdata_spi : r_psel_slv ? w_prdata_slv : 32'd0) : w_ram_out ;

endmodule
