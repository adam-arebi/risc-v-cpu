//register file
`default_nettype none //to see if there are wires that don't exist
module regfile #(parameter WIDTH = 32, parameter NUM_REGS = 32) (
        input logic clk,
        input logic we3,
        input logic [$clog2(NUM_REGS)-1:0] a1, a2, a3, //register numbers: 32 registers need 5 bits
        input logic [WIDTH-1:0] wd3,
        output logic [WIDTH-1:0] rd1, rd2
    );

    logic [WIDTH-1:0] rf[NUM_REGS-1:0];
    //three ported register file: two reads, one write

    //sequential logic: writes land on the clock edge
    always_ff @(posedge clk)
        if (we3) rf[a3] <= wd3;

    //combinational reads. x0 always reads 0, no matter what was written to it
    assign rd1 = (a1 != 0) ? rf[a1] : 0;
    assign rd2 = (a2 != 0) ? rf[a2] : 0;
endmodule
