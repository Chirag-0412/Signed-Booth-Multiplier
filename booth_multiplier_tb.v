`timescale 1ns/1ps
module booth_multiplier_tb;
    reg [7:0] x, y;
    wire [15:0] p;
    reg signed [7:0] signed_x, signed_y;
    reg signed [15:0] expected;
    integer i, j, errors;

    booth_multiplier dut(.x(x), .y(y), .p(p));

    initial begin
        errors = 0;
        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                x = i;
                y = j;
                signed_x = x;
                signed_y = y;
                expected = signed_x * signed_y;
                #1;
                if (p !== expected) begin
                    if (errors < 5)
                        $display("FAIL x=%0d y=%0d got=%h expected=%h",
                                 signed_x, signed_y, p, expected);
                    errors = errors + 1;
                end
            end
        end
        if (errors == 0) $display("PASS Booth: 65536 signed input pairs");
        else $fatal(1, "Booth mismatches: %0d / 65536", errors);
        $finish;
    end
endmodule
