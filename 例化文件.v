bram_ture_dual_port
#(
    /*parameter*/.C_ADDR_WIDTH(8),//  = 8,
    /*parameter*/.C_DATA_WIDTH(8) // = 8
)(
    /*input  wire                   */.  clka    (),
    /*input  wire                   */.  wea     (),
    /*input  wire [C_ADDR_WIDTH-1:0]*/.  addra   (),
    /*input  wire [C_DATA_WIDTH-1:0]*/.  dina    (),
    /*output reg  [C_DATA_WIDTH-1:0]*/.  douta   (),
    /*input  wire                   */.  clkb    (),
    /*input  wire                   */.  web     (),
    /*input  wire [C_ADDR_WIDTH-1:0]*/.  addrb   (),
    /*input  wire [C_DATA_WIDTH-1:0]*/.  dinb    (),
    /*output reg  [C_DATA_WIDTH-1:0]*/.  doutb   ()
);