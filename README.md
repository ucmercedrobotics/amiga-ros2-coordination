# amiga-ros2-coordination

Fleet coordination for the Amiga: when a robot cannot finish part of its
mission, it offers the work to its peers over LoRa, and a peer that can do it
takes it over. This repo holds that stack and the experiments behind the
paper. It builds on the generic Amiga core,
[amiga-ros2-bridge](https://github.com/ucmercedrobotics/amiga-ros2-bridge):
hardware, the behaviour tree, the replanning loop, the LLM and VLM services
and the LoRa transport all come from there.

| Package | What it is |
| --- | --- |
| [`amiga_comms`](amiga_comms/README.md) | The coordination message codec and the reliability layer over the LoRa link. |
| [`amiga_coordinator`](amiga_coordinator/README.md) | The contract-net auction that lets a fleet shed and absorb tasks. |
| [`amiga_coordination_agents`](amiga_coordination_agents/README.md) | Triage, note interpretation and the mission bridge. |
| [`amiga_coordination_interfaces`](amiga_coordination_interfaces) | The two services the coordinator calls on the agents. |
| [`amiga_coordination_bringup`](amiga_coordination_bringup/README.md) | The simulated fleet: the core simulation plus this stack per robot. |
| [`experiments`](experiments/README.md) | Scenario harnesses, the baseline script and the demos. |

[`amiga_coordinator/docs/coordinator.md`](amiga_coordinator/docs/coordinator.md)
describes how the pieces fit together end to end.

## Building

This repo is built inside the core's workspace and image. From a checkout of
amiga-ros2-bridge:

```bash
make deps-coordination      # imports this repo into external/amiga-ros2-coordination
make deps-sim        # the Gazebo simulation, for fleet-sim and the demos
make build-image     # once
make bash            # a shell in the image, with the workspace mounted
colcon build && source install/setup.bash
```

Then, from `external/amiga-ros2-coordination` inside the container:

```bash
make fleet-sim ROBOT_COUNT=3              # robots, radios, coordinators
make fleet-sim ROBOT_COUNT=3 AGENTS=true  # plus the agents; needs a model endpoint
make baseline                             # the no-model baseline, 5 trials per scenario
make llm-demo                             # the full pipeline against a real model
```
