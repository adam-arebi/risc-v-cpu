`default_nettype none
module dmem #(parameter WIDTH = 32, parameter DEPTH = 64)(
    input logic clk,
    input logic we,
    input logic [WIDTH-1:0] a,
    input logic [WIDTH-1:0] wd,
    output logic [WIDTH-1:0] rd
);
    logic [WIDTH-1:0] ram [0:DEPTH-1];


    //a is a byte address and words are 4 bytpes apart so drop a[1:0]
    localparam INDEX_BITS = $clog2(DEPTH);
    logic [INDEX_BITS-1:0] word;
    assign word = a[INDEX_BITS+1:2];

    // read: combinational
    assign rd = ram[word];

    always_ff @(posedge clk)
    begin
        if (we) ram[word] <= wd;
    end


endmodule
