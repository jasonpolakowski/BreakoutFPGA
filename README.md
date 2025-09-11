# BreakoutFPGA
An approximate clone of the Atari game 'Breakout' for the Basys 3 FPGA board.
By Jason Polakowski, Aug - Sep, 2025.

TO IMPORT AND BUILD PROJECT:
1. If you haven't previously installed the Basys 3 board files in Vivado, follow the tutorial here: https://digilent.com/reference/programmable-logic/guides/installing-vivado-and-vitis#install_digilent_s_board_files
2. Create a new project in Vivado. Give it a name and location, and hit 'Next'.
3. Make sure 'RTL Project' is checked, and hit 'Next'.
4. Set the target language as Verilog and add all of the files from /sources. Hit 'Next'.
5. Add the constraint file from /constraints. Hit 'Next'.
6. Click on 'Boards', and select 'Basys3'. Hit 'Next'.
7. Hit 'Finish'.
8. In the 'Sources" window, right click on 'breakout_top', and select 'Set as Top'. If the file is already set as top, the option will be grayed out.
9. In the flow navigator (left side), click 'Run Synthesis'.
10. When you get a pop-up saying that systhesis has completed, check 'Run Implementation', and click 'OK'.
11. When you get a pop-up saying that implementation has completed, check 'Generate Bitstream', and click 'OK'.
12. When you get a pop-up saying that bitstream generation has completed, check 'Open Hardware Manager', and click 'OK'.
13. In the green bar at the top of the window, click 'Open target' and 'Auto Connect'. If your board is plugged into USB, Vivado should detect it.
14. Click 'Program device' and 'Program'.

Uses a USB mouse to control the paddle and VGA for video output.
Your score (the number of bricks broken) is tracked on the 7-segment display.
The number of lives remaining is tracked by the LED array. When no lights remain, it's game over.
Left-click to launch the ball, and move the mouse left and right to control the paddle.
