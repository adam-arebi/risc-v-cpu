// testbench for the datapath running addi.
// runs the four-instruction program in program.hex, then looks inside the
// register file to check that each instruction wrote the right value.
module addi_tb;
    logic        clk, reset;
    logic [31:0] PC, instr;
    int          errors = 0;

    // device under test
    datapath dut (.clk(clk), .reset(reset), .PC(PC), .instr(instr));

    // clock: one full cycle = 10 time units
    initial clk = 0;
    always #5 clk = ~clk;

    // reaching inside the design: dut.regs.rf[r] means
    //   dut   -> this testbench's name for the datapath
    //   regs  -> the datapath's name for the register file
    //   rf[r] -> the register array inside regfile.sv, entry r
    task check_reg(input int r, input logic [31:0] expected);
        if (dut.regs.rf[r] !== expected) begin
            $display("FAIL x%0d = %h, expected %h", r, dut.regs.rf[r], expected);
            errors++;
        end
        else
            $display("PASS x%0d = %h", r, dut.regs.rf[r]);
    endtask

    initial begin
        $dumpfile("addi_tb.vcd");
        $dumpvars(0, addi_tb);

        // active-high reset: hold it through two clock edges, then release
        reset = 1;
        repeat (2) @(posedge clk);
        @(negedge clk) reset = 0;

        // single-cycle CPU: one instruction finishes per clock. four instructions -> four cycles.
        repeat (4) @(negedge clk);

        check_reg(1, 32'd5);           // addi x1, x0, 5
        check_reg(2, 32'd8);           // addi x2, x1, 3
        check_reg(3, 32'd7);           // addi x3, x2, -1
        check_reg(4, 32'hfffffffc);    // addi x4, x0, -4

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
