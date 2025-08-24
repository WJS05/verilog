module a10_to_2_8421BCD(
    input   [29:0] pre_data,
    input   [29:0] unit,    
    output  [15:0] data
    );

    wire [3:0] a;
    wire [3:0] b;
    wire [3:0] c;
    wire [3:0] d;

    // assign    a = (pre_data / 'd1000)%'d10;
    // assign    b = (pre_data / 'd100)%'d10;
    // assign    c = (pre_data / 'd10)%'d10;
    // assign    d = (pre_data / 'd1)%'d10;
    assign    a = (pre_data % ('d10000*unit))/('d1000*unit);
    assign    b = (pre_data % ('d1000*unit))/('d100*unit);
    assign    c = (pre_data % ('d100*unit))/('d10*unit);
    assign    d = (pre_data % ('d10*unit))/('d1*unit);
    assign    data = {a,b,c,d};
endmodule