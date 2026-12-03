//==============================================================================
// Module  : scdatamem
// Purpose : Data RAM, 32 words (0x0000_0000 ~ 0x0000_007F).
//           Asynchronous read, synchronous write. Only addr[6:2] is used, so
//           the caller must block writes that are not for this RAM
//           (APB-region stores).
//           [V5] Word-level clock gating: one ICG cell (TLATNCAX2) per word.
//           A word's clock runs only in the cycle that writes the word, so
//           the 32 flops of each word need no enable mux.
//==============================================================================

`timescale 1ns / 1ps

module scdatamem (
                    clk                                 ,
                    i_we                                ,
                    i_addr                              ,
                    i_wdata                             ,
                    o_rdata
);

//------------------------------------------------------------------------------
// External ports
//------------------------------------------------------------------------------
input               clk                                 ;   // clock
input               i_we                                ;   // write enable
input   [31:0]      i_addr                              ;   // byte address (word aligned)
input   [31:0]      i_wdata                             ;   // write data
output  [31:0]      o_rdata                             ;   // read data (async)

//------------------------------------------------------------------------------
// Internal registers
//   r_ram keeps the V4 name: the testbench checks u_mcu_top.uut3.r_ram[0..3].
//------------------------------------------------------------------------------
reg     [31:0]      r_ram [0:31]                        ;   // 32 x 32-bit storage
integer             i                                   ;   // init loop index

//------------------------------------------------------------------------------
// Storage (cleared at time 0 for simulation)
//------------------------------------------------------------------------------
initial begin
    for (i = 0; i < 32; i = i + 1)  begin
        r_ram[i]    =   32'd0           ;
    end
end

assign  o_rdata = r_ram[i_addr[6:2]]  ;

//------------------------------------------------------------------------------
// [V5] Write with word-level clock gating
//   w_we_word : write enable of this word (i_we and address match)
//   u_icg     : TLATNCAX2 (latch-based ICG, pins E / CK / ECK)
//               E is latched while CK is low, so w_gclk has no glitch.
//   r_ram[w]  : 32 flops clocked by w_gclk (no enable, plain DFF)
//------------------------------------------------------------------------------
genvar  w;
generate
for (w = 0; w < 32; w = w + 1) begin : g_word
    wire            w_we_word   =   i_we & (i_addr[6:2] == w)  ;   // write this word
    wire            w_gclk                                      ;   // gated clock

    TLATNCAX2 u_icg (
                .E      (w_we_word  )   ,
                .CK     (clk        )   ,
                .ECK    (w_gclk     )
    );

    always @(posedge w_gclk) begin
        r_ram[w]    <=  i_wdata ;
    end
end
endgenerate

endmodule
