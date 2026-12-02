//pc
`default_nettype none //to see if there are wires that don't exist
module pc #(parameter int WIDTH=32)(
        input logic clk, reset,
        input logic [WIDTH-1:0] PCNext,
        output logic [WIDTH-1:0] PC
        );
    always_ff @(posedge clk) begin
    	if (reset) PC<= 0;
    	else PC <= PCNext;
    end
endmodule
