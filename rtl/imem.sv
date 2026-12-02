`default_nettype none

//instruction memory: a ROM loaded from a hex file, read combinationally
module imem #(parameter WIDTH = 32)(
        input  logic [WIDTH-1:0] PC,
        output logic [WIDTH-1:0] instr
    );

    logic [WIDTH-1:0] rom [0:255]; // 256 words, 32 bits each

    initial $readmemh("program.hex", rom);

    // PC is a byte address; instructions are 4 bytes apart.
    // drop bits [1:0] to get the word index. 256 words need 8 index bits: [9:2]
    assign instr = rom[PC[9:2]];
endmodule
