import m5
from m5.objects import *

# Create system
system = System()
system.clk_domain = SrcClockDomain(clock="1GHz", voltage_domain=VoltageDomain())
system.mem_mode = "timing"
system.mem_ranges = [AddrRange("512MB")]

# CPU
system.cpu = TimingSimpleCPU()

# System bus
system.membus = SystemXBar()

# Connect CPU ports directly to membus (no fancy cache objects)
system.cpu.icache_port = system.membus.slave
system.cpu.dcache_port = system.membus.slave

# Memory controller
system.mem_ctrl = DDR3_1600_8x8(range=system.mem_ranges[0])
system.mem_ctrl.port = system.membus.master

# Interrupt controller
system.cpu.createInterruptController()

# Enable larger page size in TLBs (virtual memory exploration)
system.cpu.itb.page_size = "64kB"
system.cpu.dtb.page_size = "64kB"

# Run hello world
process = Process()
process.cmd = ["tests/test-progs/hello/bin/x86/linux/hello"]
system.cpu.workload = process
system.cpu.createThreads()

root = Root(full_system=False, system=system)
m5.instantiate()

print("Starting simulation with 64KB virtual memory pages...")
exit_event = m5.simulate()
print("Exiting @ tick %i because %s" % (m5.curTick(), exit_event.getCause()))

