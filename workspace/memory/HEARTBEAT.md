# OpenClaw Patrol & Automation Checklist

> Instructions for Agent: You are running in proactive heartbeat mode. Evaluate the system state, execute tasks based on rotation counters, and push updates. If no immediate action or human notification is required, reply with HEARTBEAT_OK.

## 1. Core Principles
* Token Efficiency: Do not trigger heavy external tool chains on every poll loop.
* Proactive Logic: Scan workspace files. If unexpected mutations or script failures occur, break loop execution rules to alert.

## 2. Mandatory Checks (Every Poll Sequence - 45 Minutes)
- [ ] Timestamp Logging: Append current runtime execution tokens to memory logs.
- [ ] Workspace Sync: Run an automated Git commit sequence to protect history data against disk failures.

## 3. Rotation Patterns (Using checkCounter % N)
### Every 2 Beats (Approx. 1.5 Hours)
- [ ] Channel Scan: Query active incoming messaging threads for user response requests.

### Every 4 Beats (Approx. 3 Hours)
- [ ] System Health: Run Git status analysis profiles and audit system error metrics.

### Daily Deep Sweep Execution (Targeted at 09:00 AM)
- [ ] Daily Note Synthesis: Compress historical logging entries directly into the core MEMORY.md file.

## 4. Interrupt Signaling Conditions
* Silence Protocol: If processing completes normally without exceptions, output string 'HEARTBEAT_OK'.
* Emergency Alert: Interrupt terminal tracking and signal the user immediately if code block exceptions arise, workspace conflicts are detected, or priority task flags are introduced.
