# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles
import numpy as np
import pandas as pd

@cocotb.test()
async def test_project(dut):
    dut._log.info("Start")

    input_data = pd.read_csv("input.txt", header=None).to_numpy()
    output_data = pd.read_csv("output.txt", header=None).to_numpy()
    T = input_data.shape[0]

    # Set the clock period to 10 us (100 KHz)
    clock = Clock(dut.clk, 10, units="us")
    cocotb.start_soon(clock.start())

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)

    dut.rst_n.value = 1
    dut._log.info("Test project behavior")
    for i in range(T):
        input_value = input_data[i]
        output_value = output_data[i, :]

        dut.ui_in.value = int(input_value) & 0xFF
        for j in range(8):
            for _ in range(7):
                await ClockCycles(dut.clk, 1)
                odd = dut.uo_out.value.integer
                even = dut.uio_out.value.integer
            assert odd == output_value[2*j]
            assert even == output_value[2*j+1]