/*
Module HC_SR04 Ultrasonic Sensor

This module will detect objects present in front of the range, and give the distance in mm.

Input:  clk_50M - 50 MHz clock
        reset   - reset input signal (Use negative reset)
        echo_rx - receive echo from the sensor

Output: trig    - trigger sensor for the sensor
        op     -  output signal to indicate object is present.
        distance_out - distance in mm, if object is present.
*/

// module Declaration
module t1b_ultrasonic(
    input clk_50M, reset, echo_rx,
    output reg trig,
    output op,
    output wire [15:0] distance_out
);

initial begin
    trig = 0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////
localparam IDLE = 2'b00 , TRIG = 2'b01 , ECHO = 2'b10;
reg [20-1:0] threashold = 20'b0110011;
reg [20-1:0] counter = 20'b0 ;
reg [32-1:0] distance_cntr = 32'b0;
reg [2-1:0] state = IDLE;
//reg [16-1:0] factor_num = 16'b010001 , factor_den = 16'b0100111000100;
reg [32-1:0] distance_temp = 32'b0;
always @(posedge clk_50M , negedge reset) begin 
   if(!reset) begin
	state <= IDLE;
	counter <= 20'b0;
	threashold <= 20'b0110011;	
	end
	
	else begin 
	   case(state)
		
		IDLE : begin
	      distance_cntr <= 32'b0;	
			
		   if(counter < threashold) begin 
			   counter <= counter + 20'b01;
				state <= IDLE;
				trig <= 1'b0;
			end
			else begin 
			   state <= TRIG;
				counter <= 20'b0;
				threashold <= 20'b0111110011;
			   trig <= 1'b1;
			end
		end
		
		TRIG: begin 
		   if(counter < threashold) begin 
			   counter <= counter + 20'b01;
				state <= TRIG;
				trig <= 1'b1;
			end
			else begin 
			   state <= ECHO;
				counter <= 20'b0;
				threashold <= 20'b010010010011111110101;
				distance_cntr <= 32'b0;	
				trig <= 1'b0;
			end
		end
		
		ECHO: begin 
		   
		   if(counter < threashold) begin 
			   counter <= counter + 20'b01;
				state <= ECHO;
				trig <= 1'b0;
			end
			else begin 
			   state <= TRIG;
				counter <= 20'b0;
				threashold <= 20'b0111110011;
				trig <= 1'b1;
			end
			if(echo_rx) distance_cntr <= distance_cntr + 32'b01;
			else begin 
			distance_cntr <= distance_cntr;
			distance_temp <= distance_cntr * 17 / 5000;
			end
		end
		
		endcase
	end

end

//always @(*) begin 
//   case(state)
//	IDLE : begin 
//	   trig = 1'b0;
//		
//	end
//	
//	TRIG : begin 
//	   trig = 1'b1;
//	end
//	
//	ECHO : begin
//	trig = 1'b0;
//	end
//	endcase
//end

assign distance_out = distance_temp[16-1:0];//((state == ECHO) && ~echo_rx) ? distance_cntr[16:1] * sound_speed : distance_out;
assign op = (distance_out < 70) ? 1'b1 : 1'b0;
//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
