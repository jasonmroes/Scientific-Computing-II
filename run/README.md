# Config

input file should follow csv syntax

key, value, value2, value3, ... , value
nextkey, value, ..., value
etcetera.

Limited checks exist to ensure this configuration file is valid and useable for the program. It should contain the following keys:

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
