// testbench for the data memory.
// writes are synchronous (land on the rising edge), reads are combinational.
// addresses are byte addresses: words sit 4 apart, so a[1:0] is ignored.
module dmem_tb;
    logic        clk, we;
    logic [31:0] a, wd, rd;
    int          errors = 0;

    // device under test (64 words, the default)
    dmem dut (.clk(clk), .we(we), .a(a), .wd(wd), .rd(rd));

    // clock: one full cycle = 10 time units
    initial clk = 0;
    always #5 clk = ~clk;

    // write one word. inputs are set up at the negedge, the write lands on
    // the posedge in the middle, and write enable is dropped at the next negedge.
    task write_word(input logic [31:0] addr, input logic [31:0] data);
        @(negedge clk);
        a = addr; wd = data; we = 1;
        @(negedge clk);
        we = 0;
    endtask

    // point the address at a word, let the combinational read settle, then compare.
    // !== so an X counts as a failure.
    task check(input string name, input logic [31:0] addr, input logic [31:0] expected);
        a = addr;
        #1;
        if (rd !== expected) begin
            $display("FAIL %s: address %0d read %h, expected %h", name, addr, rd, expected);
            errors++;
        end
        else
            $display("PASS %s: address %0d = %h", name, addr, rd);
    endtask

    initial begin
        $dumpfile("dmem_tb.vcd");
        $dumpvars(0, dmem_tb);
        we = 0; a = 0; wd = 0;

        // basic write then read
        write_word(0, 32'hDEADBEEF);
        check("write then read", 0, 32'hDEADBEEF);

        // a second word doesn't disturb the first
        write_word(4, 32'h12345678);
        check("second word", 4, 32'h12345678);
        check("first word untouched", 0, 32'hDEADBEEF);

        // byte addresses 1, 2, 3 are still inside word 0 (the bottom two bits are dropped)
        check("byte address 1 is word 0", 1, 32'hDEADBEEF);
        check("byte address 2 is word 0", 2, 32'hDEADBEEF);
        check("byte address 3 is word 0", 3, 32'hDEADBEEF);

        // with we low, a clock edge must NOT change the word
        @(negedge clk);
        a = 0; wd = 32'hAAAAAAAA; we = 0;
        @(negedge clk);
        check("we low blocks the write", 0, 32'hDEADBEEF);

        // the last word (63 x 4 = 252)
        write_word(252, 32'hCAFEF00D);
        check("last word", 252, 32'hCAFEF00D);

        // only 64 words exist, so address bits above a[7] are ignored:
        // address 256 lands on word 0 again. expected for now; the memory map handles it later.
        check("address 256 wraps to word 0", 256, 32'hDEADBEEF);

        // write every word with its own value, then read them all back.
        // catches address bugs where two words secretly share storage.
        for (int i = 0; i < 64; i++)
            write_word(i * 4, 32'hB0000000 + i);
        for (int i = 0; i < 64; i++)
            check("fill and read back", i * 4, 32'hB0000000 + i);

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
