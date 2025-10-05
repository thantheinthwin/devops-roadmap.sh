# Server Performance Stats

A comprehensive bash script to analyze basic server performance statistics on Linux systems.

## Project Overview

This project is part of the [DevOps Roadmap](https://roadmap.sh/projects/server-stats) and aims to provide a practical understanding of server performance monitoring through shell scripting.

## Goal

Write a script to analyze basic server performance stats that can be run on any Linux server to provide essential system metrics for debugging and performance monitoring.

## Requirements

The `server-stats.sh` script provides the following core statistics:

### Core Metrics

- **Total CPU usage** - Real-time CPU utilization percentage
- **Total memory usage** - Free vs Used memory including percentage
- **Total disk usage** - Free vs Used disk space including percentage
- **Top 5 processes by CPU usage** - Most CPU-intensive processes
- **Top 5 processes by memory usage** - Most memory-intensive processes

### Stretch Goals (Implemented)

- **OS version** - Operating system information
- **System uptime** - How long the system has been running
- **Load average** - System load over 1, 5, and 15 minutes
- **Logged in users** - Currently active user sessions
- **Failed login attempts** - Recent authentication failures

## Features

### 🚀 **Portable & Robust**

- Works on any Linux distribution
- Graceful fallbacks for different system configurations
- No external dependencies beyond standard Unix tools

### 📊 **Comprehensive Metrics**

- Real-time CPU usage calculation using `/proc/stat`
- Memory analysis with available memory detection
- Disk usage across all filesystems with virtual FS filtering
- Process monitoring with detailed resource consumption

### 🔧 **Advanced Features**

- Cross-platform OS detection
- Multiple authentication log sources
- Human-readable output formatting
- Error handling with `set -euo pipefail`

## Usage

### Basic Usage

```bash
# Make the script executable
chmod +x server-stats.sh

# Run the script
./server-stats.sh
```

### Alternative Execution

```bash
# Run directly with bash
bash server-stats.sh
```

## Sample Output

```
--------------------------------------------------------------------------------
SYSTEM
--------------------------------------------------------------------------------
OS: Ubuntu 22.04.3 LTS
Uptime: up 5 days, 3 hours, 42 minutes
Load Average: 0.15 (1m)  0.12 (5m)  0.08 (15m)

--------------------------------------------------------------------------------
CPU
--------------------------------------------------------------------------------
Total CPU Usage: 12.3%

--------------------------------------------------------------------------------
MEMORY
--------------------------------------------------------------------------------
Total: 8192MiB | Used (≈): 3456MiB | Free (≈): 4736MiB | Usage: 42.2%

--------------------------------------------------------------------------------
DISK
--------------------------------------------------------------------------------
Per-filesystem:
DEVICE              SIZE  USED  AVAIL  USE%
 /dev/sda1          20G   8.5G   10G   46%
 /dev/sda2          50G   12G    35G   26%

Total (physical/local filesystems):
Total: 70.0GiB | Used: 20.5GiB | Free: 45.0GiB | Usage: 31.3%

--------------------------------------------------------------------------------
TOP 5 PROCESSES BY CPU
--------------------------------------------------------------------------------
PID      COMMAND                    %CPU  %MEM
1234     firefox                    15.2   8.5
5678     chrome                     12.8   6.2
9012     node                       8.1    4.3
3456     python3                    5.4    2.1
7890     systemd                    2.1    0.8

--------------------------------------------------------------------------------
TOP 5 PROCESSES BY MEMORY
--------------------------------------------------------------------------------
PID      COMMAND                    %MEM  %CPU
1234     firefox                    8.5    15.2
5678     chrome                     6.2    12.8
9012     node                       4.3    8.1
3456     python3                    2.1    5.4
7890     systemd                    0.8    2.1

--------------------------------------------------------------------------------
LOGGED-IN USERS
--------------------------------------------------------------------------------
user1    pts/0        2024-01-15 10:30 (192.168.1.100)
user2    pts/1        2024-01-15 11:15 (192.168.1.101)

--------------------------------------------------------------------------------
FAILED LOGIN ATTEMPTS
--------------------------------------------------------------------------------
(auth.log recent failures)
Jan 15 12:30:15 server sshd[1234]: Failed password for root from 192.168.1.200
Jan 15 12:29:45 server sshd[1235]: Failed password for admin from 192.168.1.200
```

## Technical Implementation

### CPU Usage Calculation

- Uses `/proc/stat` for portable CPU metrics
- Calculates real-time usage by sampling twice with 1-second interval
- Accounts for all CPU states including I/O wait and interrupts

### Memory Analysis

- Prefers `free` command when available
- Falls back to `/proc/meminfo` parsing
- Calculates available memory including buffers and cache
- Provides accurate memory usage percentages

### Disk Usage

- Shows per-filesystem breakdown
- Calculates total across physical filesystems
- Filters out virtual filesystems (tmpfs, overlay, etc.)
- Provides both individual and aggregate statistics

### Process Monitoring

- Uses `ps` command for process information
- Sorts by CPU and memory usage
- Shows top 5 processes in each category
- Includes PID, command name, and resource percentages

## System Requirements

- **Operating System**: Linux (any distribution)
- **Shell**: Bash 4.0+
- **Permissions**: Standard user permissions (some features require root for log access)
- **Dependencies**: Standard Unix utilities (`ps`, `df`, `free`, `uptime`, `who`)

## Learning Outcomes

After completing this project, you will have gained:

- **Shell Scripting Skills**: Advanced bash scripting techniques
- **System Administration**: Understanding of Linux system metrics
- **Performance Monitoring**: Knowledge of key performance indicators
- **Debugging Techniques**: Tools for system troubleshooting
- **Cross-Platform Compatibility**: Writing portable shell scripts

## Contributing

This project is part of the [DevOps Roadmap](https://roadmap.sh/projects/server-stats). Feel free to:

- Submit improvements and bug fixes
- Add new metrics and features
- Share your solutions with the community
- Provide feedback on the implementation

## License

This project is part of the DevOps Roadmap learning path. Please refer to the [roadmap.sh](https://roadmap.sh/projects/server-stats) project page for more information.

---

**Source**: [DevOps Roadmap - Server Performance Stats](https://roadmap.sh/projects/server-stats)
