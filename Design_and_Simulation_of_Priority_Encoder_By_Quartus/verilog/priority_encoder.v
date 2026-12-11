module priority_encoder (G, B, R, LED, NO_INPUT);
    input G;
    input B;
    input R;
    output reg [1:0] LED;
    output reg NO_INPUT;

always @(*)

    begin
    casez ({G, B, R})
        3'b1??: LED = 2'b10;
        3'b01?: LED = 2'b01;
        3'b001: LED = 2'b00;
        default: LED = 2'b11;
    endcase

    NO_INPUT = (G == 0 && B == 0 && R == 0);
end

endmodule
