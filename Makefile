# Targets for fleet coordination and its experiments. Run them inside the core
# image, from a workspace where this repo sits under the core's external/
# (`make deps-coordination` in amiga-ros2-bridge) and the whole workspace is
# built and sourced.

NODE_ID?=1
ROBOT_COUNT?=3
PERSON?=20
# Spreading factor of the simulated radio, 6..12. Time on air doubles per step,
# so this is the dial on how much coordination traffic the fleet can sustain.
LORA_SF?=7
# Set COORDINATION=false to bring up the robots without the radio layer.
COORDINATION?=true
# AGENTS=true adds a full LLM stack per robot (world state, arbiter, mission
# planner, triage, note). Needs AGENT_MODEL/AGENT_API_BASE set -- see
# amiga_coordination_agents/README.md. It also switches the coordinators over to
# asking those agents instead of their local stubs.
AGENTS?=false
# VLM=true gives each robot a vlm_server, so its triage agent can ask what the
# camera sees. Needs AGENTS=true, since triage is the only caller, and a vision
# model on VLM_URL.
VLM?=false
VLM_URL?=http://localhost:8001/v1/chat/completions
TRIALS?=5

coordinator:
	ros2 launch amiga_coordinator coordinator.launch.py \
		node_id:=${NODE_ID}

# The core simulation plus a radio, a coordinator and, with AGENTS=true, the
# agents, per robot.
fleet-sim:
	ros2 launch amiga_coordination_bringup fleet_sim.launch.py \
		robot_count:=$(ROBOT_COUNT) \
		launch_coordination:=$(COORDINATION) \
		launch_agents:=$(AGENTS) \
		launch_vlm:=$(VLM) \
		vlm_url:=$(VLM_URL) \
		spawn_person:=$(PERSON) \
		lora_spreading_factor:=$(LORA_SF)

# The no-model baseline: both harnesses, deterministic and taxonomy arms.
baseline:
	./experiments/run_deterministic_baseline.sh $(TRIALS)

# One command, one working demo: a simulated fleet, a real LLM behind both
# reasoning points, and a real BT failure. See experiments/demo_llm_auction.sh.
# Needs AGENT_MODEL / AGENT_API_BASE set first (amiga_coordination_agents/README.md).
llm-demo:
	./experiments/demo_llm_auction.sh

# Ends a run completely. `tmux kill-session` alone does not: ros_gz_sim's
# `ign gazebo` server outlives the launch that started it.
llm-demo-stop:
	./experiments/demo_llm_auction.sh stop

vlm-demo:
	./experiments/demo_vlm_human.sh

truck-demo:
	OBSTRUCTION=truck ./experiments/demo_vlm_human.sh

harvest-demo:
	MISSION=harvest OBSTRUCTION=none ./experiments/demo_vlm_human.sh

blinded-demo:
	BLINDED=1 OBSTRUCTION=none ./experiments/demo_vlm_human.sh

vlm-demo-stop:
	./experiments/demo_vlm_human.sh stop

missing-tree-demo:
	./experiments/demo_missing_tree.sh

opportunistic-tree-demo:
	./experiments/demo_opportunistic_tree.sh

.PHONY: coordinator fleet-sim baseline llm-demo llm-demo-stop vlm-demo \
	truck-demo harvest-demo blinded-demo vlm-demo-stop missing-tree-demo \
	opportunistic-tree-demo
