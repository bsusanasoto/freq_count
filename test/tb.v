`default_nettype none
`timescale 1ns / 1ps

/* This testbench just instantiates the module and makes some convenient wires
   that can be driven / tested by the cocotb test.py.
*/
module tb_freq_counter;

  // Dump the signals to a FST file. You can view it with gtkwave or surfer.
/*  initial begin
/*    $dumpfile("tb.fst");
/*    $dumpvars(0, tb);
/*    #1;
/*  end

  // Wire up the inputs and outputs:
  reg        clk, rst_n, ena;
    reg  [7:0] ui_in;
    wire [7:0] uo_out;
    reg  [7:0] uio_in;
    wire [7:0] uio_out, uio_oe;

  // Replace tt_um_example with your module name:
  tt_um_freq_count dut (
        .ui_in(ui_in), .uo_out(uo_out),
        .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe),
        .ena(ena), .clk(clk), .rst_n(rst_n)
    );

    // Reloj 1 MHz (periodo 1000 ns)
    initial clk = 0;
    always #500 clk = ~clk;

    // Generador de entrada: half_ns controla la frecuencia
    // half_ns = 1e9 / (2 * freq_hz)
    reg [31:0] half_ns = 25000;   // default 20 kHz
    initial begin
        ui_in[0] = 0;
        forever #(half_ns) ui_in[0] = ~ui_in[0];
    end

    // Monitor de strobe: verifica que dure 1 ciclo
    integer strobe_cycles = 0;
    integer strobe_val    = 0;
    reg     prev_strobe   = 0;

    always @(posedge clk) begin
        if (!rst_n) begin
            strobe_cycles = 0;
            prev_strobe   = 0;
        end else begin
            if (uo_out[7]) begin
                strobe_cycles = strobe_cycles + 1;
                if (!prev_strobe) strobe_val = uo_out[6:0];
            end else if (prev_strobe) begin
                if (strobe_cycles != 1)
                    $display("ERROR: strobe duro %0d ciclos (esperado 1)", strobe_cycles);
                else
                    $display("[%0t] STROBE OK: count=%0d", $time, strobe_val);
                strobe_cycles = 0;
            end
            prev_strobe = uo_out[7];
        end
    end

    // Estimulo
    initial begin
        rst_n  = 0;
        ena    = 1;
        ui_in  = 8'h00;
        uio_in = 8'h00;

        #2000;
        rst_n = 1;

        // 20 kHz -> esperado 20
        half_ns = 25000;
        $display("\n--- 20 kHz (esperado count=20) ---");
        #3000000;  // 3 ms = 3 ventanas

        // 40 kHz -> esperado 40
        half_ns = 12500;
        $display("\n--- 40 kHz (esperado count=40) ---");
        #3000000;

        // 100 kHz -> esperado 100
        half_ns = 5000;
        $display("\n--- 100 kHz (esperado count=100) ---");
        #3000000;

        // 0 Hz (DC) -> esperado 0
        half_ns = 1000000000;
        $display("\n--- 0 Hz (esperado count=0) ---");
        #3000000;

        $display("\nSimulacion completa.");
        $finish;
    end

endmodule
