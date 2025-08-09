module DSP #(parameter A0REG = 1'b1 , parameter A1REG = 1'b1, parameter B0REG = 1'b1 , parameter B1REG = 1'b1,
             parameter CREG = 1'b1 , parameter DREG = 1'b1 , parameter MREG = 1'b1 , parameter PREG = 1'b1,
             parameter CARRYINREG = 1'b1  ,parameter CARRYOUTREG = 1'b1 ,parameter OPMODEREG = 1'b1 , parameter CARRYINSEL = "OPMODE5", parameter B_INPUT = "DIRECT",
             parameter RSTTYPE = "SYNC" ,parameter WIDTH1 = 'd18 , parameter WIDTH2 = 'd36 , parameter WIDTH3 = 'd48 ,parameter WIDTH4 = 1'b1)
// WIDTH1 for FF with Width 16bit ,WIDTH2 for FF with Width 32 , WIDTH 3 for FF with Width 48 , WIDTH4 for FF with Width 1
(
    input   wire    [17:0]  A,
    input   wire    [17:0]  B,
    input   wire    [47:0]  C,
    input   wire    [17:0]  D,
    input   wire            CARRYIN,
    input   wire    [17:0]  BCIN, 
    input   wire            CLK,
    input   wire    [7:0]   OPMODE,
    input   wire            CEA,
    input   wire            CEB,
    input   wire            CEC,
    input   wire            CED,
    input   wire            CECARRYIN,
    input   wire            CEM,
    input   wire            CEOPMODE,
    input   wire            CEP,
    input   wire            RSTA,
    input   wire            RSTB,
    input   wire            RSTC,
    input   wire            RSTD,
    input   wire            RSTM,
    input   wire            RSTCARRYIN,
    input   wire            RSTOPMODE,
    input   wire            RSTP,
    input   wire     [47:0] PCIN,

    output   wire    [35:0]  M,
    output   wire            CARRYOUT,
    output   wire            CARRYOUTF,
    output   wire    [17:0]  BCOUT,
    output   wire    [47:0]  PCOUT,
    output   wire    [47:0]  P             
);
reg     [7:0]   OPMODE_reg;
wire    [17:0]  B_MUX1,DStageOne,AStageOne,BStageOne;
wire    [47:0]  CStageOne;
reg     [17:0]  Pre_adder;
wire    [17:0]  Mux_PreAdder;
wire    [17:0]  B1reg,A1reg;
wire    [35:0]  Multiply_out;
wire    [35:0]  InOneMuxX;
wire    [47:0]  MuxX_out;
wire    [47:0]  MuxZ_out;
wire            CarryInMux_out;
wire            CIN;
wire    [47:0]  Post_Adder_Sub_out;
wire            CarryOut_PostAdder;
// First Mux At B
assign B_MUX1 = (B_INPUT == "DIRECT") ? B : BCIN ;

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH1)) DregOne
(
    .in(D),
    .clk(CLK),
    .CE(CED),
    .rst(RSTD),
    .enable(DREG),
    .out(DStageOne)
);

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH1)) BregOne
(
    .in(B_MUX1),
    .clk(CLK),
    .CE(CEB),
    .rst(RSTB),
    .enable(B0REG),
    .out(BStageOne)
);

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH1)) AregOne
(
    .in(A),
    .clk(CLK),
    .CE(CEA),
    .rst(RSTA),
    .enable(A0REG),
    .out(AStageOne)
);

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH3)) CregOne
(
    .in(C),
    .clk(CLK),
    .CE(CEC),
    .rst(RSTC),
    .enable(CREG),
    .out(CStageOne)
);
// Register OPMODE 
always@(posedge CLK or posedge RSTOPMODE)
begin
    if(RSTOPMODE)
        OPMODE_reg <= 8'b0;
    else if (CEOPMODE)
        OPMODE_reg <= OPMODE;
end
// Pre- Adder / Subtractor 
always@(*)
begin
    case(OPMODE_reg[6])
    1'b0: Pre_adder = DStageOne + BStageOne ;
    1'b1: Pre_adder = DStageOne - BStageOne ;
    endcase
end

assign Mux_PreAdder = (OPMODE_reg[4] == 1'b1) ? Pre_adder : BStageOne;

// Second Stage FF and Mux
MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH1)) BregStageTwo
(
    .in(Mux_PreAdder),
    .clk(CLK),
    .CE(CEB),
    .rst(RSTB),
    .enable(B1REG),
    .out(B1reg)
);
MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH1)) AregStageTwo
(
    .in(AStageOne),
    .clk(CLK),
    .CE(CEA),
    .rst(RSTA),
    .enable(A1REG),
    .out(A1reg)
);
// Assign B cummlative Out for Another Slice of DSP
assign BCOUT = B1reg ;

// Multiply Logic
assign Multiply_out = A1reg * B1reg ;

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH2)) MregStage
(
    .in(Multiply_out),
    .clk(CLK),
    .CE(CEM),
    .rst(RSTM),
    .enable(MREG),
    .out(InOneMuxX)
);
// Assign M as Out of Mux
assign M = InOneMuxX ;

// Mux X logic
assign MuxX_out = (OPMODE_reg[1:0] == 2'b00) ? 48'b0 : (OPMODE_reg[1:0] == 2'b01) ? {12'b0,InOneMuxX}: 
                  (OPMODE_reg[1:0] == 2'b10) ? PCOUT : {D[11:0],A,B};

// Mux Z logic
assign MuxZ_out = (OPMODE_reg[3:2] == 2'b00) ? 48'b0 : (OPMODE_reg[3:2] == 2'b01) ? PCIN : 
                  (OPMODE_reg[3:2] == 2'b10) ? PCOUT : CStageOne;

// Carry In Mux and its Stage
assign CarryInMux_out = (CARRYINSEL == "OPMODE5") ? OPMODE_reg[5] : (CARRYINSEL == "CARRYIN") ? CARRYIN : 1'b0;
MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH4)) CarryInregStage
(
    .in(CarryInMux_out),
    .clk(CLK),
    .CE(CECARRYIN),
    .rst(RSTCARRYIN),
    .enable(CARRYINREG),
    .out(CIN)
);

// Post Adder , Subtractor Stage 
assign {CarryOut_PostAdder,Post_Adder_Sub_out} = (OPMODE_reg[7]==1'b0) ?  (MuxZ_out + MuxX_out + CIN) : (MuxZ_out - MuxX_out - CIN) ;

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH3)) PostAdderStage
(
    .in(Post_Adder_Sub_out),
    .clk(CLK),
    .CE(CEP),
    .rst(RSTP),
    .enable(PREG),
    .out(P)
);
// Assign PCOUT 
assign PCOUT = P;

MuxFF #(.RSTTYPE(RSTTYPE),.WIDTH(WIDTH4)) CarryOutStge
(
    .in(CarryOut_PostAdder),
    .clk(CLK),
    .CE(CECARRYIN),
    .rst(RSTCARRYIN),
    .enable(CARRYOUTREG),
    .out(CARRYOUT)
);
assign CARRYOUTF = CARRYOUT ;
endmodule