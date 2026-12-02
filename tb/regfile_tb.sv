// testbench for the register file.
// writes are synchronous (land on the rising edge), reads are combinational.
module regfile_tb;
    logic        clk, we3;
    logic [4:0]  a1, a2, a3;
    logic [31:0] wd3, rd1, rd2;
    int          errors = 0;

    // device under test
    regfile dut (.clk(clk), .we3(we3), .a1(a1), .a2(a2), .a3(a3),
                 .wd3(wd3), .rd1(rd1), .rd2(rd2));

    // clock: one full cycle = 10 time units
    initial clk = 0;
    always #5 clk = ~clk;

    // write one register. inputs are set up at the negedge, the write lands on
    // the posedge in the middle, and write enable is dropped at the next negedge.
    task write_reg(input logic [4:0] addr, input logic [31:0] data);
        @(negedge clk);
        a3 = addr; wd3 = data; we3 = 1;
        @(negedge clk);
        we3 = 0;
    endtask

    // point both read ports at registers, let the combinational read settle,
    // then compare. !== so an X counts as a failure.
    task check(input int test, input logic [4:0] addr1, input logic [4:0] addr2,
               input logic [31:0] exp1, input logic [31:0] exp2);
        a1 = addr1; a2 = addr2;
        #1;
        if (rd1 !== exp1 || rd2 !== exp2) begin
            $display("FAIL test %0d: x%0d=%h (expected %h), x%0d=%h (expected %h)",
                     test, addr1, rd1, exp1, addr2, rd2, exp2);
            errors++;
        end
        else
            $display("PASS test %0d: x%0d=%h, x%0d=%h", test, addr1, rd1, addr2, rd2);
    endtask

    initial begin
        $dumpfile("regfile_tb.vcd");
        $dumpvars(0, regfile_tb);
        we3 = 0; a1 = 0; a2 = 0; a3 = 0; wd3 = 0;

        // 1: basic write then read, same value visible on both ports
        write_reg(5, 32'hDEADBEEF);
        check(1, 5, 5, 32'hDEADBEEF, 32'hDEADBEEF);

        // 2: two different registers read at the same time
        write_reg(10, 32'h12345678);
        check(2, 5, 10, 32'hDEADBEEF, 32'h12345678);

        // 3: swap the ports — either port can read any register
        check(3, 10, 5, 32'h12345678, 32'hDEADBEEF);

        // 4: x0 always reads 0, even right after something tries to write it
        write_reg(0, 32'hFFFFFFFF);
        check(4, 0, 0, 32'h00000000, 32'h00000000);

        // 5: with we3 low, a clock edge must NOT change the register
        @(negedge clk);
        a3 = 5; wd3 = 32'hAAAAAAAA; we3 = 0;
        @(negedge clk);
        check(5, 5, 5, 32'hDEADBEEF, 32'hDEADBEEF);

        // 6: overwrite — the newest write wins
        write_reg(5, 32'h00000001);
        check(6, 5, 10, 32'h00000001, 32'h12345678);

        // 7: write and read the same register in the same cycle.
        // before the edge you read the OLD value; after the edge, the NEW one.
        // the single-cycle CPU depends on exactly this behavior.
        write_reg(7, 32'h00000011);
        @(negedge clk);
        a3 = 7; wd3 = 32'h00000022; we3 = 1;
        check(7, 7, 7, 32'h00000011, 32'h00000011);   // write hasn't landed yet
        @(negedge clk);
        we3 = 0;
        check(8, 7, 7, 32'h00000022, 32'h00000022);   // now it has

        // 9-39: write every register x1..x31 with its own value, then read them
        // all back. catches address bugs where two registers secretly share storage.
        for (int i = 1; i < 32; i++)
            write_reg(i, 32'hA0000000 + i);
        for (int i = 1; i < 32; i++)
            check(8 + i, i, i, 32'hA0000000 + i, 32'hA0000000 + i);

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
