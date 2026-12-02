# Autonomous Indoor Robot Navigation Using ROS 2

## Project Overview

This project demonstrates autonomous indoor mapping,
localization, and navigation using TurtleBot3 Waffle Pi
in a simulated house environment.

## Technologies

- Ubuntu 24.04
- ROS 2 Jazzy
- Gazebo Harmonic
- TurtleBot3 Waffle Pi
- SLAM Toolbox
- Frontier Exploration
- AMCL
- Nav2
- RViz2
- Python

## Main Features

- Autonomous SLAM mapping
- Frontier-based exploration
- Saved occupancy grid map
- AMCL localization
- Autonomous room-to-room navigation
- Named destination navigation
- Interactive text commands
- Automated system startup

## Available Destinations

- Room 1
- Room 2
- Room 3
- Room 4
- Living Room

## Installation and Usage

This section explains how to reproduce the autonomous mapping and indoor navigation demonstrations using ROS 2 Jazzy.

### 1. System Requirements

The project was developed and tested using:

| Component | Version / Configuration |
|---|---|
| Operating System | Ubuntu 24.04 LTS |
| ROS Distribution | ROS 2 Jazzy |
| Simulator | Gazebo Harmonic |
| Robot | TurtleBot3 Waffle Pi |
| Mapping | SLAM Toolbox |
| Exploration | Frontier Exploration |
| Navigation | Nav2 |
| Localization | AMCL |
| Visualization | RViz2 |
| Programming | Python 3 and Bash |

A graphical desktop environment is required for Gazebo, RViz2, and the automated startup scripts.

### 2. Install ROS 2 Jazzy

Install ROS 2 Jazzy Desktop by following the official installation instructions:

https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html

After installation, source the ROS environment:

```bash
source /opt/ros/jazzy/setup.bash
```

Verify the installation:

```bash
ros2 --help
```

### 3. Install Required ROS 2 Packages

Install the ROS 2 navigation, mapping, and development dependencies:

```bash
sudo apt update

sudo apt install -y \
  ros-jazzy-navigation2 \
  ros-jazzy-nav2-bringup \
  ros-jazzy-slam-toolbox \
  ros-jazzy-turtlebot3 \
  ros-jazzy-turtlebot3-msgs \
  ros-jazzy-ros-gz \
  python3-colcon-common-extensions \
  python3-rosdep \
  python3-yaml \
  git \
  gnome-terminal
```

Gazebo Harmonic must also be installed and configured for ROS 2 Jazzy.

### 4. Set Up TurtleBot3 Simulation

Create a ROS 2 workspace:

```bash
mkdir -p ~/turtlebot3_ws/src

cd ~/turtlebot3_ws/src
```

Clone the TurtleBot3 simulation package:

```bash
git clone -b jazzy \
  https://github.com/ROBOTIS-GIT/turtlebot3_simulations.git
```

Install the required dependencies:

```bash
cd ~/turtlebot3_ws

source /opt/ros/jazzy/setup.bash

rosdep install --from-paths src --ignore-src -r -y
```

Build the workspace:

```bash
colcon build --symlink-install
```

Source the workspace:

```bash
source ~/turtlebot3_ws/install/setup.bash
```

Verify the package:

```bash
ros2 pkg list | grep turtlebot3_gazebo
```

Expected package:

```text
turtlebot3_gazebo
```

### 5. Install Frontier Exploration

This project uses the Frontier Exploration implementation maintained in the following repository:

https://github.com/wangfei-tech/frontier-exploration-ros2

Create the exploration workspace:

```bash
mkdir -p ~/frontier_ws/src

cd ~/frontier_ws/src
```

Clone the package:

```bash
git clone \
  https://github.com/wangfei-tech/frontier-exploration-ros2.git
```

Install dependencies:

```bash
cd ~/frontier_ws

source /opt/ros/jazzy/setup.bash

rosdep install --from-paths src --ignore-src -r -y
```

Build:

```bash
colcon build --packages-select frontier_exploration_ros2
```

Source:

```bash
source ~/frontier_ws/install/setup.bash
```

Verify:

```bash
ros2 pkg list | grep frontier_exploration_ros2
```

**Note:** Frontier Exploration is a third-party open-source package. This project integrates it with TurtleBot3, SLAM Toolbox, and Nav2.

### 6. Clone This Repository

```bash
cd ~

git clone \
  https://github.com/piyuminipunika/turtlebot3-autonomous-navigation-ros2.git
```

Navigate to the repository:

```bash
cd ~/turtlebot3-autonomous-navigation-ros2
```

Make the startup scripts executable:

```bash
chmod +x scripts/start_robot.sh
chmod +x scripts/start_mapping.sh
```

### 7. Autonomous SLAM Mapping

The mapping system integrates Gazebo, SLAM Toolbox, Nav2, and Frontier Exploration.

The workflow is:

```text
Gazebo Simulation
       |
       v
TurtleBot3 LiDAR and Odometry
       |
       v
SLAM Toolbox
       |
       v
Live Occupancy Grid Map
       |
       v
Frontier Exploration
       |
       v
Nav2 Path Planning and Control
       |
       v
Autonomous Exploration
```

Start mapping:

```bash
cd ~/turtlebot3-autonomous-navigation-ros2

./scripts/start_mapping.sh
```

The script launches:

1. TurtleBot3 House simulation in Gazebo.
2. SLAM Toolbox for online mapping.
3. Nav2 for path planning and motion control.
4. RViz2 for visualization.
5. Frontier Exploration for autonomous exploration.

The robot explores unknown regions while SLAM Toolbox updates the occupancy grid map.

**Important:** Mapping does not require loading the previously saved map or starting AMCL.

#### Saving a New Map (Optional)

To save a newly generated map:

```bash
mkdir -p ~/turtlebot3-autonomous-navigation-ros2/mapping_results
```

```bash
ros2 run nav2_map_server map_saver_cli \
  -f ~/turtlebot3-autonomous-navigation-ros2/mapping_results/house_map_new
```

This creates an occupancy grid map in YAML and PGM formats.

The repository already includes a previously generated house map, so generating a new map is optional.

### 8. Autonomous Indoor Navigation

The navigation system uses the previously saved occupancy grid map.

Its main components are:

```text
Saved Occupancy Grid Map
          |
          v
AMCL Localization
          |
          v
Nav2 Global Planner
          |
          v
NavFn (Dijkstra)
          |
          v
MPPI Local Controller
          |
          v
TurtleBot3 Navigation
```

Start the navigation system:

```bash
cd ~/turtlebot3-autonomous-navigation-ros2

./scripts/start_robot.sh
```

The startup script launches the TurtleBot3 simulation, saved-map localization, Nav2 navigation stack, and RViz2.

Wait for the navigation system to initialize.

Verify that the robot is correctly localized in the saved map before sending navigation goals.

### 9. Interactive Room Navigation

Open a new terminal.

Source the ROS environment:

```bash
source /opt/ros/jazzy/setup.bash

source ~/turtlebot3_ws/install/setup.bash
```

Navigate to the project:

```bash
cd ~/turtlebot3-autonomous-navigation-ros2
```

Launch the interactive navigation interface:

```bash
python3 scripts/interactive_navigation.py
```

Available destinations:

| Destination | Command |
|---|---|
| Room 1 | `go to room 1` |
| Room 2 | `go to room 2` |
| Room 3 | `go to room 3` |
| Room 4 | `go to room 4` |
| Living Room | `go to living room` |

Example:

```text
TURTLEBOT3 NAVIGATION ASSISTANT

Available locations:
- Room 1
- Room 2
- Room 3
- Room 4
- Living Room

You: go to room 1
```

The robot navigates to the selected destination using Nav2.

To exit:

```text
exit
```

### 10. Navigation Algorithms

The Nav2 configuration uses the following algorithms.

**Global Path Planning — NavFn**

- Plugin: `nav2_navfn_planner::NavfnPlanner`
- Search algorithm: Dijkstra (`use_astar: false`)
- Purpose: Calculate a path through the occupancy grid map.

**Local Motion Control — MPPI**

- Plugin: `nav2_mppi_controller::MPPIController`
- Purpose: Generate velocity commands while considering the planned path, motion constraints, and obstacle costs.

**Localization — AMCL**

- Particle-filter-based localization.
- Estimates the robot's pose within the previously saved map.

**Mapping — SLAM Toolbox**

- Uses laser scans, odometry, and scan matching to build an occupancy grid map.

**Autonomous Exploration — Frontier Exploration**

- Identifies boundaries between explored and unexplored regions.
- Selects exploration goals and uses Nav2 to navigate toward them.

### 11. Verification and Testing

The following tests were completed using the developer's configured ROS 2 Jazzy environment and a fresh clone of this repository:

| Test | Result |
|---|---|
| Clone the GitHub repository | Passed |
| Start Gazebo simulation | Passed |
| Launch SLAM Toolbox | Passed |
| Generate a live occupancy map | Passed |
| Launch autonomous frontier exploration | Passed |
| Autonomous exploration and mapping | Passed |
| Launch saved-map navigation | Passed |
| Navigate to Room 1 | Passed |
| Navigate to Living Room | Passed |
| Launch mapping using `start_mapping.sh` | Passed |

These results demonstrate successful operation in the tested simulation environment. Installation and behavior on other computers may depend on package versions, simulation performance, and workspace configuration.

### 12. Troubleshooting

**TurtleBot3 package not found**

Source the TurtleBot3 workspace:

```bash
source ~/turtlebot3_ws/install/setup.bash
```

**Frontier Exploration package not found**

Source the exploration workspace:

```bash
source ~/frontier_ws/install/setup.bash
```

**Navigation action unavailable**

Check whether Nav2 is running:

```bash
ros2 action list | grep navigate_to_pose
```

**Map not displayed in RViz**

Set the RViz fixed frame to:

```text
map
```

Ensure the Map display subscribes to:

```text
/map
```

**Robot does not move**

Check that Nav2 navigation nodes are active, the robot is correctly localized when using the saved map, and the ROS-Gazebo bridge is publishing the required sensor and velocity topics.

### 13. Important Notes

- Mapping and saved-map navigation are separate operating modes.
- Do not run AMCL localization and SLAM mapping simultaneously in the same robot namespace.
- The automated scripts assume ROS 2 Jazzy and the TurtleBot3 and Frontier Exploration workspaces are installed in the documented locations.
- Robot and navigation performance may vary between computers.
- The project's original saved map is not automatically overwritten when starting a new mapping session.


## Frontier Exploration

## Autonomous Frontier Exploration

This project uses an existing open-source Frontier Exploration implementation to enable autonomous mapping in the TurtleBot3 House environment.

### How It Works

1. SLAM Toolbox generates an occupancy grid map using LiDAR and odometry data.
2. The Frontier Exploration algorithm identifies boundaries between explored free space and unexplored regions.
3. The algorithm selects a suitable exploration goal.
4. Nav2 navigates the robot toward the selected goal.
5. The map is updated as the robot explores new areas.
6. This process repeats to progressively explore the environment.

---

## 🎥 Project Demonstrations

### 🗺️ 1. Autonomous SLAM Mapping

This demonstration shows the TurtleBot3 Waffle Pi autonomously
exploring an unknown indoor environment using:

- SLAM Toolbox for occupancy grid mapping
- Frontier Exploration for selecting unexplored regions
- Nav2 for autonomous navigation

**Watch the autonomous mapping demonstration:**

https://github.com/user-attachments/assets/52e2b0ce-497b-4925-852a-c697398b1750

### 🤖 2. Autonomous Room Navigation

This demonstration shows the robot navigating between predefined
rooms using AMCL localization and the Nav2 navigation framework.

The robot accepts destination commands through a Python-based
interactive navigation interface.

**Watch the autonomous navigation demonstration:**

https://github.com/user-attachments/assets/3923b081-d822-4a98-8d88-b78218e747d0

### Original Implementation and Attribution

**Original Repository:**  
https://github.com/mertgulerx/frontier_exploration_ros2

**Fork Used in This Project:**  
https://github.com/wangfei-tech/frontier-exploration-ros2

**ROS 2 Package:** `frontier_exploration_ros2`

The Frontier Exploration algorithm was not implemented from scratch in this project. An existing open-source implementation was integrated with SLAM Toolbox, Nav2, and TurtleBot3.

### My  Contribution

My  work focuses on integrating and configuring autonomous exploration, mapping, localization, and navigation within a ROS 2 simulation environment.

Custom components include Python-based named-location navigation, interactive text commands, semantic room coordinates, Nav2 configuration, and automated system startup scripts.
