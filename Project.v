// Name : Hamed Ahmad Musleh; 
// ID : 1221036;
// Sec : 4;
module Behavioral_method(A, B, S, clk, Greater, Smaller, Equal); 
	input [5:0] A, B;
    input clk;
	reg [5:0] a, b;
	reg s;
	input S;
    reg G, L, EQ;
	output reg Greater, Smaller, Equal;
	
	// Reg for input bits 
	always @(posedge clk)begin
		a <= A;
		b <= B;
		s <= S;
	end

    always @(a or b or s) begin
        // Reset outputs to avoid unintended latches
        G = 0;
        L = 0;
        EQ = 0;

        if (s == 0) begin
            // Unsigned comparison logic (s == 0)
            if (a > b) begin
                G = 1;
            end else if (a < b) begin
                L = 1;
            end else begin
                EQ = 1;
            end
        end else begin
            // Signed comparison logic (s == 1)
            if (a[5] == 0 && b[5] == 0) begin
                // Both positive (compare the lower 5 bits)
                if (a[4:0] > b[4:0]) begin
                    G = 1;
                end else if (a[4:0] < b[4:0]) begin
                    L = 1;
                end else begin
                    EQ = 1;
                end
            end else if (a[5] == 1 && b[5] == 0) begin
                // a is negative, b is positive (a < b)
                L = 1;
            end else if (a[5] == 0 && b[5] == 1) begin
                // a is positive, b is negative (a > b)
                G = 1;
            end else begin
                // Both negative (compare the lower 5 bits)
                if (a[4:0] > b[4:0]) begin
                    L = 1; // Larger negative number is smaller
                end else if (a[4:0] < b[4:0]) begin
                    G = 1; // Smaller negative number is greater
                end else begin
                    EQ = 1;
                end
            end
        end
    end
	// Reg for Output
	always @(posedge clk)begin
		Greater <= G;
		Smaller <= L;
		Equal <= EQ;
	end
endmodule


module test;
	reg [5:0] a,b;
	reg clk , s;
	wire G , L, E;									
	wire G_Behavioral , L_Behavioral, EQ_Behavioral;
	integer X = 0;
	
	Structural U5(a, b, s, clk, G, L, E);
	Behavioral_method U6(a, b, s, clk, G_Behavioral, L_Behavioral, EQ_Behavioral);
	initial 
		begin
			a = 0;
			b = 0;
			clk = 0;
			s = 0;
			repeat (16384) begin
				#24 clk = ~clk;
			end
		if (X == 0 )
			$display("\n**********************************************\n\n\n                 PASS\n\n\n**********************************************");
		else 
			$display("\n**********************************************\nFAILED Comparator, please check and try again\n\n\n**********************************************");
			#1 $finish;
		end	
	always @(posedge clk) begin
    #24;  // CLK DEALAY 
    $display("Time:%0d : a= %b, b= %b, sel: %b ---> greater=%b, equal=%b, smaller=%b",$time, a, b, s, G, E, L);
    #1 {a, b, s} = {a, b, s} + 1;
  end	
  always @(posedge clk)begin
	  #24;
	  if({G_Behavioral, L_Behavioral, EQ_Behavioral} != {G, L, E})begin
		X = 1;
		$display("FAIL Structural at Time: %d, A: %d, B: %d, G: %b, EQ: %b, L: %b, Sel: %b", $time, a, b, G, E, L, s);
        $display("Behavioral Time at: %d, A: %d, B: %d, G: %b, EQ: %b, L: %b. Sel: %b\n", $time, a, b, G_Behavioral, EQ_Behavioral, L_Behavioral, s);   
	  end
	  #1;
		$display("Time in Structural: %d, A: %d, B: %d, G: %b, EQ: %b, L: %b", $time, a, b, G, E, L);
        $display("Time in Behavioral: %d, A: %d, B: %d, G: %b, EQ: %b, L: %b\n**********************************************", $time, a, b, G_Behavioral, EQ_Behavioral, L_Behavioral);	  
  end

endmodule

module one_bit_compare(a,b,G,L,EQ);
	input a ,b ;
	wire not_b ,not_a;
	output EQ,G,L;
	not #3(not_a,a);
	not #3(not_b,b);
	and #8(G,a,not_b);
	and #8(L,not_a,b);
	nor #5(EQ,G,L);
endmodule	
// D flip-flop forinput
module D_FF (Q, D, CLK);	
	input CLK;
	input D;
	output reg Q;
    always @(posedge CLK) begin
        Q <= D;
    end

endmodule

// D flip-flop for out
module D_FF_Out (Q, D, CLK);	
	input CLK;
	input D;
	output reg Q;
    always @(posedge CLK) begin
        Q <= D;
    end

endmodule

module mux2_1(a, b, s, Y);
	input a, b, s;
	output Y;
    wire s_bar;   // Wire for not s
    wire and_a;   // Wire for AND output with a and s'
    wire and_b;   // Wire for AND output with b and s

    // NOT Gate
    not #3(s_bar, s);

    // AND Gates
    and #8(and_a, a, s_bar);  // and_a = a AND s'
    and #8(and_b, b, s);      // and_b = b AND s

    // OR Gate
    or #8(Y, and_a, and_b);   // Y = and_a OR and_b

endmodule

module Structural(a, b, s, CLK, Grater, Smaller, Equal);
    input [5:0] a, b;
    input CLK, s;
	wire S;
	wire [5:0] A, B;
	output Grater, Smaller, Equal;
	wire Grater_Mux, Smaller_Mux, Equal_Mux;	
	
    // Outputs of the unsigned_method
    wire unsigned_G, unsigned_L, unsigned_EQ; 
	// Flip-Flops for bits of b
	D_FF b5(B[5], b[5], CLK);  // Flip-Flop for bit b[5]
	D_FF b4(B[4], b[4], CLK);  // Flip-Flop for bit b[4]
	D_FF b3(B[3], b[3], CLK);  // Flip-Flop for bit b[3]
	D_FF b2(B[2], b[2], CLK);  // Flip-Flop for bit b[2]
	D_FF b1(B[1], b[1], CLK);  // Flip-Flop for bit b[1]
	D_FF b0(B[0], b[0], CLK);  // Flip-Flop for bit b[0]

	// Flip-Flops for bits of a
	D_FF a5(A[5], a[5], CLK);  // Flip-Flop for bit a[5]
	D_FF a4(A[4], a[4], CLK);  // Flip-Flop for bit a[4]	
	D_FF a3(A[3], a[3], CLK);  // Flip-Flop for bit a[3]
	D_FF a2(A[2], a[2], CLK);  // Flip-Flop for bit a[2]
	D_FF a1(A[1], a[1], CLK);  // Flip-Flop for bit a[1]
	D_FF a0(A[0], a[0], CLK);  // Flip-Flop for bit a[0]
	
	//Flip-Flops for s
	D_FF ss(S, s, CLK);
    // Outputs of the signed_method
    wire signed_G, signed_L, signed_EQ;
	
	signed_method F1(A, B, signed_G , signed_L, signed_EQ);
	unsigned_method F2(A, B, unsigned_G, unsigned_L, unsigned_EQ);	
	
    //Mux2x1=>   a           b      s    out
	mux2_1 U3(unsigned_G, signed_G, S, Grater_Mux);
	mux2_1 U4(unsigned_L, signed_L, S, Smaller_Mux);
	mux2_1 U5(unsigned_EQ, signed_EQ, S, Equal_Mux);
	
    // Output flip-flops
	D_FF_Out U1(Grater, Grater_Mux, CLK);
    D_FF_Out U2(Smaller, Smaller_Mux, CLK);
    D_FF_Out U7(Equal, Equal_Mux, CLK);

endmodule

module signed_method(a, b, G, L, EQ);
    input [5:0] a, b;
    output G, L, EQ;

    wire sign_a, sign_b, sign_g, sign_l, sign_eq;
    wire mag_g, mag_l, mag_eq;
    wire w1, w2;
	wire not_sign_a;
	
    // Extract sign bits
	and #8(sign_a , a[5], 1);
	and #8(sign_b , b[5], 1);
	not #3(not_sign_a, sign_a);
	
    // One-bit comparison for the sign bits
    one_bit_compare sign_compare(sign_a, sign_b, sign_g, sign_l, sign_eq);

    // Magnitude comparison (ignoring sign)
    unsigned_method mag_compare({1'b0, a[4:0]}, {1'b0, b[4:0]}, mag_g, mag_l, mag_eq);

    // Combine results for signed comparison
    // a > b
    wire mag_g_neg, mag_l_neg;
    and #8(mag_g_neg, mag_l, sign_a, sign_b); // Flip magnitude logic for negatives
    and #8(w1, sign_eq, mag_g, not_sign_a);      // Use normal magnitude if positive
    or #8(G, sign_l, w1, mag_g_neg);

    // a < b 
    and #8(mag_l_neg, mag_g, sign_a, sign_b); // Flip magnitude logic for negatives
    and #8(w2, sign_eq, mag_l, not_sign_a);      // Use normal magnitude if positive
    or #8(L, sign_g, w2, mag_l_neg);

    // a == b
    and #8(EQ, sign_eq, mag_eq); // Both sign and magnitude must match
endmodule

module unsigned_method(a,b, Grater, Smaller, Equal);
	input [5:0] a , b ;
	wire [4:0]w_g,w_l;	
	output reg Grater, Smaller, Equal;
	wire l5,l4,l3,l2,l1,l0,g5,g4,g3,g2,g1,g0,eq5,eq4,eq3,eq2,eq1,eq0;
	wire W_G,W_L,W_EQ;
	wire [5:0] nb,na;
	
	not #3(nb[5],b[5]);
	not #3(nb[4],b[4]);
	not #3(nb[3],b[3]);
	not #3(nb[2],b[2]);
	not #3(nb[1],b[1]);
	not #3(nb[0],b[0]);
		 
	not #3(na[5],a[5]);
	not #3(na[4],a[4]);
	not #3(na[3],a[3]);
	not #3(na[2],a[2]);
	not #3(na[1],a[1]);
	not #3(na[0],a[0]);
	
	and #8(g5,a[5],nb[5]);
	and #8(g4,a[4],nb[4]);
	and #8(g3,a[3],nb[3]);
	and #8(g2,a[2],nb[2]);
	and #8(g1,a[1],nb[1]);
	and #8(g0,a[0],nb[0]);
	
	and #8(l5,na[5],b[5]);
	and #8(l4,na[4],b[4]);
	and #8(l3,na[3],b[3]);
	and #8(l2,na[2],b[2]);
	and #8(l1,na[1],b[1]);
	and #8(l0,na[0],b[0]);
	
	nor #5(eq5,l5,g5);
	nor #5(eq4,l4,g4);
	nor #5(eq3,l3,g3);
	nor #5(eq2,l2,g2);
	nor #5(eq1,l1,g1);
	nor #5(eq0,l0,g0);
	
	
	and #8(w_g[4],eq5,g4);
	and #8(w_g[3],eq5,eq4,g3);
	and #8(w_g[2],eq5,eq4,eq3,g2);
	and #8(w_g[1],eq5,eq4,eq3,eq2,g1);
	and #8(w_g[0],eq5,eq4,eq3,eq2,eq1,g0);	 
	
	
	and #8(w_l[4],l4,eq5);
	and #8(w_l[3],eq5,eq4,l3);
	and #8(w_l[2],eq5,eq4,eq3,l2);
	and #8(w_l[1],eq5,eq4,eq3,eq2,l1);
	and #8(w_l[0],eq5,eq3,eq4,eq2,eq1,l0);	 
	
	or #8(Grater,g5,w_g[0],w_g[1],w_g[2],w_g[3],w_g[4]);
	and #8(Equal,eq5,eq4,eq3,eq2,eq1,eq0);
	or #8(Smaller,l5,w_l[0],w_l[1],w_l[2],w_l[3],w_l[4]);
endmodule


