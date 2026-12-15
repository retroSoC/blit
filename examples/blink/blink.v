// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module blink #(parameter integer HALF=4)(
  input wire clk, rst,
  output reg led
);
  integer count;
  always @(posedge clk) begin
    if (rst) begin
      count <= 0;
      led <= 0;
    end else if (count == HALF - 1) begin
      count <= 0;
      led <= ~led;
    end else
      count <= count + 1;
  end
endmodule
