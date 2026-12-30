# test_fifo_ctypes.py -- drives the 16-entry FIFO (fifo.sv) through
# cocotb/VPI on sv++ and checks it against the same C golden model
# (fifo_ref.c) used by the DPI-C testbench, loaded via Python ctypes.
import ctypes
import os
import pathlib
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

EXT = "dylib" if os.uname().sysname == "Darwin" else "so"
LIB = pathlib.Path(__file__).resolve().parent / f"build/libfifo_ref.{EXT}"


def load_ref():
    lib = ctypes.CDLL(str(LIB))
    lib.fifo_create.argtypes = [ctypes.c_int]
    lib.fifo_create.restype = ctypes.c_void_p
    lib.fifo_destroy.argtypes = [ctypes.c_void_p]
    lib.fifo_push.argtypes = [ctypes.c_void_p, ctypes.c_uint8]
    lib.fifo_push.restype = ctypes.c_int
    lib.fifo_count.argtypes = [ctypes.c_void_p]
    lib.fifo_count.restype = ctypes.c_int
    return lib


@cocotb.test()
async def test_fifo_matches_c_ref(dut):
    lib = load_ref()
    ref = lib.fifo_create(16)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst_n.value = 0
    dut.wr_en.value = 0
    dut.rd_en.value = 0
    dut.wr_data.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)

    found_bug = False
    for i in range(16):
        dut.wr_en.value = 1
        dut.wr_data.value = (0xA0 + i) & 0xFF
        await RisingEdge(dut.clk)
        dut.wr_en.value = 0
        lib.fifo_push(ref, (0xA0 + i) & 0xFF)
        await RisingEdge(dut.clk)
        dut_full = int(dut.full.value)
        ref_cnt = lib.fifo_count(ref)
        ref_full = 1 if ref_cnt == 16 else 0
        if dut_full != ref_full:
            dut._log.info(
                f"mismatch at push {ref_cnt}: "
                f"DUT full={dut_full}, C ref full={ref_full}"
            )
            found_bug = True
            break

    lib.fifo_destroy(ref)
    assert found_bug, "expected 16-entry FIFO full-at-15 bug"
    dut._log.info("verdict: ctypes C ref caught DUT full=1 at count 15")
