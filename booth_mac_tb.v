`timescale 1ns/1ps
module booth_mac_tb;
    reg clk=0, reset=0, enable=0;
    reg [7:0] x=0, y=0;
    wire signed [23:0] acc;
    wire overflow;
    integer model=0, errors=0, checks=0, i;

    booth_mac dut(.clk(clk), .reset(reset), .enable(enable),
                  .x(x), .y(y), .acc(acc), .overflow(overflow));
    always #5 clk = ~clk;

    task apply;
        input [7:0] a, b;
        input en;
        reg signed [7:0] ax, bx;
        integer proposed;
        reg want_overflow;
        begin
            @(negedge clk);
            x=a; y=b; enable=en; reset=0;
            ax=a; bx=b; want_overflow=0;
            if (en) begin
                proposed=model+ax*bx;
                if (proposed>8388607) begin
                    model=8388607; want_overflow=1;
                end else if (proposed< -8388608) begin
                    model=-8388608; want_overflow=1;
                end else model=proposed;
            end
            @(posedge clk); #1;
            checks=checks+1;
            if (acc !== model[23:0] || overflow !== want_overflow) begin
                $display("FAIL check=%0d x=%0d y=%0d en=%b acc=%0d expected=%0d overflow=%b expected=%b",
                         checks, ax, bx, en, acc, model, overflow, want_overflow);
                errors=errors+1;
            end
        end
    endtask

    initial begin
        reset=1;
        @(posedge clk); #1;
        if (acc !== 24'sd0 || overflow !== 0) begin
            $display("FAIL initial reset"); errors=errors+1;
        end
        apply(8'd3, 8'd4, 1'b1);
        apply(8'hfe, 8'd3, 1'b1);    // -2 * 3
        apply(8'd127, 8'd127, 1'b0); // disabled update
        for (i=0; i<530; i=i+1)
            apply(8'd127, 8'd127, 1'b1); // positive saturation
        apply(8'd0, 8'd0, 1'b0);
        for (i=0; i<1050; i=i+1)
            apply(8'h80, 8'd127, 1'b1); // negative saturation
        @(negedge clk); x=8'd3; y=8'd4; reset=1; enable=1;
        @(posedge clk); #1;
        if (acc !== 24'sd0 || overflow !== 0) begin
            $display("FAIL final reset"); errors=errors+1;
        end
        if (errors == 0)
            $display("PASS MAC: %0d checks, reset, enable, signed multiplication and both saturation limits", checks);
        else $fatal(1, "MAC errors: %0d", errors);
        $finish;
    end
endmodule
