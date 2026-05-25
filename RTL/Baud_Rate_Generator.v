module baud_rate_gen(input clk, rst,
                     output rx_enb, tx_enb);
reg [12:0]counter_tx;                        // To count the cycles for transmitter
reg [9:0]counter_rx;                         // To count the cycles for receiver

// Design constants
parameter baud_rate = 9600,             // Required Baud Rate
          sampling_factor = 16,
		  clk_freq = 50000000;          // System Clock Frequency
		  
reg [12:0] transmission_cycle = clk_freq / baud_rate;                 //Prescalar of transmitter
reg [9:0] receiver_cycle = clk_freq / (baud_rate * sampling_factor);  //Prescalar of receiver
           
// transmitter Counter
always @(posedge clk or posedge rst) begin
if (rst)
  counter_tx <= 13'd0;
else if (counter_tx == transmission_cycle - 1)  // Without -1 transmitter counter will count 5209
  counter_tx <= 13'd0;
else
  counter_tx <= counter_tx + 1'b1;
end

// Receiver Counter
always @(posedge clk or posedge rst) begin
if (rst)
  counter_rx <= 10'd0;
else if (counter_rx == receiver_cycle - 1)    // Without -1 receiver counter will count 326
  counter_rx <= 10'd0;
else
  counter_rx <= counter_rx + 1'b1;
end

// Transmitter enable
assign tx_enb = (counter_tx == 0) ? 1'b1 : 1'b0;   // If counter completes counts of 5208, trasmitter will be enabled 
// Receiver enable
assign rx_enb = (counter_rx == 0) ? 1'b1 : 1'b0;   // If counter completes counts of 325, receiver will be enabled

endmodule