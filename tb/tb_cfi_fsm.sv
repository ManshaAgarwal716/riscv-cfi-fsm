`timescale 1ns/1ps

module tb_cfi_fsm;

    //============================================================
    // DUT Signals
    //============================================================
    logic        clk;
    logic        rst_n;
    logic [31:0] packet;
    logic        error;

    //============================================================
    // Test Statistics
    //============================================================
    integer tests_passed = 0;
    integer tests_failed = 0;

    //============================================================
    // DUT Instance
    //============================================================
    cfi_fsm dut (
        .clk(clk),
        .rst_n(rst_n),
        .packet(packet),
        .error(error)
    );

    //============================================================
    // Clock Generation
    //============================================================
    initial clk = 0;
    always #5 clk = ~clk;

    //============================================================
    // Commands
    //============================================================
    localparam logic [7:0] SET  = 8'h01;
    localparam logic [7:0] JUMP = 8'h02;
    localparam logic [7:0] LPAD = 8'h03;

    //============================================================
    // State Encoding (Matches DUT)
    //============================================================
    localparam logic [1:0] IDLE  = 2'b00;
    localparam logic [1:0] CHECK = 2'b01;
    localparam logic [1:0] ERROR = 2'b10;

    //============================================================
    // Send Packet Task
    //============================================================
    task automatic send_packet(
        input logic [7:0] cmd,
        input logic [23:0] data
    );
    begin
        packet = {cmd, data};
        @(posedge clk);
        #1;
    end
    endtask

    //============================================================
    // State Checker
    //============================================================
    task automatic check_state(
        input logic [1:0] expected_state,
        input string test_name
    );
    begin
        if (dut.current_state == expected_state) begin
            tests_passed++;
            $display("[PASS] %s", test_name);
        end
        else begin
            tests_failed++;
            $display("[FAIL] %s", test_name);
            $display("       Expected: %0d", expected_state);
            $display("       Got     : %0d", dut.current_state);
        end
    end
    endtask

    //============================================================
    // Waveform Dump
    //============================================================
    initial begin
        $dumpfile("cfi_fsm.vcd");
        $dumpvars(0, tb_cfi_fsm);
    end

    //============================================================
    // Test Sequence
    //============================================================
    initial begin

        $display("");
        $display("==============================================");
        $display("      RISC-V CFI FSM Verification");
        $display("==============================================");

        packet = 32'd0;
        rst_n  = 1'b0;

        //--------------------------------------------------------
        // Apply Reset
        //--------------------------------------------------------
        repeat(2) @(posedge clk);
        rst_n = 1'b1;

        check_state(IDLE, "Reset initializes FSM to IDLE");

        //--------------------------------------------------------
        // Test 1 : SET
        //--------------------------------------------------------
        send_packet(SET, 24'hABCDE1);
        check_state(IDLE, "SET stores label and remains in IDLE");

        //--------------------------------------------------------
        // Test 2 : JUMP
        //--------------------------------------------------------
        send_packet(JUMP, 24'd0);
        check_state(CHECK, "JUMP transitions to CHECK");

        //--------------------------------------------------------
        // Test 3 : Matching LPAD
        //--------------------------------------------------------
        send_packet(LPAD, 24'hABCDE1);
        check_state(IDLE, "Matching LPAD returns to IDLE");

        //--------------------------------------------------------
        // Test 4 : Wrong LPAD
        //--------------------------------------------------------
        send_packet(JUMP, 24'd0);
        check_state(CHECK, "Second JUMP transitions to CHECK");

        send_packet(LPAD, 24'h123456);
        check_state(ERROR, "Mismatched LPAD enters ERROR");

        //--------------------------------------------------------
        // Test 5 : ERROR is terminal
        //--------------------------------------------------------
        send_packet(SET, 24'hFFFFFF);
        check_state(ERROR, "ERROR state remains terminal");

        send_packet(JUMP, 24'd0);
        check_state(ERROR, "ERROR ignores JUMP");

        send_packet(LPAD, 24'hABCDE1);
        check_state(ERROR, "ERROR ignores LPAD");

        //--------------------------------------------------------
        // Summary
        //--------------------------------------------------------
        $display("");
        $display("==============================================");
        $display("Verification Summary");
        $display("----------------------------------------------");
        $display("Tests Passed : %0d", tests_passed);
        $display("Tests Failed : %0d", tests_failed);

        if (tests_failed == 0)
            $display("RESULT : ALL TESTS PASSED");
        else
            $display("RESULT : TEST FAILURES DETECTED");

        $display("==============================================");

        $finish;

    end

endmodule