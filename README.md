# amiga-ros2-coordination

Fleet coordination for the Amiga: a robot that can't finish part of its mission
offers the work to its peers over LoRa, and a peer that can do it takes over.
It builds on the core,
[amiga-ros2-bridge](https://github.com/ucmercedrobotics/amiga-ros2-bridge), which
provides the hardware, behavior tree, replanning, LLM/VLM services and LoRa
transport.

- [`amiga_comms`](amiga_comms/README.md): the message codec and the reliability layer over LoRa.
- [`amiga_coordinator`](amiga_coordinator/README.md): the contract-net auction.
- [`amiga_coordination_agents`](amiga_coordination_agents/README.md): the triage and note agents and the mission bridge.
- `amiga_coordination_interfaces`: the two services the coordinator calls on the agents.
- [`amiga_coordination_bringup`](amiga_coordination_bringup/README.md): the simulated fleet.
- [`experiments`](experiments/README.md): scenario harnesses, the baseline and the demos.

[`amiga_coordinator/docs/coordinator.md`](amiga_coordinator/docs/coordinator.md)
explains how the pieces fit together.

## Building

It builds inside the core's workspace and image. From the core's checkout:

```bash
make deps-coordination   # this repo, into external/amiga-ros2-coordination
make deps-sim            # the Gazebo simulation, for fleet-sim and the demos
make build-image
make bash
colcon build && source install/setup.bash
```

## Running

From `external/amiga-ros2-coordination` inside the container:

```bash
make fleet-sim ROBOT_COUNT=3              # robots, radios, coordinators
make fleet-sim ROBOT_COUNT=3 AGENTS=true  # plus the agents; needs a model endpoint
make baseline                             # no-model baseline, 5 trials per scenario
make llm-demo                             # full pipeline against a real model
```

The other demos are `make vlm-demo`, `truck-demo`, `harvest-demo`,
`blinded-demo`, `missing-tree-demo` and `opportunistic-tree-demo`; each script
is in `experiments/`.
