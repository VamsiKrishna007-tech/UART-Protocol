///////////////////// TRANSMITTER MODULE /////////////////////////////


module transmitter( input clk, rst,wr_enb, tx_enb, input [7:0]data_in,
                    output reg tx, output busy);
reg [7:0]temp_data;     // internal temporary data storage
reg [1:0]state = idle;
reg [2:0]counter;       // counter to identify bits position while transmitting
parameter idle  = 2'b00,
          start = 2'b01,
          data  = 2'b10,
          stop  = 2'b11;


always @(posedge clk) begin 
if (rst) begin
 tx <= 1'b1;           // Start bit = 1  
 temp_data <= 8'd0;
 state <= idle;
 counter <= 3'd0;
else
 state <= next_state;
end
end
always @(*) begin
case (state)
idle: begin 
	   tx <= 1'b1;
	   if(wr_enb == 1) begin
        next_state <= start;
		temp_data <= data_in;
		counter <= 3'h0;
	   end
	   else
	    next_state <= idle;
	  end
	  
start: begin 
		if(tx_enb ==1) begin
		 next_state <= data;
		 tx <= 1'b0;          // Start bit = 0
		end
		else
		 next_state <= start;
	   end
	   
data: begin
       if(tx_enb ==1) begin
	    tx <= temp_data[counter]; // Bit by bit trasmission 
	    if (counter == 3'h7)
		 next_state <= stop;
		else
		 counter <= counter + 1'h1;
	   end
	  end
	 
stop: begin
	   if(tx_enb ==1) begin
	    tx <= 1'b1;
		next_state <= idle;
	   else
	    next_state <= stop;
	  end
	 end

default: begin
	      tx <= 1'b1;
		  next_state <= idle;
		 end
endcase
end
assign busy = (next_state != idle);

endmodule	