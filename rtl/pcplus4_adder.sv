//pc + 4 adder for next instruction
`default_nettype none //to see if there are wires that don't exist
module pcplus4_adder #(parameter WIDTH = 32)(
        input logic [WIDTH-1:0] PC,
        output logic [WIDTH-1:0] PCPlus4
    );
    assign PCPlus4 = PC + 4;
endmodule
