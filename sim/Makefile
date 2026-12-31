# sim/Makefile: build and run the wb-mailbox UVM testbench with VCS
# Usage:  make run TEST=hello_test     (from inside sim/)

TEST ?= hello_test
SEED ?= 1

SRCS = ../rtl/sync_fifo.sv \
       ../rtl/wb_mailbox.sv \
       ../tb/if/wb_if.sv \
       ../tb/agent/wb_seq_item.sv \
       ../tb/agent/wb_driver.sv \
       ../tb/agent/wb_monitor.sv \
       ../tb/agent/wb_agent.sv \
       ../tb/seq/wb_smoke_seq.sv \
       ../tb/tests/smoke_test.sv \
       ../tb/tests/hello_test.sv \
       ../tb/tb_top.sv

VCS_FLAGS = -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps

.PHONY: all compile run clean

all: run

compile: simv

simv: $(SRCS)
	vcs $(VCS_FLAGS) $(SRCS) -l compile.log

run: simv
	./simv +UVM_TESTNAME=$(TEST) +ntb_random_seed=$(SEED) +UVM_NO_RELNOTES -l $(TEST)_$(SEED).log

clean:
	rm -rf simv simv.daidir csrc ucli.key vc_hdrs.h *.log
