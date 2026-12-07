# Config

input file should follow csv syntax

key, value, value2, value3, ... , value
nextkey, value, ..., value
etcetera.

Limited checks exist to ensure this configuration file is valid and useable for the program. It should contain the following keys:

**At least 3 of the following:**
- dt, real valued. size of a timestep in seconds
- t_end, real valued. End time of the simulation in seconds
- num_steps, integer valued. Amount of iterations of the simulation.

**and all of the following**

- num_objects, integer valued
- mass_objects, real valued. Size matching size of num\_objects
- x, real valued. Following format (positions along the axes) x1, y1, z1,     x2, y2, z2, .... Size num_objects * 3
- v, real valued. Following format (velocities along the axes) x1, y1, z1,     x2, y2, z2, .... Size num_objects * 3
