#!/usr/bin/env bash

set -e

# ------------------------------------------
# TurtleBot3 Autonomous Mapping System
# ROS 2 Jazzy | Gazebo | SLAM | Nav2 | Frontier
# ------------------------------------------

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

TURTLEBOT3_SETUP="$HOME/turtlebot3_ws/install/setup.bash"
FRONTIER_SETUP="$HOME/frontier_ws/install/setup.bash"

NAV2_PARAMS="$PROJECT_DIR/config/house_nav2.yaml"

RVIZ_CONFIG="/opt/ros/jazzy/share/nav2_bringup/rviz/nav2_default_view.rviz"

echo "=========================================="
echo " TURTLEBOT3 AUTONOMOUS MAPPING SYSTEM"
echo "=========================================="

# Check required files
for file in \
    /opt/ros/jazzy/setup.bash \
    "$TURTLEBOT3_SETUP" \
    "$FRONTIER_SETUP" \
    "$NAV2_PARAMS" \
    "$RVIZ_CONFIG"
do
    if [ ! -f "$file" ]; then
        echo "ERROR: Missing file: $file"
        exit 1
    fi
done

# Check graphical terminal
if ! command -v gnome-terminal >/dev/null 2>&1; then
    echo "ERROR: gnome-terminal is required."
    exit 1
fi

if [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    echo "ERROR: Graphical desktop session required."
    exit 1
fi

# Source ROS environments
source /opt/ros/jazzy/setup.bash
source "$TURTLEBOT3_SETUP"
source "$FRONTIER_SETUP"

export TURTLEBOT3_MODEL=waffle_pi

COMMON="source /opt/ros/jazzy/setup.bash; source \"$TURTLEBOT3_SETUP\"; source \"$FRONTIER_SETUP\"; export TURTLEBOT3_MODEL=waffle_pi"

# Launch ROS components in separate terminals
launch_terminal() {
    local title="$1"
    local command="$2"

    echo "Starting: $title"

    gnome-terminal \
        --title="$title" \
        -- bash -lc "$COMMON; $command; exec bash"
}

# Wait until a ROS topic becomes available
wait_for_topic() {
    local topic="$1"
    local timeout="$2"
    local elapsed=0

    echo "Waiting for topic: $topic"

    while [ "$elapsed" -lt "$timeout" ]; do
        if ros2 topic list | grep -Fxq "$topic"; then
            echo "Available: $topic"
            return 0
        fi

        sleep 2
        elapsed=$((elapsed + 2))
    done

    echo "ERROR: Timed out waiting for $topic"
    return 1
}

# Wait for Nav2 action
wait_for_navigation() {
    local elapsed=0

    echo "Waiting for Nav2 navigation action..."

    while [ "$elapsed" -lt 120 ]; do
        if ros2 action list | grep -Fxq "/navigate_to_pose"; then
            echo "Nav2 navigation action available."
            return 0
        fi

        sleep 2
        elapsed=$((elapsed + 2))
    done

    echo "ERROR: Nav2 navigation action unavailable."
    return 1
}

# STEP 1: Gazebo
echo
echo "[1/5] Launching Gazebo..."

launch_terminal "TurtleBot3 Gazebo" \
    "ros2 launch turtlebot3_gazebo turtlebot3_house.launch.py x_pose:=-3.0 y_pose:=2.0"

wait_for_topic "/scan" 120

# STEP 2: SLAM Toolbox
echo
echo "[2/5] Launching SLAM Toolbox..."

launch_terminal "SLAM Toolbox" \
    "ros2 launch slam_toolbox online_async_launch.py use_sim_time:=true"

wait_for_topic "/map" 120

# STEP 3: Nav2
echo
echo "[3/5] Launching Nav2..."

launch_terminal "Nav2 Navigation" \
    "ros2 launch nav2_bringup navigation_launch.py params_file:=\"$NAV2_PARAMS\" use_sim_time:=true use_composition:=False autostart:=true"

wait_for_navigation

# STEP 4: RViz
echo
echo "[4/5] Launching RViz..."

launch_terminal "RViz Mapping" \
    "rviz2 -d \"$RVIZ_CONFIG\""

# STEP 5: Frontier Exploration
echo
echo "[5/5] Launching Frontier Exploration..."

launch_terminal "Frontier Explorer" \
    "ros2 launch frontier_exploration_ros2 frontier_explorer.launch.py use_sim_time:=true"

echo
echo "=========================================="
echo " MAPPING COMPONENTS LAUNCHED"
echo "=========================================="
echo
echo "Check Gazebo and RViz."
echo "Verify that the robot explores autonomously."
echo "The existing saved map is not overwritten."
echo
