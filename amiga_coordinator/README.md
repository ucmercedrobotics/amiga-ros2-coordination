# amiga_coordinator

The fleet's contract-net auction. One node per robot plays both roles: owner,
offering work it can't finish, and bidder on its peers' work. It sits on top of
[`amiga_comms`](../amiga_comms/README.md).

```bash
ros2 launch amiga_coordinator coordinator.launch.py node_id:=3
```

The `coordinator` executable runs its own reliability layer, so don't also
launch `lora_reliability.launch.py`. It uses placeholder nav and mission ports
that decline everything, which is enough for a bench test with two radios.
`coordinator_sim` wires the real ports (GPS nav and
`amiga_coordination_agents`' `mission_bridge`); the fleet simulation uses it.

What it needs to know:
- **Capabilities** come from the robot's behavior tree schema (`amiga_btcpp.xsd`).
  `capabilities:=MoveToTreeID,SampleLeaf` only narrows them, e.g. for hardware
  that is temporarily missing.
- **A task stays ours until the winner ACKs the GRANT.** Sending the GRANT is not
  a transfer.
- **`bid_max_backoff_sec` must be less than `announce_window_sec`.** The node
  refuses to start otherwise.
- **No preemption.** The node only raises the latched flag `~/preempt_requested`;
  the behavior tree yields when it is safe.
- **Model calls** go to the agents in `amiga_coordination_agents`: triage
  (`interpret_anomaly`: `ReDelegate`, `AddTask` or `DropTask`) and note
  (`interpret_note`: `keep`, `revise` or `withdraw`). If an agent fails, the
  task stays ours and the bid stands. `verify_replans:=false` skips the
  arbiter's check of absorbed work.

## Layout

Imports only go down this list; `test/test_layering.py` checks it.

- `vocabulary/`: messages, actions, what this robot can do.
- `ports/`: the interfaces the engine needs, as Protocols. No ROS.
- `engine/`: the state machine, auctions, bidding, peer registry. No ROS.
- `adapters/`: the ports' ROS implementations.
- `nodes/`: `coordinator`, `coordinator_sim`, `escalate`.

## Tests

```bash
colcon test --packages-select amiga_coordinator && colcon test-result --verbose
```

`test_coordinator.py` runs whole auctions on an injected clock.
`test_coordinator_node.py` passes a task between two real nodes.

[docs/coordinator.md](docs/coordinator.md) has the design, the parameters and
their bounds.
