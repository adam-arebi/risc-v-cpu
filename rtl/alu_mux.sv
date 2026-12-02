//mux from SrcB into the ALU (from extended immediate) to choose between directly from RD2 or from ImmExt

`default_nettype none //to see if there are wires that don't exist

module alu_mux #(parameter int WIDTH = 32) (
        input logic [WIDTH-1:0] rd2,
        input logic [WIDTH-1:0] immext,
        input riscv_pkg::alu_mux_sel ALUSrc,
        output logic [WIDTH-1:0] b
    );

    always_comb
    begin
        unique case (ALUSrc)
        riscv_pkg::sel_RD : b = rd2;
        riscv_pkg::sel_immext : b = immext;
        default : b = 0;
        endcase
    end
endmodule
