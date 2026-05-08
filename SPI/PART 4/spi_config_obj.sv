package spi_config_pkg;
  import uvm_pkg::*;
  import master_config_pkg::*;
  import slave_config_pkg::*;
  import ram_config_pkg::*;
  `include "uvm_macros.svh"

  class spi_config_obj extends uvm_object;
    `uvm_object_utils(spi_config_obj)

    master_config_obj master_config;
    slave_config_obj  slave_config;
    ram_config_obj    ram_config;

    function new(string name = "spi_config_obj");
      super.new(name);

      // create sub-configs so they are never null
      // NOTE: create uvm_objects without passing 'this' (which is not a uvm_component)
      master_config = master_config_obj::type_id::create("master_config");
      slave_config  = slave_config_obj::type_id::create("slave_config");
      ram_config    = ram_config_obj::type_id::create("ram_config");
    endfunction

  endclass
endpackage
