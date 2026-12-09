# amiga_coordination_bringup

`fleet_sim.launch.py` launches a simulated coordinating fleet: the sim repo's
`sim_bringup.launch.py`, plus each robot's LoRa bridge, reliability node,
mission bridge and coordinator. Add the agents with `launch_agents:=true`. It
takes all of `sim_bringup`'s arguments.

```bash
ros2 launch amiga_coordination_bringup fleet_sim.launch.py robot_count:=3
ros2 launch amiga_coordination_bringup fleet_sim.launch.py robot_count:=3 launch_agents:=true
```

`make fleet-sim` runs it, with `ROBOT_COUNT`, `AGENTS`, `VLM`, `COORDINATION`
and `LORA_SF` for the common arguments.

It redeclares `robot_count`, `robot_name_prefix` and `node_id` from
`sim_bringup`. `test/test_fleet_sim_launch.py` checks that the defaults match.
