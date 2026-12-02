`default_nettype none

module pc_mux #(parameter WIDTH = 32)(
        input  logic [WIDTH-1:0] PCTarget,
        input  logic [WIDTH-1:0] PCPlus4,
        input  riscv_pkg::pc_sel PCSrc,
        output logic [WIDTH-1:0] PCNext
    );

    always_comb
    begin
        unique case (PCSrc)
        riscv_pkg::sel_PCTarget : PCNext = PCTarget;
        riscv_pkg::sel_PCPlus4 : PCNext = PCPlus4;
        default : PCNext = PCPlus4;
        endcase
    end
endmodule
