Jason Roes - jason.m.roes@helsinki.fi
023414039

https://github.com/jasonmroes/Scientific-Computing-II

# Introduction:

Gravity is quite significant to everyday life, both at a small scale, and at astronomical ones. It can therefore be of interest to examine the ways masses interact with eachother through the gravitational force. One such instance is the movements of planets, which are dictated through this fundamental force of physics. Neptune was first discovered from inconcsistencies in humanity's understanding of gravity, and the observed movements of Uranus, one of the most clear examples that prove the importance of simulating the movements of bodies under gravity.

# Methods

This simulation uses a classical (newtonian) model of gravity. Time interation is achieved using the velocity verlet algorithm, which consecutively calculates the next position, force on and velocity of every object in the simulation. While the newtonian model is not sufficient to model all real phenomena (mercury's orbital precession was a significant piece of evidence for the theory of general relativity), it remains a useful tool for examining many scenarios and as a tool to teach about important concepts in physics.

# Implementation

    .
    ├── input_output.mod
    ├── orbit.mp4
    ├── report.md
    ├── run
    │   ├── earth_moon.csv
    │   ├── README.md
    │   ├── solar_system.csv
    │   ├── sun_earth.csv
    │   ├── sun_jupiter.csv
    │   └── test_config.csv
    └── src
        ├── io.f90
        ├── main.f90
        ├── README.md
        ├── velocity_verlet.f90
        └── visualisation.py


The main part of the program is contained within 'main.f90', 'io.f90' and 'velocity_verlet.f90'. Roughly, io.f90 contains the subroutines and functions concerned with handling the input (that being the configuration files), and output. Velocity_verlet.f90 contains the functions that implement the velocity_verlet algorithm. Main.f90 contains the main code that ties the various functions and subroutines together in the correct order.


## Configuration
A simulation is defined using a csv file that contains the information necessary to fully define a simulation. Each line corresponds to one variable, and is read by io.f90 to initialise the simulation. From the run/README.md file, the input file should contain:
**At least 2 of the following:**
- dt, real valued. size of a timestep in seconds
- t_end, real valued. End time of the simulation in seconds
- num_steps, integer valued. Amount of iterations of the simulation.

**and all of the following**

- num_objects, integer valued
- m, real valued. Mass of every object in order. Size matching size of num\_objects
- x, real valued. Following format (positions along the axes) x1, y1, z1,     x2, y2, z2, .... Size num_objects * 3
- v, real valued. Following format (velocities along the axes) x1, y1, z1,     x2, y2, z2, .... Size num_objects * 3
- save_interval, integer valued, (default 1): positions are written to the output file every save_interval steps, plus at step 0 and the final step.
- print_interval, integer valued, (default 1): a status report is printed every print_interval steps, plus at the start and end. 0 for only printing beginning and final



## io.f90
io.f90 defines the module input_output, which handles all communication between the program and the outside world. It reads the settings from a configuration file, writes the positions to an output file, and also prints to the terminal. The module defines the simulation data as public variables so that main.f90 and the physics module can use them directly. The variables are read directly as explained in the previous 'config' section. What is defined as "m" in the exercise description is called "print_interval" in the program. What is called "k" in the project description is called "save_interval" in the program.


### Functions
**load_data()**

Takes no arguments. When called, it prompts the user for the relative path of the configuration file, with run/test_config.csv as the default. It reads the file line by line, splits each line into a key and its values, and stores the parameters in the module variables. The array values are kept as text until the number of objects is known. It then checks the input: num_objects must be positive, at least two time parameters must be defined, and the numbers of values given for m, x and v must match num_objects. If so, it allocates m, x and v and fills them. On any error it prints a message and returns, leaving the arrays unallocated. Main detects unallocated arrays and exits in this case.

**store_x(x, save_file_path)**

x: real64 array of size (num_objects, 3). the current positions of all objects.
save_file_path: string, the path of the output file.

Opens the output file in append mode, creating it if it doesn't exist, writes the positions as one line of comma-separated values labelled x, and closes the file. Each call therefore adds one saved time step to the file. Existing contents are never overwritten, so running the program repeatedly with the same path accumulates several runs in the same file. An error message is printed if the file can't be opened.

**print_status(step, step_size, time, n_saved, x)**

step: integer, the current iteration (0 is the initial state).
step_size: integer, a report is printed every step_size steps.
time: real, the current simulation time.
n_saved: integer, the number of time steps written to the output file so far.
x: real array of size (num_objects, 3), the current positions.

Prints a progress report to the terminal. It can be called on every iteration, because it decides itself whether to print: it prints at step 0, at the final step, and at every multiple of step_size. The report contains the number of objects, the step number out of the total, the simulation time out of t_end, the number of saved steps, and the position of each numbered object.

Helper routines

These are private to the module. **key_value** splits a line (read from the config file) at the first comma into a key and its values. **value_counter** counts the comma-separated values in a string, which is used to check the array sizes. store_array_to_csv_line writes a labelled 2D array as one line of a CSV file in high-precision scientific notation.

## verlocity_verlet.f90

This module implements the velocity_verlet algorithm as defined in the project description.

### Functions

**total_gravity(x, m, main_index)**
x: real array of size (num_objects, 3), the positions of all objects.
m: real array of size num_objects, the masses of all objects.
main_index: integer, the object on which the force is calculated.

Returns a real vector of size 3, the total gravitational force on object main_index, that being the sum of all individual gravity forces from all other objects. The force between every pair is recalculated for each object instead of being stored, because it is simpler to implement though less efficient.

**acceleration(x, m, main_index)**

Arguments: same as total_gravity.

Returns a real array of length 3, the acceleration of object main_index. It is the total gravitational force from total_gravity divided by the object's mass.

**new_position(x, v, a, dt)**

x, v, a: real position, velocity and acceleration. Arrays of size (num_objects, 3)
dt: real, the time step size.

Returns the position after one time step, using x + v *dt + 1/2 * a * (dt)². The function is elemental, so it can be applied to a single number or to whole arrays at once, with each object and direction handled independently.

**new_velocity(v, a_old, a_new, dt)**

v, a_old, a_new: real arrays of size (num_objects, 3), the current velocities and the accelerations before and after the position update.
dt: real, the time step size.

Returns the velocities after one time step, calculated as defined in the project description

### main.f90

main.f90 contains the program main, which connects the two modules and runs the simulation. It uses input_output for all data handling and velocity_verlet for the physics.

**Program** 
- Load the input. Prompt user for filepath to the chosen config
- Choose the output file. If it already exists, it will be appended to.
- Check the load. If m, x or v is not allocated, loading failed.
- Initial accelerations. The acceleration of every object at time 0 is computed with acceleration and stored in the array a.
- Initial output. The starting positions are saved with store_x, the counter n_saved is set to 1, and print_status prints the start report.
- Main loop over step = 1, ..., n_steps, using the velocity Verlet algorithm:
- Update all positions with new_position, using the old velocities and accelerations.
- Compute the new accelerations a_new at the updated positions.
- Update all velocities with new_velocity, using the old and new accelerations.
- Store the new accelerations in a for the next iteration.
- If step is a multiple of save_interval, or is the final step, save the positions with store_x and increase n_saved.
- Call print_status with the current step and time (step · dt), which prints a report when one is due.

The program ends when the loop finishes. The positions in the output file are the results of the simulation.
        
The config files to investigate the tasks were based on rough estimates based on the real orbital information of the relevant celestial bodies. They are not 'proper' models of the real orbits, as this program needs cartesian velocities and positions rather than orbital parameters such as semi-major axis, perihelion and the like. The estimates place the objects on the x-axis at the average distance to the sun of their entire orbit, with a y-velocity equal to the average velocity in their orbit.
        
# Results
**Sun_jupiter:** dt of a day and less work with large interval for save and print. Gives nice orbit 'line'. A small interval for saving and printing also works, but wastes storage space.

dt of 1 day with save interval of 200 (days) also works, just doesn't store trajectory well because not enough saves. 10 day save interval is a good balance.

for a very large dt, for example 200 days, while jupiter does still stay in orbit around the sun, the speed becomes very unrealistic. For this example, I measured an orbit to take closer to 6 years than the real 11.86 years. The simulation quickly becomes less realistic after this point, and at 1000 days jupiter escapes orbit.


# Conclusion

There are a few ways this project can be significantly improved. If a module is added that allows for input in terms of orbital parameters rather than cartesian coordinates and velocities, this allows for more precise manipulation of the simulations. The program, if it were intended for serious use, should have a more uniform style and adhere to some kind of style norm for ease of interpretation, which is not the case at this point. It could be beneficial if the visualisation was an interactive 3D modele rather than a simple animation.

# AI disclosure

AI was used for generating the python code for visualisation of the output data, as was permitted in the project description. It was also used to fix an obscure bug in the output function, which caused the output to apparently contain null-bytes because the write commands used 'advance=no', but that had to be 'closed' with a normal advance write statement?
