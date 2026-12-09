# amiga_coordination_agents

The agents between one robot's replanning loop
([`amiga_bt_replanning`](https://github.com/ucmercedrobotics/amiga-ros2-bridge/tree/main/amiga_bt_replanning)
in the core) and the fleet coordinator. They import the core's libraries,
never the other way round.

- `triage`: decides what happens to a failed leaf. It sends `repair` or
  `escalate` to the planner, forwards work the robot gives up on to the
  coordinator, and answers the coordinator's `interpret_anomaly`. With
  `use_vlm:=true` it asks the camera to describe the scene at each fault.
- `note`: reads a peer's note about offered work and answers `keep`, `revise`
  or `withdraw` for our bid.
- `mission_bridge`: answers the coordinator's questions about the current plan,
  read-only, so the coordinator never parses XML.

The planner waits for triage only with `use_fault_route:=true`, which this
package's launch files set.
[docs/agents.md](docs/agents.md) has the design notes and measurements.

## Running

Inside the core's container, after `colcon build`:

```bash
export AGENT_MODEL=hosted_vllm/openai/gpt-oss-20b   # must match `vllm serve <model>`
export AGENT_API_BASE=http://localhost:8000/v1      # "" for a cloud provider

ros2 launch amiga_coordination_agents agents.launch.py                         # core loop + the three agents
ros2 launch amiga_coordination_agents robot_agents.launch.py namespace:=amiga2  # one robot in a fleet
```

Model calls go through the core's `llm_server` (`amiga_llm_bridge`), which
takes its defaults from those two variables. Don't build this package with `--symlink-install`:
the console scripts then use system Python instead of the image's venv, and
the agents fail on import.

## ROS interfaces

| Agent | Subscribes | Publishes | Services |
| --- | --- | --- | --- |
| `triage` | `/bt/status_change`, `/rosout`, `/world_state`, `/mission/xml`, `/mission/abort`, `/mission/planner_status` | `/mission/fault_route`, `/coordination/infeasible` | `/coordination/interpret_anomaly` |
| `note` | none | none | `/coordination/interpret_note` |
| `mission_bridge` | `mission/xml` | `mission/coordination_state` (latched JSON) | none |

Each agent also publishes its status as latched JSON on
`/agents/<node_name>/status`. `robot_agents.launch.py` remaps the absolute
names into the robot's namespace, except `/rosout`.
