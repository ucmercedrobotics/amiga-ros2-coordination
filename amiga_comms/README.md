# amiga_comms

Coordination messaging over the core's LoRa transport
([`amiga_lora`](https://github.com/ucmercedrobotics/amiga-ros2-bridge/tree/main/amiga_lora)).
[`amiga_coordinator`](../amiga_coordinator/README.md) uses it in-process.

```
firmware -> amiga_lora -> codec -> reliability -> amiga_coordinator
```

## Codec

`amiga_comms/codec/` encodes typed messages to single packets and back. It is a
pure library with no ROS.

```python
from amiga_comms.codec import Capability, Heartbeat, Target, cap_mask, decode, encode, target_fields

packet = encode(Heartbeat(
    src=3, seq=1024,
    cap_mask=cap_mask(Capability.MOVE_TO_TREE_ID, Capability.SAMPLE_LEAF),
    **target_fields(Target.gps(37.366449, -120.423065)),
    battery=88, cur_task=0,
))                     # 18 bytes
msg = decode(packet)
```

- **Message types:** HEARTBEAT, TASK_ANNOUNCE, BID, GRANT and ACK are 7–19
  bytes each and fit one LoRa packet even at SF10. FREEFORM (`0x07`), a note
  about a task, is the only variable-length type. `0x06` is unused.
- **Capabilities** are the behavior tree's action types from `amiga_btcpp.xsd`.
- **Targets** are a tree, an aisle, a GPS fix, or none.
- **Oversized messages** are rejected, never split.

[docs/codec_message_vocabulary.md](docs/codec_message_vocabulary.md) has the
byte layouts.

## Reliability layer

`amiga_comms/reliability/` adds message IDs, ACKs, retransmits and dedup.

```bash
ros2 launch amiga_comms lora_reliability.launch.py node_id:=3
```

```python
future = reliability.send_reliable(dst, msg)   # -> Future[DELIVERED | FAILED]
reliability.send_broadcast(msg)                # sent once
reliability.set_on_deliver(callback)           # each inbound message once
```

- **GRANT** is the only reliable message: it gets an ACK and bounded
  retransmits.
- **Broadcasts** (HEARTBEAT, TASK_ANNOUNCE, BID) are sent once and deduplicated
  on receipt.
- **Overheard GRANTs** are still delivered to other robots, which is how losing
  bidders learn the auction closed.
- **Notes** are fragmented across packets. A note that loses a fragment is
  dropped, not repaired.
- **`retransmit_timeout_sec`** (default 3.0 s) must exceed the on-air round
  trip, which suits SF7–SF10. The node warns at startup if it doesn't for the
  configured `spreading_factor`.

[docs/reliability_layer.md](docs/reliability_layer.md) has the parameters and
their bounds.

## Tests

```bash
colcon test --packages-select amiga_comms && colcon test-result --verbose
```

`test_reliability.py` drops exactly the frames each test picks, on an injected
clock. `test_reliability_node.py` sends a GRANT through two real bridges over a
virtual serial pair.
