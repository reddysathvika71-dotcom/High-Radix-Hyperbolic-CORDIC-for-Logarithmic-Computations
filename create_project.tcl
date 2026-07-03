# create_project.tcl
# Vivado TCL script to automate HGH-CORDIC Log2 project creation

set project_name "High_Radix_CORDIC_Log2"
set project_dir "./Vivado_Project"

# Create project
create_project -force $project_name $project_dir -part xc7a35tcsg324-1

# Add source files
add_files [glob ./src/*.v]

# Add constraints
if {[file exists ./src/timing.xdc]} {
    add_files -fileset constrs_1 ./src/timing.xdc
}

# Add simulation files
add_files -fileset sim_1 ./testbench/tb_hgh_cordic.v

# Set top modules
set_property top top_module [current_fileset]
set_property top tb_hgh_cordic [get_filesets sim_1]

# Set active simulation
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "======================================================================"
puts " Project $project_name created successfully!"
puts " To open the project in Vivado GUI, open Vivado_Project/$project_name.xpr"
puts "======================================================================"
