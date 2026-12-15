import uvm_pkg::*; // for uvm test, phase, etc

`include "uvm_macros.svh"

class hello_test extends uvm_test;
	`uvm_component_utils(hello_test) //registet this class with the factory

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual task run_phase(uvm_phase phase);
	//	phase.raise_objection(this);
		`uvm_info("HELLO", "Hello, uvm.", UVM_LOW)
		#10ns;
		`uvm_info("HELLO", "Done after 10ns", UVM_LOW)
	//	phase.drop_objection(this);
	endtask
endclass
