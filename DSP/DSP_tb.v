module DSP_tb();
parameter A0REG_tb = 1'b0;
parameter A1REG_tb = 1'b1;
parameter B0REG_tb = 1'b0;
parameter B1REG_tb = 1'b1;
parameter CREG_tb = 1'b1 ;
parameter DREG_tb = 1'b1 ;
parameter MREG_tb = 1'b1 ;
parameter PREG_tb = 1'b1;
parameter CARRYINREG_tb = 1'b1;
parameter CARRYOUTREG_tb = 1'b1 ;
parameter OPMODEREG_tb = 1'b1 ;
parameter CARRYINSEL_tb = "OPMODE5";
parameter B_INPUT_tb = "DIRECT";
parameter RSTTYPE_tb = "SYNC";
parameter WIDTH1_tb = 'd18;
parameter WIDTH2_tb = 'd36;
parameter WIDTH3_tb = 'd48;
parameter WIDTH4_tb = 1'b1;

reg    [17:0]  A_tb;
reg    [17:0]  B_tb;
reg    [47:0]  C_tb;
reg    [17:0]  D_tb;
reg            CARRYIN_tb;
reg    [17:0]  BCIN_tb; 
reg            CLK_tb;
reg    [7:0]   OPMODE_tb;
reg            CEA_tb;
reg            CEB_tb;
reg            CEC_tb;
reg            CED_tb;
reg            CECARRYIN_tb;
reg            CEM_tb;
reg            CEOPMODE_tb;
reg            CEP_tb;
reg            RSTA_tb;
reg            RSTB_tb;
reg            RSTC_tb;
reg            RSTD_tb;
reg            RSTM_tb;
reg            RSTCARRYIN_tb;
reg            RSTOPMODE_tb;
reg            RSTP_tb;
reg     [47:0] PCIN_tb;

wire    [35:0]  M_tb;
wire            CARRYOUT_tb;
wire            CARRYOUTF_tb;
wire    [17:0]  BCOUT_tb;
wire    [47:0]  PCOUT_tb;
wire    [47:0]  P_tb;

reg     [35:0]  M_ecpected;
reg             CARRYOUT_expected;
reg             CARRYOUTF_expected;
reg     [17:0]  BCOUT_expected;
reg     [47:0]  PCOUT_expected;
reg     [47:0]  P_expected;

DSP #(.A0REG(A0REG_tb),.A1REG(A1REG_tb),.B0REG(B0REG_tb),.B1REG(B1REG_tb),.CREG(CREG_tb),.DREG(DREG_tb),.MREG(MREG_tb),.PREG(PREG_tb),
      .CARRYINREG(CARRYINREG_tb),.CARRYOUTREG(CARRYOUTREG_tb),.OPMODEREG (OPMODEREG_tb),.CARRYINSEL(CARRYINSEL_tb),.B_INPUT(B_INPUT_tb),.RSTTYPE(RSTTYPE_tb),
      .WIDTH1(WIDTH1_tb),.WIDTH2(WIDTH2_tb),.WIDTH3(WIDTH3_tb),.WIDTH4(WIDTH4_tb)) DUT
(
    .A(A_tb),
    .B(B_tb),
    .C(C_tb),
    .D(D_tb),
    .CARRYIN(CARRYIN_tb),
    .BCIN(BCIN_tb), 
    .CLK(CLK_tb),
    .OPMODE(OPMODE_tb),
    .CEA(CEA_tb),
    .CEB(CEB_tb),
    .CEC(CEC_tb),
    .CED(CED_tb),
    .CECARRYIN(CECARRYIN_tb),
    .CEM(CEM_tb),
    .CEOPMODE(CEOPMODE_tb),
    .CEP(CEP_tb),
    .RSTA(RSTA_tb),
    .RSTB(RSTB_tb),
    .RSTC(RSTC_tb),
    .RSTD(RSTD_tb),
    .RSTM(RSTM_tb),
    .RSTCARRYIN(RSTCARRYIN_tb),
    .RSTOPMODE(RSTOPMODE_tb),
    .RSTP(RSTP_tb),
    .PCIN(PCIN_tb),
    .M(M_tb),
    .CARRYOUT(CARRYOUT_tb),
    .CARRYOUTF(CARRYOUTF_tb),
    .BCOUT(BCOUT_tb),
    .PCOUT(PCOUT_tb),
    .P(P_tb)             
);
//////////////////////// Clock Generator /////////////////////////////////
initial
begin
    CLK_tb = 1'b0;
    forever
    #5 CLK_tb = ~CLK_tb;
end
///////////////////////// Stimulus Generation Initial Block ///////////////////
initial
begin
/////////////////////// 2.1 Reset Operaion ////////////////////
    RSTA_tb = 1'b1;
    RSTB_tb = 1'b1;
    RSTC_tb = 1'b1;
    RSTD_tb = 1'b1;
    RSTCARRYIN_tb = 1'b1;
    RSTM_tb = 1'b1;
    RSTOPMODE_tb = 1'b1;
    RSTP_tb = 1'b1;
    A_tb = $random;
    B_tb = $random;
    C_tb = $random;
    D_tb = $random;
    CARRYIN_tb = $random;
    BCIN_tb = $random; 
    OPMODE_tb = $random;
    CEA_tb = $random;
    CEB_tb = $random;
    CEC_tb = $random;
    CED_tb = $random;
    CECARRYIN_tb = $random;
    CEM_tb = $random;
    CEOPMODE_tb = $random;
    CEP_tb = $random;
    PCIN_tb = $random;
    BCOUT_expected = 'b0;
    M_ecpected = 'b0;
    P_expected = 'b0;
    PCOUT_expected = 'b0;
    CARRYOUT_expected = 'b0;
    CARRYOUTF_expected = 'b0;
    @(negedge CLK_tb);
    $display("----------------------------Verify Reset Operation ----------------------");
    if( (P_tb != 48'b0) || (M_tb != 36'b0) || (CARRYOUT_tb != 36'b0) || (CARRYOUTF_tb != 36'b0) || (BCOUT_tb != 18'b0) || (PCOUT_tb != 48'b0) || (P_tb != 48'b0))
        $display("Test Case 1 Failed ");
    else
        $display("Test Case 1 Passed ");
    
//////////////////////// 2.2 Verify DSP Path 1 //////////////////////////
//////////////////////////////////////////////////////////////////////////
    /*
    • This test Verifies  the pre-subtractor, 
        allowing it to propagate and post-subtractor stages by enabling 
        the multiplier output to route through Mux X and the C-port 
        through Mux Z, corresponding to OPMODE = 8'b11011101. 
    • Apply the following input values:  
        A = 20, B = 10, C = 350, and D = 25.
    */
///////////////////////////////////////////////////////////////////////////////
    RSTA_tb = 1'b0;
    RSTB_tb = 1'b0;
    RSTC_tb = 1'b0;
    RSTD_tb = 1'b0;
    RSTCARRYIN_tb = 1'b0;
    RSTM_tb = 1'b0;
    RSTOPMODE_tb = 1'b0;
    RSTP_tb = 1'b0;
    CEA_tb = 1'b1;
    CEB_tb = 1'b1;
    CEC_tb = 1'b1;
    CED_tb = 1'b1;
    CECARRYIN_tb = 1'b1;
    CEM_tb = 1'b1;
    CEOPMODE_tb = 1'b1;
    CEP_tb = 1'b1;
    A_tb = 20;
    B_tb = 10;
    C_tb = 350;
    D_tb = 25;
    CARRYIN_tb = $random;
    BCIN_tb = $random; 
    OPMODE_tb = 8'b1101_1101;
    PCIN_tb = $random;
    BCOUT_expected = 'hf;
    M_ecpected = 'h12c;
    P_expected = 'h32;
    PCOUT_expected = 'h32;
    CARRYOUT_expected = 0;
    CARRYOUTF_expected = 0;
    repeat(4)@(negedge CLK_tb);
    $display("------------------------ Test 2 DSP Path 1 ----------------------------------");
    if((BCOUT_tb != BCOUT_expected) || (M_ecpected != M_tb) || (P_expected != P_tb) || (CARRYOUT_expected != CARRYOUT_tb) || (PCOUT_expected != PCOUT_tb))
        $display("Test Case 2 Failed ");
    else 
        $display("Test Case 2 Passed ");

////////////////////////////////// 2.3 Test Case 3 Verify DSP path 2 /////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////
    /*
        • This test path evaluates the pre-addition allowing it to 
            propagate and post-addition stages by enabling the zeros to route 
            through Mux X and Mux Z, corresponding to OPMODE = 8'b00010000. 
        • Apply the following input values:  
            A = 20, B = 10, C = 350, and D = 25.  
    */
///////////////////////////////////////////////////////////////////////////////
    A_tb = 20;
    B_tb = 10;
    C_tb = 350;
    D_tb = 25;
    CARRYIN_tb = $random;
    BCIN_tb = $random; 
    OPMODE_tb = 8'b0001_0000;
    PCIN_tb = $random;
    BCOUT_expected = 'h23;
    M_ecpected = 'h2bc;
    P_expected = 'h0;
    PCOUT_expected = 'h0;
    CARRYOUT_expected = 0;
    CARRYOUTF_expected = 0;
    repeat(3)@(negedge CLK_tb);
    $display("------------------------ Test 3 DSP Path 2 ----------------------------------");
    if((BCOUT_tb != BCOUT_expected) || (M_ecpected != M_tb) || (P_expected != P_tb) || (CARRYOUT_expected != CARRYOUT_tb) || (PCOUT_expected != PCOUT_tb))
        $display("Test Case 3 Failed ");
    else 
        $display("Test Case 3 Passed ");

////////////////////////////////// 2.4 Test Case 4 Verify DSP path 3 /////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////
    /*
        • This test path has no pre-addition/subtractor (doesn’t allow it 
            to propagate) and allows post-addition stages by enabling the P 
            feedback to route through Mux X and Mux Z, corresponding to 
            OPMODE = 8'b00001010. 
        • Apply the following input values:  
            A = 20, B = 10, C = 350, and D = 25. 
    */
///////////////////////////////////////////////////////////////////////////////
    A_tb = 20;
    B_tb = 10;
    C_tb = 350;
    D_tb = 25;
    CARRYIN_tb = $random;
    BCIN_tb = $random; 
    OPMODE_tb = 8'b0000_1010;
    PCIN_tb = $random;
    BCOUT_expected = 'ha;
    M_ecpected = 'hc8;
    P_expected = 'h0;
    PCOUT_expected = 'h0;
    CARRYOUT_expected = 0;
    CARRYOUTF_expected = 0;
    repeat(3)@(negedge CLK_tb);
    $display("------------------------ Test 4 DSP Path 3 ----------------------------------");
    if((BCOUT_tb != BCOUT_expected) || (M_ecpected != M_tb) || (P_expected != P_tb) || (CARRYOUT_expected != CARRYOUT_tb) || (PCOUT_expected != PCOUT_tb))
        $display("Test Case 4 Failed ");
    else 
        $display("Test Case 4 Passed ");

////////////////////////////////// 2.5 Test Case 5 Verify DSP path 4 /////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////
    /*
        • This test path has no pre-addition/subtractor (doesn’t allow it 
            to propagate) and allows post-subtractor stages by enabling D:A:B 
            Concatenated to route through Mux X and PCIN to Mux Z, 
            corresponding to OPMODE = 8'b10100111. 
        • Apply the following input values:  
            A = 5, B = 6, C = 350, D = 25 and PCIN = 3000  
    */
///////////////////////////////////////////////////////////////////////////////
    A_tb = 5;
    B_tb = 6;
    C_tb = 350;
    D_tb = 25;
    CARRYIN_tb = $random;
    BCIN_tb = $random; 
    OPMODE_tb = 8'b1010_0111;
    PCIN_tb = 3000;
    BCOUT_expected = 'h6;
    M_ecpected = 'h1e;
    P_expected = 'hfe6fffec0bb1;
    PCOUT_expected = 'hfe6fffec0bb1;
    CARRYOUT_expected = 1;
    CARRYOUTF_expected = 1;
    repeat(3)@(negedge CLK_tb);
    $display("------------------------ Test 4 DSP Path 3 ----------------------------------");
    if((BCOUT_tb != BCOUT_expected) || (M_ecpected != M_tb) || (P_expected != P_tb) || (CARRYOUT_expected != CARRYOUT_tb) || (PCOUT_expected != PCOUT_tb))
        $display("Test Case 5 Failed ");
    else 
        $display("Test Case 5 Passed ");
$stop;
end
endmodule